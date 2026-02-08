import '../../domain/entities/trip_driver_contact.dart';

class TripDriverContactSnapshotFirestoreMapper {
  const TripDriverContactSnapshotFirestoreMapper();

  TripDriverContact fromJson(Map<String, dynamic> json) {
    return TripDriverContact(
      driverId: json['driverId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
    );
  }
}
