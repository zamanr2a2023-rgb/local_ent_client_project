import 'trip_extension_status.dart';

class TripExtensionRequest {
  final TripExtensionStatus status;
  final DateTime? requestedAt;
  final DateTime? respondedAt;

  const TripExtensionRequest({
    required this.status,
    this.requestedAt,
    this.respondedAt,
  });

  bool get isPending => status == TripExtensionStatus.requested;

  bool get isResolved =>
      status == TripExtensionStatus.accepted ||
      status == TripExtensionStatus.declined;
}
