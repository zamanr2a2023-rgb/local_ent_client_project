import 'dart:developer' as developer;

import '../../../auth/domain/repositories/user_profile_repository.dart';
import '../entities/trip_driver_contact.dart';
import '../repositories/trip_driver_contact_repository.dart';

class GetTripDriverContact {
  final TripDriverContactRepository contactRepository;
  final UserProfileRepository userProfileRepository;

  const GetTripDriverContact(
    this.contactRepository,
    this.userProfileRepository,
  );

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

    try {
      final profile = await userProfileRepository.fetchProfile(driverId);
      if (profile == null) {
        developer.log(
          'Perfil do motorista $driverId indisponível para a viagem $tripId.',
          name: 'GetTripDriverContact',
        );
        return null;
      }

      return TripDriverContact(
        driverId: profile.uid,
        name: profile.name,
        phone: profile.phone,
        photoUrl: profile.photoUrl,
      );
    } catch (error) {
      developer.log(
        'Erro ao obter perfil do motorista $driverId para a viagem $tripId: '
        '$error',
        name: 'GetTripDriverContact',
      );
      return null;
    }
  }
}
