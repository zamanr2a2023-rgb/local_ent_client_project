import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/device_location.dart';
import '../../domain/usecases/watch_device_location.dart';
import 'device_location_state.dart';

class DeviceLocationCubit extends Cubit<DeviceLocationState> {
  DeviceLocationCubit({
    required WatchDeviceLocationUseCase watchDeviceLocationUseCase,
  }) : _watchDeviceLocationUseCase = watchDeviceLocationUseCase,
       super(const DeviceLocationState.initial());

  final WatchDeviceLocationUseCase _watchDeviceLocationUseCase;
  StreamSubscription<DeviceLocation>? _subscription;

  void start() {
    if (_subscription != null) {
      return;
    }
    emit(state.copyWith(status: DeviceLocationStatus.loading, message: null));
    _subscription = _watchDeviceLocationUseCase.execute().listen(
      (location) {
        emit(
          state.copyWith(
            status: DeviceLocationStatus.active,
            location: location,
            message: null,
          ),
        );
      },
      onError: (error, stackTrace) {
        log(
          'DeviceLocationCubit: location stream failed.',
          name: 'DeviceLocationCubit',
          error: error,
          stackTrace: stackTrace,
        );
        emit(
          state.copyWith(
            status: DeviceLocationStatus.failure,
            message: _resolveErrorMessage(error),
          ),
        );
      },
    );
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    emit(const DeviceLocationState.initial());
  }

  String _resolveErrorMessage(Object error) {
    if (error is StateError) {
      return error.message;
    }
    return 'Unable to access device location.';
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
