import 'geo_point.dart';
import 'extension_request_status.dart';
import 'trip_status.dart';

class Trip {
  const Trip({
    required this.id,
    required this.riderId,
    required this.status,
    required this.requestedAt,
    required this.updatedAt,
    required this.pickup,
    required this.dropoff,
    this.driverId,
    this.vehicleId,
    this.estimatedFareCents,
    this.actualFareCents,
    this.waitingMinutes = 0,
    this.tripDurationSeconds = 0,
    this.tripDistanceMeters = 0,
    this.routePoints = const [],
    this.fareMultiplier,
    this.extensionStatus = ExtensionRequestStatus.none,
    this.extensionWindowEndsAt,
    this.extensionRequestedAt,
    this.extensionAcceptedAt,
    this.extensionWaitingMinutes = 0,
    this.extensionUsed = false,
    this.cancellationReason,
    this.cancellationNote,
  });

  final String id;
  final String riderId;
  final String? driverId;
  final String? vehicleId;
  final TripStatus status;
  final DateTime requestedAt;
  final DateTime updatedAt;
  final GeoPoint pickup;
  final GeoPoint dropoff;
  final int? estimatedFareCents;
  final int? actualFareCents;
  final int waitingMinutes;
  final int tripDurationSeconds;
  final int tripDistanceMeters;
  final List<GeoPoint> routePoints;
  final double? fareMultiplier;
  final ExtensionRequestStatus extensionStatus;
  final DateTime? extensionWindowEndsAt;
  final DateTime? extensionRequestedAt;
  final DateTime? extensionAcceptedAt;
  final int extensionWaitingMinutes;
  final bool extensionUsed;
  final String? cancellationReason;
  final String? cancellationNote;

  Trip copyWith({
    String? driverId,
    String? vehicleId,
    TripStatus? status,
    DateTime? updatedAt,
    GeoPoint? pickup,
    GeoPoint? dropoff,
    int? estimatedFareCents,
    int? actualFareCents,
    int? waitingMinutes,
    int? tripDurationSeconds,
    int? tripDistanceMeters,
    List<GeoPoint>? routePoints,
    double? fareMultiplier,
    ExtensionRequestStatus? extensionStatus,
    DateTime? extensionWindowEndsAt,
    DateTime? extensionRequestedAt,
    DateTime? extensionAcceptedAt,
    int? extensionWaitingMinutes,
    bool? extensionUsed,
    String? cancellationReason,
    String? cancellationNote,
  }) {
    return Trip(
      id: id,
      riderId: riderId,
      driverId: driverId ?? this.driverId,
      vehicleId: vehicleId ?? this.vehicleId,
      status: status ?? this.status,
      requestedAt: requestedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      estimatedFareCents: estimatedFareCents ?? this.estimatedFareCents,
      actualFareCents: actualFareCents ?? this.actualFareCents,
      waitingMinutes: waitingMinutes ?? this.waitingMinutes,
      tripDurationSeconds: tripDurationSeconds ?? this.tripDurationSeconds,
      tripDistanceMeters: tripDistanceMeters ?? this.tripDistanceMeters,
      routePoints: routePoints ?? this.routePoints,
      fareMultiplier: fareMultiplier ?? this.fareMultiplier,
      extensionStatus: extensionStatus ?? this.extensionStatus,
      extensionWindowEndsAt: extensionWindowEndsAt ?? this.extensionWindowEndsAt,
      extensionRequestedAt: extensionRequestedAt ?? this.extensionRequestedAt,
      extensionAcceptedAt: extensionAcceptedAt ?? this.extensionAcceptedAt,
      extensionWaitingMinutes:
          extensionWaitingMinutes ?? this.extensionWaitingMinutes,
      extensionUsed: extensionUsed ?? this.extensionUsed,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancellationNote: cancellationNote ?? this.cancellationNote,
    );
  }
}
