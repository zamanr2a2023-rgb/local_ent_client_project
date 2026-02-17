import '../entities/trip_state.dart';
import '../entities/trip_payment_status.dart';
import '../entities/trip_phase.dart';
import 'derive_trip_phase.dart';

class IsActiveTripState {
  const IsActiveTripState(this._deriveTripPhase);

  final DeriveTripPhase _deriveTripPhase;

  bool call(TripState state, {TripPaymentStatus? paymentStatus}) {
    final phase = _deriveTripPhase.fromState(
      state,
      paymentStatus: paymentStatus ?? TripPaymentStatus.none,
    );
    return phase != TripPhase.finalized;
  }
}
