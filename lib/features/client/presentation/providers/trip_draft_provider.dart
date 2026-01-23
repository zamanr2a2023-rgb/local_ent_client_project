import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip_draft.dart';

class TripDraftController extends StateNotifier<TripDraft?> {
  TripDraftController() : super(null);

  void updateDestination({
    required double latitude,
    required double longitude,
    required String address,
  }) {
    state = TripDraft(
      destinationLatitude: latitude,
      destinationLongitude: longitude,
      destinationAddress: address,
    );
    developer.log(
      'Destino atualizado para $address.',
      name: 'TripDraftController',
    );
  }

  void clear() {
    state = null;
    developer.log(
      'Rascunho de viagem limpo.',
      name: 'TripDraftController',
    );
  }
}

final tripDraftProvider = StateNotifierProvider.autoDispose<
    TripDraftController, TripDraft?>((ref) {
  return TripDraftController();
});
