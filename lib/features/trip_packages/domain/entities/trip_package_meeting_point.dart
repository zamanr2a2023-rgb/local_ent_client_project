import '../../../trips/domain/entities/trip_location.dart';

class TripPackageMeetingPoint {
  const TripPackageMeetingPoint({
    required this.label,
    this.location,
  });

  final String label;
  final TripLocation? location;
}
