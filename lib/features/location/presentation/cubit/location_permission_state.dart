import 'location_permission_failure_reason.dart';

enum LocationPermissionStatusType {
  initial,
  requesting,
  granted,
  denied,
  permanentlyDenied,
  failure,
}

class LocationPermissionState {
  const LocationPermissionState({
    required this.status,
    this.failureReason,
  });

  final LocationPermissionStatusType status;
  final LocationPermissionFailureReason? failureReason;

  const LocationPermissionState.initial()
      : status = LocationPermissionStatusType.initial,
        failureReason = null;

  const LocationPermissionState.requesting()
      : status = LocationPermissionStatusType.requesting,
        failureReason = null;

  const LocationPermissionState.granted()
      : status = LocationPermissionStatusType.granted,
        failureReason = null;

  const LocationPermissionState.denied()
      : status = LocationPermissionStatusType.denied,
        failureReason = null;

  const LocationPermissionState.permanentlyDenied()
      : status = LocationPermissionStatusType.permanentlyDenied,
        failureReason = null;

  const LocationPermissionState.failure({required this.failureReason})
      : status = LocationPermissionStatusType.failure;
}
