import '../../../trips/domain/entities/geo_point.dart';

class HomeTripRoute {
  const HomeTripRoute({
    required this.points,
    required this.distanceMeters,
    required this.duration,
  });

  final List<GeoPoint> points;
  final double distanceMeters;
  final Duration duration;
}

class HomeTripEstimate {
  const HomeTripEstimate({required this.totalPrice, required this.duration});

  final double totalPrice;
  final Duration duration;
}

class HomeTripCancellationPolicy {
  const HomeTripCancellationPolicy({required this.freeCancellationWindow});

  final Duration freeCancellationWindow;
}
