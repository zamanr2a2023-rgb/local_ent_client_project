import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/driver.dart';
import '../../domain/usecases/watch_available_drivers.dart';
import 'drivers_event.dart';
import 'drivers_state.dart';

class DriversBloc extends Bloc<DriversEvent, DriversState> {
  DriversBloc({required WatchAvailableDriversUseCase watchAvailableDriversUseCase})
      : _watchAvailableDriversUseCase = watchAvailableDriversUseCase,
        super(DriversState.initial()) {
    on<DriversStarted>(_onDriversStarted);
    on<DriverSelected>(_onDriverSelected);
  }

  final WatchAvailableDriversUseCase _watchAvailableDriversUseCase;
  StreamSubscription<List<Driver>>? _driversSubscription;

  Future<void> _onDriversStarted(
    DriversStarted event,
    Emitter<DriversState> emit,
  ) async {
    log('DriversBloc: starting available drivers subscription.',
        name: 'DriversBloc');
    emit(state.copyWith(status: DriversStatus.loading, errorMessage: null));

    await _driversSubscription?.cancel();
    _driversSubscription = _watchAvailableDriversUseCase.execute().listen(
      (drivers) {
        log(
          'DriversBloc: received ${drivers.length} available drivers.',
          name: 'DriversBloc',
        );
        emit(
          state.copyWith(
            status: DriversStatus.success,
            drivers: drivers,
            errorMessage: null,
          ),
        );
      },
      onError: (error, stackTrace) {
        log(
          'DriversBloc: failed to load available drivers.',
          name: 'DriversBloc',
          error: error,
          stackTrace: stackTrace,
        );
        emit(
          state.copyWith(
            status: DriversStatus.failure,
            errorMessage: _resolveErrorMessage(error),
          ),
        );
      },
    );
  }

  void _onDriverSelected(
    DriverSelected event,
    Emitter<DriversState> emit,
  ) {
    log('DriversBloc: selected driverId=${event.driverId}.',
        name: 'DriversBloc');
    emit(state.copyWith(selectedDriverId: event.driverId));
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
    return super.close();
  }
}
