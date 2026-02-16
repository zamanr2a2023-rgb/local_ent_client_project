import 'dart:developer' as developer;

import '../../../../core/domain/value_objects/money.dart';
import '../entities/trip.dart';
import '../entities/trip_state.dart';
import '../entities/trip_surcharge_status.dart';
import '../repositories/trip_repository.dart';

class ProposeTripSurcharge {
  ProposeTripSurcharge(this._tripRepository);

  final TripRepository _tripRepository;

  Future<void> call({
    required Trip trip,
    required String driverId,
    required Money amount,
    required String reason,
  }) async {
    if (trip.state == TripState.chargeApplied) {
      developer.log(
        'Sobretaxa não permitida após cobrança.',
        name: 'ProposeTripSurcharge',
      );
      throw StateError('Trip já cobrada');
    }
    if (amount.amountMinor <= 0 || reason.trim().isEmpty) {
      developer.log(
        'Dados inválidos para sobretaxa.',
        name: 'ProposeTripSurcharge',
      );
      throw ArgumentError('Dados inválidos');
    }
    if (trip.surchargeRequest.status == TripSurchargeStatus.requested ||
        trip.surchargeRequest.status == TripSurchargeStatus.approved) {
      developer.log(
        'Sobretaxa já pendente ou aprovada para a viagem ${trip.id}.',
        name: 'ProposeTripSurcharge',
      );
      throw StateError('Sobretaxa pendente ou aprovada');
    }
    developer.log(
      'Motorista a propor sobretaxa na viagem ${trip.id}.',
      name: 'ProposeTripSurcharge',
    );
    await _tripRepository.proposeTripSurcharge(
      trip: trip,
      driverId: driverId,
      amount: amount,
      reason: reason.trim(),
    );
  }
}
