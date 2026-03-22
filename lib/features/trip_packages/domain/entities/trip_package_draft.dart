import 'dart:typed_data';

import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';

class TripPackageDraft {
  const TripPackageDraft({
    required this.actorId,
    required this.name,
    required this.description,
    required this.destination,
    required this.transportType,
    required this.oneWayPrice,
    required this.roundTripPrice,
    required this.isActive,
    required this.minimumLeadTimeMinutes,
    required this.minimumReturnGapMinutes,
    required this.activationLeadTimeMinutes,
    required this.checkoutCopy,
    this.id,
    this.photoUrl,
    this.photoBytes,
    this.photoContentType,
    this.snapshotVersion,
  });

  final String? id;
  final String actorId;
  final String name;
  final String description;
  final TripLocation destination;
  final TripTransportType transportType;
  final Money oneWayPrice;
  final Money roundTripPrice;
  final bool isActive;
  final int minimumLeadTimeMinutes;
  final int minimumReturnGapMinutes;
  final int activationLeadTimeMinutes;
  final String checkoutCopy;
  final String? photoUrl;
  final Uint8List? photoBytes;
  final String? photoContentType;
  final int? snapshotVersion;
}
