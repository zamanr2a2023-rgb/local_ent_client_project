import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';

class TripPackage {
  const TripPackage({
    required this.id,
    required this.name,
    required this.description,
    required this.photoUrl,
    required this.destination,
    required this.transportType,
    required this.oneWayPrice,
    required this.roundTripPrice,
    required this.isActive,
    required this.minimumLeadTimeMinutes,
    required this.minimumReturnGapMinutes,
    required this.activationLeadTimeMinutes,
    required this.snapshotVersion,
    required this.checkoutCopy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String photoUrl;
  final TripLocation destination;
  final TripTransportType transportType;
  final Money oneWayPrice;
  final Money roundTripPrice;
  final bool isActive;
  final int minimumLeadTimeMinutes;
  final int minimumReturnGapMinutes;
  final int activationLeadTimeMinutes;
  final int snapshotVersion;
  final String checkoutCopy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
