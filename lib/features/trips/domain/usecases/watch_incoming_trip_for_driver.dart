import '../../../../core/time/clock.dart';
import '../entities/trip.dart';
import '../repositories/trip_repository.dart';
import 'is_assignment_window_open.dart';

class WatchIncomingTripForDriver {
  const WatchIncomingTripForDriver(
    this._repository,
    this._isAssignmentWindowOpen,
    this._clock,
  );

  final TripRepository _repository;
  final IsAssignmentWindowOpen _isAssignmentWindowOpen;
  final Clock _clock;

  Stream<Trip?> call(String driverId) {
    return _repository.watchAssignedTripForDriver(driverId).map((trip) {
      if (trip == null) {
        return null;
      }
      final isOpen = _isAssignmentWindowOpen(
        trip: trip,
        now: _clock.now(),
      );
      return isOpen ? trip : null;
    });
  }
}
