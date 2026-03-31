import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../events/application/providers/events_domain_providers.dart';
import '../../../events/domain/entities/scheduled_event.dart';
import '../../../events/domain/usecases/get_driver_daily_events.dart';
import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_status.dart';
import '../../../trips/domain/usecases/get_driver_daily_reservations.dart';

class DriverDailyEventsBadgeState {
  const DriverDailyEventsBadgeState({
    required this.hasPendingItems,
    required this.pendingEventsCount,
    required this.pendingReservationsCount,
    required this.isLoading,
    this.errorMessage,
    this.lastUpdatedAt,
  });

  final bool hasPendingItems;
  final int pendingEventsCount;
  final int pendingReservationsCount;
  final bool isLoading;
  final String? errorMessage;
  final DateTime? lastUpdatedAt;

  DriverDailyEventsBadgeState copyWith({
    bool? hasPendingItems,
    int? pendingEventsCount,
    int? pendingReservationsCount,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    DateTime? lastUpdatedAt,
  }) {
    return DriverDailyEventsBadgeState(
      hasPendingItems: hasPendingItems ?? this.hasPendingItems,
      pendingEventsCount: pendingEventsCount ?? this.pendingEventsCount,
      pendingReservationsCount:
          pendingReservationsCount ?? this.pendingReservationsCount,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  factory DriverDailyEventsBadgeState.initial() {
    return const DriverDailyEventsBadgeState(
      hasPendingItems: false,
      pendingEventsCount: 0,
      pendingReservationsCount: 0,
      isLoading: false,
      errorMessage: null,
      lastUpdatedAt: null,
    );
  }
}

class DriverDailyEventsBadgeController
    extends StateNotifier<DriverDailyEventsBadgeState> {
  DriverDailyEventsBadgeController(
    this._getDriverDailyEvents,
    this._getDriverDailyReservations,
    this._getCurrentUserId,
  ) : super(DriverDailyEventsBadgeState.initial()) {
    unawaited(refresh());
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => unawaited(refresh()),
    );
  }

  final GetDriverDailyEvents _getDriverDailyEvents;
  final GetDriverDailyReservations _getDriverDailyReservations;
  final GetCurrentUserId _getCurrentUserId;
  static const _eligibleReservationStatuses = <ReservationStatus>{
    ReservationStatus.scheduled,
    ReservationStatus.pending,
    ReservationStatus.confirmed,
  };
  Timer? _refreshTimer;
  bool _refreshInProgress = false;

  Future<void> refresh() async {
    if (_refreshInProgress) {
      return;
    }
    _refreshInProgress = true;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    state = state.copyWith(isLoading: true, clearError: true);
    final driverId = _getCurrentUserId();
    if (driverId == null || driverId.isEmpty) {
      developer.log(
        'Motorista autenticado indisponível para badge de eventos.',
        name: 'DriverDailyEventsBadgeController',
      );
      state = state.copyWith(
        isLoading: false,
        hasPendingItems: false,
        pendingEventsCount: 0,
        pendingReservationsCount: 0,
        errorMessage: 'Motorista autenticado indisponível.',
        lastUpdatedAt: now,
      );
      _refreshInProgress = false;
      return;
    }
    developer.log(
      'A atualizar badge de eventos do motorista $driverId '
      '(start=$startOfDay, end=$endOfDay).',
      name: 'DriverDailyEventsBadgeController',
    );
    try {
      final events = await _loadEventsForBadge(driverId: driverId, date: now);
      final reservations = await _loadReservationsForBadge(
        driverId: driverId,
        date: now,
      );
      final pendingEventsCount = events
          .where((event) => !event.scheduledAt.isBefore(now))
          .length;
      final pendingReservationsCount = reservations
          .where(
            (reservation) =>
                !reservation.scheduledAt.isBefore(now) &&
                _eligibleReservationStatuses.contains(reservation.status),
          )
          .length;
      final hasPendingItems =
          pendingEventsCount > 0 || pendingReservationsCount > 0;
      developer.log(
        'Badge de eventos atualizada (pendingEvents=$pendingEventsCount, '
        'pendingReservations=$pendingReservationsCount, '
        'hasPendingItems=$hasPendingItems).',
        name: 'DriverDailyEventsBadgeController',
      );
      state = state.copyWith(
        isLoading: false,
        hasPendingItems: hasPendingItems,
        pendingEventsCount: pendingEventsCount,
        pendingReservationsCount: pendingReservationsCount,
        clearError: true,
        lastUpdatedAt: now,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao atualizar badge de eventos: $error',
        name: 'DriverDailyEventsBadgeController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        hasPendingItems: false,
        pendingEventsCount: 0,
        pendingReservationsCount: 0,
        errorMessage: 'Não foi possível atualizar a badge de eventos.',
        lastUpdatedAt: now,
      );
    } finally {
      _refreshInProgress = false;
    }
  }

  Future<List<ScheduledEvent>> _loadEventsForBadge({
    required String driverId,
    required DateTime date,
  }) async {
    try {
      return await _getDriverDailyEvents(driverId: driverId, date: date);
    } on FirebaseException catch (error, stackTrace) {
      if (!_isPermissionDenied(error)) {
        rethrow;
      }
      developer.log(
        'Leitura de eventos negada para badge do motorista; a continuar sem eventos '
        '(driver=$driverId, code=${error.code}).',
        name: 'DriverDailyEventsBadgeController',
        error: error,
        stackTrace: stackTrace,
      );
      return const <ScheduledEvent>[];
    }
  }

  Future<List<Reservation>> _loadReservationsForBadge({
    required String driverId,
    required DateTime date,
  }) async {
    try {
      return await _getDriverDailyReservations(driverId: driverId, date: date);
    } on FirebaseException catch (error, stackTrace) {
      if (!_isPermissionDenied(error)) {
        rethrow;
      }
      developer.log(
        'Leitura de reservas negada para badge do motorista; a continuar sem reservas '
        '(driver=$driverId, code=${error.code}).',
        name: 'DriverDailyEventsBadgeController',
        error: error,
        stackTrace: stackTrace,
      );
      return const <Reservation>[];
    }
  }

  bool _isPermissionDenied(FirebaseException error) {
    return error.plugin == 'cloud_firestore' &&
        error.code == 'permission-denied';
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}

final driverDailyEventsBadgeProvider =
    StateNotifierProvider.autoDispose<
      DriverDailyEventsBadgeController,
      DriverDailyEventsBadgeState
    >((ref) {
      return DriverDailyEventsBadgeController(
        ref.watch(getDriverDailyEventsProvider),
        ref.watch(getDriverDailyReservationsProvider),
        ref.watch(getCurrentUserIdProvider),
      );
    });
