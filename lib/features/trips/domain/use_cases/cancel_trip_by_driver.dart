import 'dart:developer';

import '../../../audit/domain/entities/audit_log_entry.dart';
import '../../../audit/domain/repositories/audit_repository.dart';
import '../entities/driver_cancellation_reason.dart';
import '../entities/trip.dart';
import '../entities/trip_status.dart';
import '../repositories/trips_repository.dart';
import '../../../../core/time/clock.dart';
import 'trip_cancellation_exceptions.dart';

class CancelTripByDriverUseCase {
  CancelTripByDriverUseCase(
    this._tripsRepository,
    this._auditRepository,
    this._clock,
  );

  final TripsRepository _tripsRepository;
  final AuditRepository _auditRepository;
  final Clock _clock;

  Future<Trip> execute(CancelTripByDriverRequest request) async {
    log(
      'Driver cancellation requested for tripId=${request.tripId}.',
      name: 'CancelTripByDriverUseCase',
    );
    final trip = await _tripsRepository.fetchTrip(tripId: request.tripId);
    if (!_canCancel(trip.status)) {
      throw const TripCancellationNotAllowedException();
    }
    final cancelled = await _tripsRepository.cancelTrip(
      tripId: request.tripId,
      status: TripStatus.cancelledByDriver,
      cancellationReason: request.reason.name,
      cancellationNote: request.note,
    );
    await _auditRepository.appendEntry(
      AuditLogEntry(
        id: 'audit-${_clock.now().microsecondsSinceEpoch}',
        actorId: request.driverId,
        action: 'trip_cancelled_driver',
        targetId: request.tripId,
        timestamp: _clock.now(),
        metadata: {
          'reason': request.reason.name,
          if (request.note != null && request.note!.trim().isNotEmpty)
            'note': request.note!.trim(),
        },
      ),
    );
    return cancelled;
  }

  bool _canCancel(TripStatus status) {
    return status == TripStatus.accepted ||
        status == TripStatus.enRoute ||
        status == TripStatus.arrived ||
        status == TripStatus.assigned;
  }
}

class CancelTripByDriverRequest {
  const CancelTripByDriverRequest({
    required this.tripId,
    required this.driverId,
    required this.reason,
    this.note,
  });

  final String tripId;
  final String driverId;
  final DriverCancellationReason reason;
  final String? note;
}
