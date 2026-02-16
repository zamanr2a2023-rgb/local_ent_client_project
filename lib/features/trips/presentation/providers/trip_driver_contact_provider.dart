import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/trip_driver_contact.dart';
import '../../application/providers/trips_domain_providers.dart';

@immutable
class TripDriverContactRequest {
  final String tripId;
  final String driverId;

  const TripDriverContactRequest({
    required this.tripId,
    required this.driverId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripDriverContactRequest &&
          runtimeType == other.runtimeType &&
          tripId == other.tripId &&
          driverId == other.driverId;

  @override
  int get hashCode => Object.hash(tripId, driverId);
}

final tripDriverContactProvider =
    FutureProvider.family<TripDriverContact?, TripDriverContactRequest>(
      (ref, request) async {
        if (request.tripId.isEmpty || request.driverId.isEmpty) {
          developer.log(
            'Sem driverId ou tripId para obter contacto do motorista.',
            name: 'TripDriverContactProvider',
          );
          return null;
        }
        final getContact = ref.watch(getTripDriverContactProvider);
        return getContact(
          tripId: request.tripId,
          driverId: request.driverId,
        );
      },
    );
