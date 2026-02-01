import '../entities/trips_status.dart';

abstract class TripsRepository {
  Future<TripsStatus> fetchStatus();
}
