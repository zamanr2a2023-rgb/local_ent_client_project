import 'dart:developer' as developer;
import 'dart:math' as math;

import '../entities/trip.dart';
import '../entities/trip_path_point.dart';
import '../entities/trip_state.dart';
import '../repositories/trip_path_repository.dart';

class TripPathRecorder {
  TripPathRecorder(this._repository);

  static const Duration _minInterval = Duration(seconds: 15);
  static const double _minDistanceKm = 0.05;

  final TripPathRepository _repository;

  Trip? _trip;
  TripPathPoint? _lastRecordedPoint;
  bool _isPersisting = false;

  void handleTripUpdate({required Trip? trip}) {
    final previousTripId = _trip?.id;
    _trip = trip;
    if (trip == null) {
      _reset();
      return;
    }
    if (previousTripId != trip.id) {
      _reset();
      developer.log(
        'A iniciar gravação do percurso para ${trip.id}.',
        name: 'TripPathRecorder',
      );
    }
    if (trip.state != TripState.inTrip) {
      _reset();
    }
  }

  void handleLocationUpdate(TripPathPoint point) {
    final trip = _trip;
    if (trip == null || trip.state != TripState.inTrip) {
      return;
    }
    final lastPoint = _lastRecordedPoint;
    if (lastPoint == null) {
      _appendPoint(trip.id, point);
      return;
    }
    final elapsed = point.timestamp.difference(lastPoint.timestamp);
    final distance = _haversineKm(lastPoint, point);
    if (elapsed < _minInterval && distance < _minDistanceKm) {
      return;
    }
    _appendPoint(trip.id, point);
  }

  void dispose() {
    _reset();
  }

  void _reset() {
    _lastRecordedPoint = null;
    _isPersisting = false;
  }

  Future<void> _appendPoint(String tripId, TripPathPoint point) async {
    if (_isPersisting) {
      return;
    }
    _isPersisting = true;
    try {
      await _repository.appendTripPathPoint(tripId: tripId, point: point);
      _lastRecordedPoint = point;
      developer.log(
        'Percurso atualizado para $tripId.',
        name: 'TripPathRecorder',
      );
    } catch (error) {
      developer.log(
        'Erro ao gravar percurso da viagem $tripId: $error',
        name: 'TripPathRecorder',
      );
    } finally {
      _isPersisting = false;
    }
  }

  double _haversineKm(TripPathPoint from, TripPathPoint to) {
    const radiusKm = 6371;
    final latDelta = _toRadians(to.latitude - from.latitude);
    final lngDelta = _toRadians(to.longitude - from.longitude);
    final lat1 = _toRadians(from.latitude);
    final lat2 = _toRadians(to.latitude);
    final a =
        math.pow(math.sin(latDelta / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(lngDelta / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return radiusKm * c;
  }

  double _toRadians(double value) => value * (math.pi / 180);
}
