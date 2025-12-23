import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/driver.dart';
import '../../domain/usecases/set_driver_availability.dart';
import '../../domain/usecases/watch_available_drivers.dart';
import 'driver_status_state.dart';

class DriverStatusCubit extends Cubit<DriverStatusState> {
  DriverStatusCubit({
    required WatchAvailableDriversUseCase watchAvailableDriversUseCase,
    required SetDriverAvailabilityUseCase setDriverAvailabilityUseCase,
  }) : _watchAvailableDriversUseCase = watchAvailableDriversUseCase,
       _setDriverAvailabilityUseCase = setDriverAvailabilityUseCase,
       super(const DriverStatusState.initial());

  final WatchAvailableDriversUseCase _watchAvailableDriversUseCase;
  final SetDriverAvailabilityUseCase _setDriverAvailabilityUseCase;
  StreamSubscription<List<Driver>>? _subscription;
  String? _driverId;

  void initialize(String driverId) {
    _driverId = driverId;
    emit(state.copyWith(status: DriverStatusType.loading, message: null));
    _subscription?.cancel();
    _subscription = _watchAvailableDriversUseCase.execute().listen(
      (drivers) {
        final isOnline = drivers.any((driver) => driver.id == driverId);
        emit(
          state.copyWith(
            status: DriverStatusType.ready,
            isOnline: isOnline,
            isSaving: false,
            message: null,
          ),
        );
      },
      onError: (error, stackTrace) {
        log(
          'DriverStatusCubit: failed to watch availability.',
          name: 'DriverStatusCubit',
          error: error,
          stackTrace: stackTrace,
        );
        emit(
          state.copyWith(
            status: DriverStatusType.failure,
            message: _resolveErrorMessage(error),
            isSaving: false,
          ),
        );
      },
    );
  }

  Future<void> setAvailability(bool isOnline) async {
    final driverId = _driverId;
    if (driverId == null) {
      return;
    }
    log(
      'DriverStatusCubit: updating availability for driverId=$driverId '
      'to $isOnline.',
      name: 'DriverStatusCubit',
    );
    emit(state.copyWith(isSaving: true, message: null));
    try {
      await _setDriverAvailabilityUseCase.execute(
        driverId: driverId,
        isAvailable: isOnline,
      );
    } catch (error, stackTrace) {
      log(
        'DriverStatusCubit: failed to update availability.',
        name: 'DriverStatusCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: DriverStatusType.failure,
          message: _resolveErrorMessage(error),
          isSaving: false,
        ),
      );
    }
  }

  String _resolveErrorMessage(Object error) {
    if (error is Failure) {
      return error.message;
    }
    if (error is StateError) {
      return error.message;
    }
    return 'Unable to update driver availability.';
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
