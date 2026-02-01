import '../../../../core/time/clock.dart';
import '../entities/trip.dart';
import '../entities/trip_cancellation_quote.dart';
import '../entities/trip_cancellation_settings.dart';
import '../entities/trip_cancellation_type.dart';
import '../entities/trip_state.dart';

class TripCancellationPolicy {
  TripCancellationPolicy(this._clock);

  final Clock _clock;

  TripCancellationQuote quoteForClient({
    required Trip trip,
    required TripCancellationSettings settings,
  }) {
    if (trip.state == TripState.driverArrived) {
      if (_isNoShow(trip, settings)) {
        return TripCancellationQuote(
          type: TripCancellationType.noShow,
          feeCents: settings.noShowFeeCents,
        );
      }
      return TripCancellationQuote(
        type: TripCancellationType.postArrival,
        feeCents: settings.postArrivalFeeCents,
      );
    }
    return TripCancellationQuote(
      type: TripCancellationType.preArrival,
      feeCents: settings.preArrivalFeeCents,
    );
  }

  bool _isNoShow(Trip trip, TripCancellationSettings settings) {
    final arrivedAt = trip.timestamps.arrivedAt;
    if (arrivedAt == null) {
      return false;
    }
    final now = _clock.now();
    return now.difference(arrivedAt) >= Duration(minutes: settings.noShowMinutes);
  }
}
