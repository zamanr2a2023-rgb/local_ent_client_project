import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_draft.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';
import '../../domain/entities/place_details.dart';
import '../../domain/entities/transport_type.dart';

class ReservationDraftController extends StateNotifier<ReservationDraft?> {
  ReservationDraftController()
    : super(ReservationDraft(scheduledAt: DateTime.now()));

  void updateScheduledAt(DateTime scheduledAt) {
    final current = state;
    if (current == null) {
      return;
    }
    state = current.copyWith(scheduledAt: scheduledAt);
    developer.log(
      'Horário da reserva atualizado para $scheduledAt.',
      name: 'ReservationDraftController',
    );
  }

  void updatePickup(PlaceDetails place) {
    final current = state;
    if (current == null) {
      return;
    }
    state = current.copyWith(
      pickup: TripLocation(
        latitude: place.latitude,
        longitude: place.longitude,
        address: place.formattedAddress,
      ),
    );
    developer.log(
      'Recolha da reserva atualizada para ${place.formattedAddress}.',
      name: 'ReservationDraftController',
    );
  }

  void updateDestination(PlaceDetails place) {
    final current = state;
    if (current == null) {
      return;
    }
    state = current.copyWith(
      destination: TripLocation(
        latitude: place.latitude,
        longitude: place.longitude,
        address: place.formattedAddress,
      ),
    );
    developer.log(
      'Destino da reserva atualizado para ${place.formattedAddress}.',
      name: 'ReservationDraftController',
    );
  }

  void updateTransportType(TransportType type) {
    final current = state;
    if (current == null) {
      return;
    }
    state = current.copyWith(
      transportType: TripTransportType(id: type.id, name: type.name),
    );
    developer.log(
      'Tipo de transporte da reserva atualizado para ${type.name}.',
      name: 'ReservationDraftController',
    );
  }

  void loadFromReservation(Reservation reservation) {
    state = ReservationDraft(
      scheduledAt: reservation.scheduledAt,
      pickup: reservation.pickup,
      destination: reservation.destination,
      transportType: reservation.transportType,
    );
    developer.log(
      'Rascunho de reserva carregado (${reservation.id}).',
      name: 'ReservationDraftController',
    );
  }

  void clear() {
    state = ReservationDraft(scheduledAt: DateTime.now());
    developer.log(
      'Rascunho de reserva limpo.',
      name: 'ReservationDraftController',
    );
  }
}

final reservationDraftProvider =
    StateNotifierProvider.autoDispose<
      ReservationDraftController,
      ReservationDraft?
    >((ref) {
      return ReservationDraftController();
    });
