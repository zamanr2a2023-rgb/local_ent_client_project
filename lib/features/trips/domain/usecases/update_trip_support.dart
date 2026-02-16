import 'dart:developer' as developer;

import '../repositories/trip_repository.dart';

class UpdateTripSupport {
  const UpdateTripSupport(this._repository);

  final TripRepository _repository;

  Future<void> call({
    required String tripId,
    String? supportNote,
    String? supportStatus,
    required String supportUpdatedBy,
  }) {
    developer.log(
      'A atualizar suporte da viagem $tripId.',
      name: 'UpdateTripSupport',
    );
    return _repository.updateTripSupport(
      tripId: tripId,
      supportNote: supportNote,
      supportStatus: supportStatus,
      supportUpdatedBy: supportUpdatedBy,
    );
  }
}
