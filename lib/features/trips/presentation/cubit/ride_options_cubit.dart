import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_ride_options.dart';
import 'ride_options_failure_reason.dart';
import 'ride_options_state.dart';

class RideOptionsCubit extends Cubit<RideOptionsState> {
  RideOptionsCubit({
    required GetRideOptionsUseCase getRideOptionsUseCase,
  }) : _getRideOptionsUseCase = getRideOptionsUseCase,
       super(RideOptionsState.initial());

  final GetRideOptionsUseCase _getRideOptionsUseCase;

  Future<void> load() async {
    if (state.status == RideOptionsStatus.loading) {
      return;
    }
    emit(state.copyWith(status: RideOptionsStatus.loading));
    try {
      final options = await _getRideOptionsUseCase.execute();
      emit(
        state.copyWith(
          status: RideOptionsStatus.success,
          options: options,
          failureReason: null,
        ),
      );
      log(
        'Loaded ${options.length} ride options.',
        name: 'RideOptionsCubit',
      );
    } catch (error, stackTrace) {
      log(
        'Ride options load failed.',
        name: 'RideOptionsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: RideOptionsStatus.failure,
          failureReason: RideOptionsFailureReason.loadFailed,
        ),
      );
    }
  }
}
