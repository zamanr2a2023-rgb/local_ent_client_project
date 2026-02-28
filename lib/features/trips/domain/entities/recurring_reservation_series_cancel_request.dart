class RecurringReservationSeriesCancelRequest {
  const RecurringReservationSeriesCancelRequest({
    required this.seriesId,
    required this.idempotencyKey,
  });

  final String seriesId;
  final String idempotencyKey;
}
