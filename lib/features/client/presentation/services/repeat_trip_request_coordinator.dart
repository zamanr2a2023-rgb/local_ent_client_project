import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../providers/trip_draft_provider.dart';

class RepeatTripRequestCoordinator {
  const RepeatTripRequestCoordinator(this._ref);

  final WidgetRef _ref;

  bool prepareDraftFromTripRoute({
    required Trip trip,
    required String source,
  }) {
    final pickupAddress = trip.pickup.address.trim();
    final destinationAddress = trip.destination.address.trim();
    if (pickupAddress.isEmpty || destinationAddress.isEmpty) {
      developer.log(
        'CRITICAL: percurso inválido para repetição rápida '
        '(trip=${trip.id}, source=$source).',
        name: 'RepeatTripRequestCoordinator',
        level: 1000,
      );
      return false;
    }

    final draftController = _ref.read(tripDraftProvider.notifier);
    draftController.clear();
    draftController.updateDestination(
      latitude: trip.destination.latitude,
      longitude: trip.destination.longitude,
      address: destinationAddress,
    );
    draftController.updatePickup(
      latitude: trip.pickup.latitude,
      longitude: trip.pickup.longitude,
      address: pickupAddress,
    );
    developer.log(
      'Rascunho preparado para repetição rápida '
      '(trip=${trip.id}, source=$source).',
      name: 'RepeatTripRequestCoordinator',
      level: 1000,
    );
    return true;
  }
}
