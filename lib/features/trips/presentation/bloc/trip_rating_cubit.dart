import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/trip_rating.dart';
import '../../domain/usecases/submit_trip_rating.dart';
import 'trip_rating_state.dart';

class TripRatingCubit extends Cubit<TripRatingState> {
  TripRatingCubit({required SubmitTripRatingUseCase submitTripRatingUseCase})
      : _submitTripRatingUseCase = submitTripRatingUseCase,
        super(const TripRatingState.initial());

  final SubmitTripRatingUseCase _submitTripRatingUseCase;

  void updateRating(int rating) {
    emit(
      state.copyWith(
        status: TripRatingStatus.ready,
        rating: rating,
        clearFailure: true,
      ),
    );
  }

  void updateFeedback(String feedback) {
    emit(
      state.copyWith(
        status: TripRatingStatus.ready,
        feedback: feedback,
      ),
    );
  }

  Future<void> submit(String tripId) async {
    final rating = state.rating;
    if (rating == null) {
      log(
        'TripRatingCubit: submit ignored, missing rating for tripId=$tripId.',
        name: 'TripRatingCubit',
      );
      return;
    }
    log(
      'TripRatingCubit: submitting rating for tripId=$tripId.',
      name: 'TripRatingCubit',
    );
    emit(
      state.copyWith(
        status: TripRatingStatus.submitting,
        clearFailure: true,
      ),
    );
    try {
      await _submitTripRatingUseCase.execute(
        TripRating(
          tripId: tripId,
          rating: rating,
          feedback: state.feedback.isEmpty ? null : state.feedback,
          submittedAt: DateTime.now(),
        ),
      );
      emit(state.copyWith(status: TripRatingStatus.submitted));
    } catch (error, stackTrace) {
      log(
        'TripRatingCubit: failed to submit rating for tripId=$tripId.',
        name: 'TripRatingCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: TripRatingStatus.failure,
          failureReason: TripRatingFailureReason.submitFailed,
        ),
      );
    }
  }
}
