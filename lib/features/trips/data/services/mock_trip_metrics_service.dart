import '../../../../core/time/clock.dart';
import '../../domain/entities/extension_request_status.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_status.dart';

class MockTripMetricsService {
  MockTripMetricsService(this._clock);

  final Clock _clock;

  Trip applyMetrics({required Trip trip, required TripStatus nextStatus}) {
    final now = _clock.now();
    if (trip.status == TripStatus.arrived && nextStatus == TripStatus.inTrip) {
      final waitingMinutes = _wholeMinutes(trip.updatedAt, now);
      return trip.copyWith(
        waitingMinutes: waitingMinutes,
        tripDurationSeconds: 0,
        tripDistanceMeters: 0,
        routePoints: _buildRoutePoints(trip.pickup, trip.dropoff),
      );
    }

    if (nextStatus == TripStatus.extensionWindow) {
      return trip.copyWith(
        extensionWindowEndsAt: now.add(const Duration(minutes: 1)),
      );
    }

    if (trip.status == TripStatus.inTrip &&
        nextStatus == TripStatus.atDestination) {
      final durationSeconds = now.difference(trip.updatedAt).inSeconds;
      return trip.copyWith(
        tripDurationSeconds: durationSeconds,
        tripDistanceMeters: _simulateDistanceMeters(durationSeconds),
        routePoints: trip.routePoints.isEmpty
            ? _buildRoutePoints(trip.pickup, trip.dropoff)
            : trip.routePoints,
      );
    }

    if (nextStatus == TripStatus.arrived) {
      return trip.copyWith(
        waitingMinutes: 0,
        extensionWindowEndsAt: null,
        extensionRequestedAt: null,
        extensionAcceptedAt: null,
        extensionWaitingMinutes: 0,
        extensionStatus: ExtensionRequestStatus.none,
        extensionUsed: false,
      );
    }

    return trip;
  }

  int _wholeMinutes(DateTime start, DateTime end) {
    final elapsed = end.difference(start);
    if (elapsed.isNegative) {
      return 0;
    }
    return elapsed.inMinutes;
  }

  int _simulateDistanceMeters(int durationSeconds) {
    if (durationSeconds <= 0) {
      return 0;
    }
    const metersPerSecond = 12.5;
    return (durationSeconds * metersPerSecond).round();
  }

  List<GeoPoint> _buildRoutePoints(GeoPoint start, GeoPoint end) {
    const segments = 8;
    return List<GeoPoint>.generate(
      segments,
      (index) {
        final factor = index / (segments - 1);
        final latitude = start.latitude + (end.latitude - start.latitude) * factor;
        final longitude =
            start.longitude + (end.longitude - start.longitude) * factor;
        return GeoPoint(latitude: latitude, longitude: longitude);
      },
      growable: false,
    );
  }
}
