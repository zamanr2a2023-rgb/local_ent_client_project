import 'dart:typed_data';

import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import 'trip_package_transport_snapshot.dart';

class TripPackageDraft {
  const TripPackageDraft({
    required this.actorId,
    required this.name,
    required this.photoUrl,
    required this.description,
    required this.destination,
    required this.price,
    required this.allowedTransportTypes,
    required this.isActive,
    this.id,
    this.photoBytes,
    this.photoContentType,
    this.snapshotVersion,
    this.archivedAt,
  });

  final String? id;
  final String actorId;
  final String name;
  final String photoUrl;
  final String description;
  final TripLocation destination;
  final Money price;
  final List<TripPackageTransportSnapshot> allowedTransportTypes;
  final bool isActive;
  final Uint8List? photoBytes;
  final String? photoContentType;
  final int? snapshotVersion;
  final DateTime? archivedAt;
}
