import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/trip.dart';
import '../../domain/usecases/update_trip_status.dart';
import '../../domain/usecases/watch_driver_requests.dart';
import 'driver_requests_state.dart';

class DriverRequestsCubit extends Cubit<DriverRequestsState> {
  DriverRequestsCubit({
    required WatchDriverRequestsUseCase watchDriverRequestsUseCase,
    required UpdateTripStatusUseCase updateTripStatusUseCase,
  }) : _watchDriverRequestsUseCase = watchDriverRequestsUseCase,
       _updateTripStatusUseCase = updateTripStatusUseCase,
       super(const DriverRequestsState.initial());

  final WatchDriverRequestsUseCase _watchDriverRequestsUseCase;
  final UpdateTripStatusUseCase _updateTripStatusUseCase;
  StreamSubscription<List<Trip>>? _subscription;

  void initialize(String driverId) {
    log(
      'DriverRequestsCubit: watching requests for driverId=$driverId.',
      name: 'DriverRequestsCubit',
    );
    emit(state.copyWith(status: DriverRequestsStatus.loading, message: null));
    _subscription?.cancel();
    _subscription = _watchDriverRequestsUseCase
        .execute(driverId)
        .listen(
          (requests) {
            final selectedTripId =
                requests.any((trip) => trip.id == state.selectedTripId)
                ? state.selectedTripId
                : null;
            emit(
              state.copyWith(
                status: DriverRequestsStatus.ready,
                requests: requests,
                selectedTripId: selectedTripId,
                isUpdating: false,
                message: null,
              ),
            );
          },
          onError: (error, stackTrace) {
            log(
              'DriverRequestsCubit: request stream failed.',
              name: 'DriverRequestsCubit',
              error: error,
              stackTrace: stackTrace,
            );
            emit(
              state.copyWith(
                status: DriverRequestsStatus.failure,
                message: _resolveErrorMessage(error),
                isUpdating: false,
              ),
            );
          },
        );
  }

  void selectTrip(String tripId) {
    log(
      'DriverRequestsCubit: selected tripId=$tripId.',
      name: 'DriverRequestsCubit',
    );
    emit(state.copyWith(selectedTripId: tripId, message: null));
  }

  Future<void> acceptTrip(String tripId) async {
    await _updateStatus(tripId, TripStatus.accepted);
  }

  Future<void> rejectTrip(String tripId) async {
    await _updateStatus(tripId, TripStatus.cancelled);
  }

  Future<void> _updateStatus(String tripId, TripStatus status) async {
    emit(state.copyWith(isUpdating: true, message: null));
    try {
      await _updateTripStatusUseCase.execute(tripId, status);
      log(
        'DriverRequestsCubit: tripId=$tripId updated to ${status.name}.',
        name: 'DriverRequestsCubit',
      );
    } catch (error, stackTrace) {
      log(
        'DriverRequestsCubit: failed to update trip status.',
        name: 'DriverRequestsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: DriverRequestsStatus.failure,
          message: _resolveErrorMessage(error),
          isUpdating: false,
        ),
      );
    }
  }

  String _resolveErrorMessage(Object error) {
    if (error is Failure) {
      return error.message;
    }
    return 'Unable to update trip request.';
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
