import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class WatchDriverInboxUseCase {
  WatchDriverInboxUseCase(this._repository);

  final TripsRepository _repository;

  Stream<List<Trip>> execute(String driverId) {
    log(
      'Driver inbox watch started for driverId=$driverId.',
      name: 'WatchDriverInboxUseCase',
    );
    return _repository.watchDriverInbox(driverId: driverId);
  }
}
