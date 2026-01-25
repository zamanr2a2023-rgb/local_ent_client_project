import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_state.dart';
import '../entities/trip_surcharge_status.dart';
import '../repositories/trip_repository.dart';

class RespondTripSurcharge {
  RespondTripSurcharge(this._tripRepository);

  final TripRepository _tripRepository;

  Future<void> call({
    required Trip trip,
    required String clientId,
    required bool isApproved,
  }) async {
    if (trip.state == TripState.chargeApplied) {
      developer.log(
        'Resposta à sobretaxa ignorada após cobrança.',
        name: 'RespondTripSurcharge',
      );
      throw StateError('Trip já cobrada');
    }
    if (trip.surchargeRequest.status != TripSurchargeStatus.requested) {
      developer.log(
        'Nenhuma sobretaxa pendente para a viagem ${trip.id}.',
        name: 'RespondTripSurcharge',
      );
      throw StateError('Sobretaxa indisponível');
    }
    developer.log(
      'Cliente a responder à sobretaxa na viagem ${trip.id}.',
      name: 'RespondTripSurcharge',
    );
    await _tripRepository.respondTripSurcharge(
      trip: trip,
      clientId: clientId,
      isApproved: isApproved,
    );
  }
}
