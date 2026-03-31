import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import 'trip_package_transport_snapshot.dart';

class TripPackageSnapshot {
  const TripPackageSnapshot({
    required this.packageId,
    required this.snapshotVersion,
    required this.name,
    required this.photoUrl,
    required this.description,
    required this.destination,
    required this.price,
    required this.allowedTransportTypes,
  });

  final String packageId;
  final int snapshotVersion;
  final String name;
  final String photoUrl;
  final String description;
  final TripLocation destination;
  final Money price;
  final List<TripPackageTransportSnapshot> allowedTransportTypes;
}
