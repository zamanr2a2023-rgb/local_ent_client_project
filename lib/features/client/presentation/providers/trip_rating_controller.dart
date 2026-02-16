import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/exceptions/trip_rating_exceptions.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/submit_trip_rating.dart';

class TripRatingState {
  const TripRatingState({
    this.rating = 0,
    this.feedback = '',
    this.isSubmitting = false,
    this.didSubmit = false,
    this.errorCode,
  });

  final int rating;
  final String feedback;
  final bool isSubmitting;
  final bool didSubmit;
  final String? errorCode;

  TripRatingState copyWith({
    int? rating,
    String? feedback,
    bool? isSubmitting,
    bool? didSubmit,
    String? errorCode,
  }) {
    return TripRatingState(
      rating: rating ?? this.rating,
      feedback: feedback ?? this.feedback,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      didSubmit: didSubmit ?? this.didSubmit,
      errorCode: errorCode,
    );
  }
}

class TripRatingController extends StateNotifier<TripRatingState> {
  TripRatingController({required SubmitTripRating submitTripRating})
    : _submitTripRating = submitTripRating,
      super(const TripRatingState());

  final SubmitTripRating _submitTripRating;

  void updateRating(int rating) {
    state = state.copyWith(rating: rating, errorCode: null, didSubmit: false);
  }

  void updateFeedback(String feedback) {
    state = state.copyWith(feedback: feedback, errorCode: null);
  }

  Future<void> submit({required Trip trip, required String clientId}) async {
    if (state.isSubmitting) {
      return;
    }
    if (state.rating <= 0) {
      state = state.copyWith(errorCode: 'missing_rating');
      return;
    }
    developer.log(
      'Cliente a submeter avaliação da viagem ${trip.id}.',
      name: 'TripRatingController',
      level: 1000,
    );
    state = state.copyWith(isSubmitting: true, errorCode: null);
    try {
      await _submitTripRating(
        tripId: trip.id,
        stars: state.rating,
        feedback: state.feedback,
        clientId: clientId,
      );
      state = state.copyWith(isSubmitting: false, didSubmit: true);
    } on TripRatingInvalidStarsException catch (error) {
      developer.log(
        'Avaliação inválida para a viagem ${trip.id}: $error',
        name: 'TripRatingController',
      );
      state = state.copyWith(
        isSubmitting: false,
        errorCode: 'invalid_rating',
      );
    } on TripRatingMissingClientException catch (error) {
      developer.log(
        'Cliente em falta para avaliação da viagem ${trip.id}: $error',
        name: 'TripRatingController',
      );
      state = state.copyWith(
        isSubmitting: false,
        errorCode: 'missing_client',
      );
    } catch (error) {
      developer.log(
        'Erro ao submeter avaliação da viagem ${trip.id}: $error',
        name: 'TripRatingController',
      );
      state = state.copyWith(
        isSubmitting: false,
        errorCode: 'submit_failed',
      );
    }
  }

  void clearOutcome() {
    state = state.copyWith(didSubmit: false, errorCode: null);
  }
}

final tripRatingControllerProvider = StateNotifierProvider.autoDispose
    .family<TripRatingController, TripRatingState, String>((ref, tripId) {
      return TripRatingController(
        submitTripRating: ref.watch(submitTripRatingProvider),
      );
    });
