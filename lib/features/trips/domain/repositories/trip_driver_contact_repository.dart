import '../entities/trip_driver_contact.dart';

abstract class TripDriverContactRepository {
  Future<TripDriverContact?> fetchContactSnapshot(String tripId);
}
