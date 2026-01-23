import '../entities/trip.dart';

abstract class TripRepository {
  Future<Trip?> fetchTrip(String tripId);

  Future<void> createTrip(Trip trip);
}
