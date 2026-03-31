import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import 'trip_package_transport_snapshot.dart';

class TripPackage {
  const TripPackage({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.description,
    required this.destination,
    required this.price,
    required this.allowedTransportTypes,
    required this.isActive,
    required this.snapshotVersion,
    this.archivedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String photoUrl;
  final String description;
  final TripLocation destination;
  final Money price;
  final List<TripPackageTransportSnapshot> allowedTransportTypes;
  final bool isActive;
  final int snapshotVersion;
  final DateTime? archivedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isArchived => archivedAt != null;
}
