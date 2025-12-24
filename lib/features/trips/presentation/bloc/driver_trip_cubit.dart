import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/trip.dart';
import '../../domain/usecases/update_trip_status.dart';
import '../../domain/usecases/watch_driver_trip.dart';
import 'driver_trip_failure_reason.dart';
import 'driver_trip_state.dart';

class DriverTripCubit extends Cubit<DriverTripState> {
  DriverTripCubit({
    required WatchDriverTripUseCase watchDriverTripUseCase,
    required UpdateTripStatusUseCase updateTripStatusUseCase,
  }) : _watchDriverTripUseCase = watchDriverTripUseCase,
       _updateTripStatusUseCase = updateTripStatusUseCase,
       super(const DriverTripState.initial());

  final WatchDriverTripUseCase _watchDriverTripUseCase;
  final UpdateTripStatusUseCase _updateTripStatusUseCase;
  StreamSubscription<Trip?>? _subscription;

  void initialize(String driverId) {
    log(
      'DriverTripCubit: watching trip for driverId=$driverId.',
      name: 'DriverTripCubit',
    );
    emit(state.copyWith(status: DriverTripStatus.loading, failureReason: null));
    _subscription?.cancel();
    _subscription = _watchDriverTripUseCase
        .execute(driverId)
        .listen(
          (trip) {
            emit(
              state.copyWith(
                status: DriverTripStatus.ready,
                trip: trip,
                failureReason: null,
              ),
            );
          },
          onError: (error, stackTrace) {
            log(
              'DriverTripCubit: watch failed for driverId=$driverId.',
              name: 'DriverTripCubit',
              error: error,
              stackTrace: stackTrace,
            );
            emit(
              state.copyWith(
                status: DriverTripStatus.failure,
                failureReason: DriverTripFailureReason.watchFailed,
              ),
            );
          },
        );
  }

  Future<void> updateStatus({
    required String tripId,
    required TripStatus status,
  }) async {
    log(
      'DriverTripCubit: updating tripId=$tripId to status=${status.name}.',
      name: 'DriverTripCubit',
    );
    emit(state.copyWith(status: DriverTripStatus.loading, failureReason: null));
    try {
      await _updateTripStatusUseCase.execute(tripId, status);
    } catch (error, stackTrace) {
      log(
        'DriverTripCubit: failed to update trip status.',
        name: 'DriverTripCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: DriverTripStatus.failure,
          failureReason: DriverTripFailureReason.updateFailed,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
