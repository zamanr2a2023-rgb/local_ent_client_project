import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/driver.dart';
import '../../domain/entities/driver_live_location.dart';
import '../../domain/usecases/watch_available_drivers.dart';
import '../../domain/usecases/watch_driver_live_location.dart';
import 'drivers_event.dart';
import 'drivers_state.dart';

class DriversBloc extends Bloc<DriversEvent, DriversState> {
  DriversBloc({
    required WatchAvailableDriversUseCase watchAvailableDriversUseCase,
    required WatchDriverLiveLocationUseCase watchDriverLiveLocationUseCase,
  })  : _watchAvailableDriversUseCase = watchAvailableDriversUseCase,
        _watchDriverLiveLocationUseCase = watchDriverLiveLocationUseCase,
        super(DriversState.initial()) {
    on<DriversStarted>(_onDriversStarted);
    on<AvailableDriversUpdated>(_onAvailableDriversUpdated);
    on<DriversFailed>(_onDriversFailed);
    on<DriverLocationUpdated>(_onDriverLocationUpdated);
    on<DriverSelected>(_onDriverSelected);
  }

  final WatchAvailableDriversUseCase _watchAvailableDriversUseCase;
  final WatchDriverLiveLocationUseCase _watchDriverLiveLocationUseCase;
  StreamSubscription<List<Driver>>? _driversSubscription;
  final Map<String, StreamSubscription<DriverLiveLocation>>
      _locationSubscriptions =
      <String, StreamSubscription<DriverLiveLocation>>{};

  Future<void> _onDriversStarted(
    DriversStarted event,
    Emitter<DriversState> emit,
  ) async {
    log('DriversBloc: starting available drivers subscription.',
        name: 'DriversBloc');
    emit(state.copyWith(status: DriversStatus.loading, errorMessage: null));

    await _driversSubscription?.cancel();
    _driversSubscription = _watchAvailableDriversUseCase.execute().listen(
      (drivers) => add(AvailableDriversUpdated(drivers)),
      onError: (error, stackTrace) {
        log(
          'DriversBloc: failed to load available drivers.',
          name: 'DriversBloc',
          error: error,
          stackTrace: stackTrace,
        );
        add(DriversFailed(_resolveErrorMessage(error)));
      },
    );
  }

  Future<void> _onAvailableDriversUpdated(
    AvailableDriversUpdated event,
    Emitter<DriversState> emit,
  ) async {
    log(
      'DriversBloc: received ${event.drivers.length} available drivers.',
      name: 'DriversBloc',
    );

    final driverIds = event.drivers.map((driver) => driver.id).toSet();
    await _syncLocationSubscriptions(driverIds);

    final updatedLocations = Map<String, DriverLiveLocation>.from(
      state.liveLocations,
    )..removeWhere((driverId, _) => !driverIds.contains(driverId));

    final selectedDriverId = driverIds.contains(state.selectedDriverId)
        ? state.selectedDriverId
        : null;

    emit(
      state.copyWith(
        status: DriversStatus.success,
        drivers: event.drivers,
        liveLocations: updatedLocations,
        selectedDriverId: selectedDriverId,
        errorMessage: null,
      ),
    );
  }

  void _onDriversFailed(
    DriversFailed event,
    Emitter<DriversState> emit,
  ) {
    emit(
      state.copyWith(
        status: DriversStatus.failure,
        errorMessage: event.message,
      ),
    );
  }

  void _onDriverLocationUpdated(
    DriverLocationUpdated event,
    Emitter<DriversState> emit,
  ) {
    final updatedLocations = Map<String, DriverLiveLocation>.from(
      state.liveLocations,
    )..[event.location.driverId] = event.location;
    emit(state.copyWith(liveLocations: updatedLocations));
  }

  void _onDriverSelected(
    DriverSelected event,
    Emitter<DriversState> emit,
  ) {
    log('DriversBloc: selected driverId=${event.driverId}.',
        name: 'DriversBloc');
    emit(state.copyWith(selectedDriverId: event.driverId));
  }

  Future<void> _syncLocationSubscriptions(Set<String> driverIds) async {
    final existingIds = _locationSubscriptions.keys.toSet();
    final removedIds = existingIds.difference(driverIds);
    final newIds = driverIds.difference(existingIds);

    for (final driverId in removedIds) {
      await _locationSubscriptions[driverId]?.cancel();
      _locationSubscriptions.remove(driverId);
    }

    for (final driverId in newIds) {
      final subscription = _watchDriverLiveLocationUseCase
          .execute(driverId)
          .listen(
        (location) => add(DriverLocationUpdated(location)),
        onError: (error, stackTrace) {
          log(
            'DriversBloc: live location stream failed for $driverId.',
            name: 'DriversBloc',
            error: error,
            stackTrace: stackTrace,
          );
        },
      );
      _locationSubscriptions[driverId] = subscription;
    }
  }

  String _resolveErrorMessage(Object error) {
    if (error is FormatException) {
      return error.message;
    }
    return 'Unable to load drivers right now. Please try again.';
  }

  @override
  Future<void> close() async {
    log('DriversBloc: closing subscriptions.', name: 'DriversBloc');
    await _driversSubscription?.cancel();
    for (final subscription in _locationSubscriptions.values) {
      await subscription.cancel();
    }
    _locationSubscriptions.clear();
    return super.close();
  }
}
