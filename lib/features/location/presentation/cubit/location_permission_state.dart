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
    this.message,
  });

  final LocationPermissionStatusType status;
  final String? message;

  const LocationPermissionState.initial()
      : status = LocationPermissionStatusType.initial,
        message = null;

  const LocationPermissionState.requesting()
      : status = LocationPermissionStatusType.requesting,
        message = null;

  const LocationPermissionState.granted()
      : status = LocationPermissionStatusType.granted,
        message = null;

  const LocationPermissionState.denied({this.message})
      : status = LocationPermissionStatusType.denied;

  const LocationPermissionState.permanentlyDenied({this.message})
      : status = LocationPermissionStatusType.permanentlyDenied;

  const LocationPermissionState.failure({this.message})
      : status = LocationPermissionStatusType.failure;
}
