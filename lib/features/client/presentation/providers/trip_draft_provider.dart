import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip_draft.dart';
import '../../domain/entities/transport_type.dart';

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
      pickupLatitude: state?.pickupLatitude,
      pickupLongitude: state?.pickupLongitude,
      pickupAddress: state?.pickupAddress,
      transportType: state?.transportType,
    );
    developer.log(
      'Destino atualizado para $address.',
      name: 'TripDraftController',
    );
  }

  void updatePickup({
    required double latitude,
    required double longitude,
    required String address,
  }) {
    final current = state;
    if (current == null) {
      developer.log(
        'Tentativa de atualizar recolha sem rascunho.',
        name: 'TripDraftController',
      );
      return;
    }
    state = current.copyWith(
      pickupLatitude: latitude,
      pickupLongitude: longitude,
      pickupAddress: address,
    );
    developer.log(
      'Local de recolha atualizado para $address.',
      name: 'TripDraftController',
    );
  }

  void updateTransportType({
    required TransportType transportType,
  }) {
    final current = state;
    if (current == null) {
      developer.log(
        'Tentativa de atualizar tipo de transporte sem rascunho.',
        name: 'TripDraftController',
      );
      return;
    }
    state = current.copyWith(transportType: transportType);
    developer.log(
      'Tipo de transporte atualizado para ${transportType.name}.',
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
