import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../../events/domain/entities/scheduled_event.dart';
import '../../../events/application/providers/events_domain_providers.dart';
import '../../../events/domain/usecases/get_driver_daily_events.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/domain/usecases/get_driver_daily_reservations.dart';

class DriverDailyEventsState {
  const DriverDailyEventsState({
    required this.isLoading,
    required this.events,
    required this.reservations,
    required this.errorMessage,
    required this.sortOrder,
  });

  final bool isLoading;
  final List<ScheduledEvent> events;
  final List<Reservation> reservations;
  final String? errorMessage;
  final SortOrder sortOrder;

  DriverDailyEventsState copyWith({
    bool? isLoading,
    List<ScheduledEvent>? events,
    List<Reservation>? reservations,
    String? errorMessage,
    SortOrder? sortOrder,
  }) {
    return DriverDailyEventsState(
      isLoading: isLoading ?? this.isLoading,
      events: events ?? this.events,
      reservations: reservations ?? this.reservations,
      errorMessage: errorMessage,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class DriverDailyEventsController
    extends StateNotifier<DriverDailyEventsState> {
  DriverDailyEventsController(
    this._getDriverDailyEvents,
    this._getDriverDailyReservations,
    this._getCurrentUserId,
  ) : super(
        const DriverDailyEventsState(
          isLoading: false,
          events: [],
          reservations: [],
          errorMessage: null,
          sortOrder: SortOrder.descending,
        ),
      );

  final GetDriverDailyEvents _getDriverDailyEvents;
  final GetDriverDailyReservations _getDriverDailyReservations;
  final GetCurrentUserId _getCurrentUserId;

  Future<void> load() async {
    final sortOrder = state.sortOrder;
    final driverId = _getCurrentUserId();
    if (driverId == null || driverId.isEmpty) {
      developer.log(
        'Motorista autenticado indisponível para eventos diários.',
        name: 'DriverDailyEventsController',
      );
      state = state.copyWith(
        errorMessage: 'Não foi possível obter o motorista autenticado.',
      );
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    final today = DateTime.now();
    developer.log(
      'A carregar eventos diários do motorista.',
      name: 'DriverDailyEventsController',
    );
    try {
      final results = await Future.wait([
        _getDriverDailyEvents(
          driverId: driverId,
          date: today,
          sortOrder: sortOrder,
        ),
        _getDriverDailyReservations(
          driverId: driverId,
          date: today,
          sortOrder: sortOrder,
        ),
      ]);
      final events = results[0] as List<ScheduledEvent>;
      final reservations = results[1] as List<Reservation>;
      developer.log(
        'Eventos diários carregados: ${events.length}, reservas: ${reservations.length}.',
        name: 'DriverDailyEventsController',
      );
      state = state.copyWith(
        isLoading: false,
        events: events,
        reservations: reservations,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar eventos diários: $error',
        name: 'DriverDailyEventsController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível carregar os eventos do dia.',
      );
    }
  }

  Future<void> updateSortOrder(SortOrder sortOrder) async {
    if (sortOrder == state.sortOrder) {
      return;
    }
    state = state.copyWith(sortOrder: sortOrder);
    await load();
  }
}

final driverDailyEventsProvider =
    StateNotifierProvider.autoDispose<
      DriverDailyEventsController,
      DriverDailyEventsState
    >((ref) {
      return DriverDailyEventsController(
        ref.watch(getDriverDailyEventsProvider),
        ref.watch(getDriverDailyReservationsProvider),
        ref.watch(getCurrentUserIdProvider),
      )..load();
    });
