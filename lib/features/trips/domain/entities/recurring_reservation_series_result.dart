class RecurringReservationSeriesResult {
  const RecurringReservationSeriesResult({
    required this.seriesId,
    required this.occurrencesCreated,
    this.occurrencesUpdated = 0,
    this.occurrencesCancelled = 0,
  });

  final String seriesId;
  final int occurrencesCreated;
  final int occurrencesUpdated;
  final int occurrencesCancelled;
}
