class LocationPermissionStatus {
  const LocationPermissionStatus({
    required this.isGranted,
    required this.isPermanentlyDenied,
  });

  final bool isGranted;
  final bool isPermanentlyDenied;

  bool get isDenied => !isGranted && !isPermanentlyDenied;
}
