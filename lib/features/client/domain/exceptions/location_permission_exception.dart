class LocationPermissionDeniedException implements Exception {
  const LocationPermissionDeniedException(this.message);

  final String message;

  @override
  String toString() => 'LocationPermissionDeniedException: $message';
}
