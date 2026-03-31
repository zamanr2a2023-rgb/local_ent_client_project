class TripPackageBookingLateAvailabilityException implements Exception {
  const TripPackageBookingLateAvailabilityException({required this.message});

  final String message;

  @override
  String toString() {
    return 'TripPackageBookingLateAvailabilityException(message: $message)';
  }
}

class TripPackageBookingSubmissionException implements Exception {
  const TripPackageBookingSubmissionException({
    required this.message,
    this.code,
  });

  final String message;
  final String? code;

  @override
  String toString() {
    return 'TripPackageBookingSubmissionException(code: $code, message: $message)';
  }
}
