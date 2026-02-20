import 'dart:developer' as developer;

import '../entities/recurring_reservation_series_cancel_request.dart';
import '../entities/recurring_reservation_series_result.dart';
import '../repositories/reservation_repository.dart';

class CancelRecurringReservationSeries {
  CancelRecurringReservationSeries(this._repository);

  final ReservationRepository _repository;

  Future<RecurringReservationSeriesResult> call({
    required String clientId,
    required String seriesId,
  }) {
    developer.log(
      'A cancelar série recorrente $seriesId para cliente $clientId.',
      name: 'CancelRecurringReservationSeries',
    );

    return _repository.cancelRecurringReservationSeries(
      request: RecurringReservationSeriesCancelRequest(
        seriesId: seriesId,
        idempotencyKey: 'cancel|$clientId|$seriesId',
      ),
    );
  }
}
