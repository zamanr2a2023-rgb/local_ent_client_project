import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/get_driver_trips.dart';

class DriverTripsOverviewState {
  const DriverTripsOverviewState({
    required this.isLoading,
    required this.trips,
    required this.dateRange,
    required this.errorMessage,
  });

  final bool isLoading;
  final List<Trip> trips;
  final TripDateRange dateRange;
  final String? errorMessage;

  DriverTripsOverviewState copyWith({
    bool? isLoading,
    List<Trip>? trips,
    TripDateRange? dateRange,
    String? errorMessage,
  }) {
    return DriverTripsOverviewState(
      isLoading: isLoading ?? this.isLoading,
      trips: trips ?? this.trips,
      dateRange: dateRange ?? this.dateRange,
      errorMessage: errorMessage,
    );
  }
}

class DriverTripsOverviewController
    extends StateNotifier<DriverTripsOverviewState> {
  DriverTripsOverviewController(
    this._getDriverTrips,
    this._getCurrentUserId,
  ) : super(
        DriverTripsOverviewState(
          isLoading: false,
          trips: const [],
          dateRange: _todayRange(),
          errorMessage: null,
        ),
      );

  final GetDriverTrips _getDriverTrips;
  final GetCurrentUserId _getCurrentUserId;

  Future<void> load() async {
    final driverId = _getCurrentUserId();
    if (driverId == null || driverId.isEmpty) {
      developer.log(
        'Motorista autenticado indisponível para viagens.',
        name: 'DriverTripsOverviewController',
      );
      state = state.copyWith(
        errorMessage: 'Não foi possível obter o motorista autenticado.',
      );
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    developer.log(
      'A carregar viagens do motorista.',
      name: 'DriverTripsOverviewController',
    );
    try {
      final trips = await _getDriverTrips(
        driverId: driverId,
        dateRange: state.dateRange,
      );
      developer.log(
        'Viagens carregadas: ${trips.length}.',
        name: 'DriverTripsOverviewController',
      );
      state = state.copyWith(isLoading: false, trips: trips);
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar viagens do motorista: $error',
        name: 'DriverTripsOverviewController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível carregar as viagens.',
      );
    }
  }

  Future<void> updateDateRange(TripDateRange range) async {
    developer.log(
      'A atualizar intervalo de datas para ${range.start} - ${range.end}.',
      name: 'DriverTripsOverviewController',
    );
    state = state.copyWith(dateRange: range, errorMessage: null);
    await load();
  }

  Future<void> resetToToday() async {
    developer.log(
      'A definir intervalo para hoje.',
      name: 'DriverTripsOverviewController',
    );
    state = state.copyWith(dateRange: _todayRange(), errorMessage: null);
    await load();
  }

  static TripDateRange _todayRange() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return TripDateRange(start: start, end: end);
  }
}

final driverTripsOverviewProvider =
    StateNotifierProvider.autoDispose<
      DriverTripsOverviewController,
      DriverTripsOverviewState
    >((ref) {
      return DriverTripsOverviewController(
        ref.watch(getDriverTripsProvider),
        ref.watch(getCurrentUserIdProvider),
      )..load();
    });
