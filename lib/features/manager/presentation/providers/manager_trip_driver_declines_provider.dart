import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip_event_type.dart';
import '../../../trips/domain/entities/trip_state.dart';

class ManagerTripDriverDeclineEntry {
  const ManagerTripDriverDeclineEntry({
    required this.eventId,
    required this.driverId,
    required this.reason,
    required this.occurredAt,
  });

  final String eventId;
  final String driverId;
  final String reason;
  final DateTime? occurredAt;
}

final managerTripDriverDeclinesProvider = FutureProvider.autoDispose
    .family<List<ManagerTripDriverDeclineEntry>, String>((ref, tripId) async {
      developer.log(
        'A carregar recusas de motorista para a viagem $tripId.',
        name: 'ManagerTripDriverDeclinesProvider',
      );
      final events = await ref.watch(getTripEventsProvider)(tripId: tripId);
      final declines =
          events
              .where(
                (event) =>
                    event.type == TripEventType.stateTransition &&
                    event.toState == TripState.driverDeclined,
              )
              .map(
                (event) => ManagerTripDriverDeclineEntry(
                  eventId: event.id,
                  driverId: event.actorId,
                  reason: (event.metadata['reason'] as String?)?.trim() ?? '',
                  occurredAt: event.createdAt,
                ),
              )
              .toList()
            ..sort((a, b) {
              final aDate = a.occurredAt;
              final bDate = b.occurredAt;
              if (aDate == null && bDate == null) {
                return 0;
              }
              if (aDate == null) {
                return 1;
              }
              if (bDate == null) {
                return -1;
              }
              return bDate.compareTo(aDate);
            });
      developer.log(
        'Recusas carregadas para $tripId: ${declines.length}.',
        name: 'ManagerTripDriverDeclinesProvider',
      );
      return declines;
    });
