import 'dart:developer' as developer;

import '../entities/trip_driver_contact.dart';
import '../repositories/trip_driver_contact_repository.dart';

class GetTripDriverContact {
  final TripDriverContactRepository contactRepository;

  const GetTripDriverContact(this.contactRepository);

  Future<TripDriverContact?> call({
    required String tripId,
    required String driverId,
  }) async {
    if (tripId.isEmpty || driverId.isEmpty) {
      developer.log(
        'Sem tripId ou driverId para obter contacto do motorista.',
        name: 'GetTripDriverContact',
      );
      return null;
    }

    final snapshot = await contactRepository.fetchContactSnapshot(tripId);
    if (snapshot != null) {
      return snapshot;
    }
    developer.log(
      'Sem snapshot de contacto para a viagem $tripId. '
      'A UI usará os dados embutidos na viagem.',
      name: 'GetTripDriverContact',
      level: 1000,
    );
    return null;
  }
}
