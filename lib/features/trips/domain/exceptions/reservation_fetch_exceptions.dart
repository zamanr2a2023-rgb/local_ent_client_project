class ReservationAccessDeniedException implements Exception {
  const ReservationAccessDeniedException();

  @override
  String toString() => 'ReservationAccessDeniedException()';
}

class ReservationFetchFailedException implements Exception {
  const ReservationFetchFailedException(this.message);

  final String message;

  @override
  String toString() => 'ReservationFetchFailedException(message: $message)';
}
