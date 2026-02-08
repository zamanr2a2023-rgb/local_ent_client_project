import '../entities/trip_state.dart';
import '../entities/trip_status_timer.dart';

class GetTripStatusTimer {
  const GetTripStatusTimer({
    this.extensionWindowDuration = const Duration(minutes: 1),
  });

  final Duration extensionWindowDuration;

  TripStatusTimer? call({
    required TripState state,
    required DateTime? statusEnteredAt,
    required DateTime now,
  }) {
    if (statusEnteredAt == null) {
      return null;
    }

    final elapsed = now.difference(statusEnteredAt);
    final safeElapsed = elapsed.isNegative ? Duration.zero : elapsed;

    if (state == TripState.extensionWindow) {
      final remaining = extensionWindowDuration - safeElapsed;
      return TripStatusTimer(
        mode: TripStatusTimerMode.countdown,
        value: remaining.isNegative ? Duration.zero : remaining,
      );
    }

    if (_supportsElapsedTimer(state)) {
      return TripStatusTimer(
        mode: TripStatusTimerMode.elapsed,
        value: safeElapsed,
      );
    }

    return null;
  }

  bool _supportsElapsedTimer(TripState state) {
    switch (state) {
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
        return true;
      case TripState.driverDeclined:
      case TripState.noDriversAvailable:
      case TripState.extensionWindow:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
      case TripState.completed:
      case TripState.chargeApplied:
        return false;
    }
  }
}
