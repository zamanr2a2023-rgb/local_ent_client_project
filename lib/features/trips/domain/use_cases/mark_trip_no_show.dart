import 'dart:developer';

import '../../../../core/time/clock.dart';
import '../../../audit/domain/entities/audit_log_entry.dart';
import '../../../audit/domain/repositories/audit_repository.dart';
import '../../../billing/domain/repositories/balance_repository.dart';
import '../../../billing/domain/use_cases/apply_charge.dart';
import '../../../tariffs/domain/repositories/tariff_repository.dart';
import '../entities/trip.dart';
import '../entities/trip_status.dart';
import '../repositories/trips_repository.dart';
import 'trip_no_show_exceptions.dart';

class MarkTripNoShowUseCase {
  MarkTripNoShowUseCase(
    this._tripsRepository,
    this._tariffRepository,
    this._balanceRepository,
    this._auditRepository,
    this._clock,
  );

  final TripsRepository _tripsRepository;
  final TariffRepository _tariffRepository;
  final BalanceRepository _balanceRepository;
  final AuditRepository _auditRepository;
  final Clock _clock;

  Future<Trip> execute(MarkTripNoShowRequest request) async {
    log(
      'No-show requested for tripId=${request.tripId}.',
      name: 'MarkTripNoShowUseCase',
    );
    final trip = await _tripsRepository.fetchTrip(tripId: request.tripId);
    if (trip.status != TripStatus.arrived) {
      throw const TripNoShowNotAllowedException();
    }
    final config = await _tariffRepository.fetchTariffConfig();
    final threshold = Duration(minutes: config.noShowWaitingThresholdMinutes);
    final elapsed = _clock.now().difference(trip.updatedAt);
    if (elapsed.isNegative || elapsed < threshold) {
      throw const TripNoShowNotAllowedException();
    }
    final updatedTrip = await _tripsRepository.markNoShow(
      tripId: request.tripId,
      feeCents: config.noShowFeeCents,
    );
    if (config.noShowFeeCents > 0) {
      await ApplyChargeUseCase(_balanceRepository).execute(
        ApplyChargeRequest(
          tripId: request.tripId,
          amountCents: config.noShowFeeCents,
        ),
      );
    }
    await _auditRepository.appendEntry(
      AuditLogEntry(
        id: 'audit-${_clock.now().microsecondsSinceEpoch}',
        actorId: request.driverId,
        action: 'trip_no_show',
        targetId: request.tripId,
        timestamp: _clock.now(),
        metadata: {
          'feeCents': config.noShowFeeCents.toString(),
          'thresholdMinutes': config.noShowWaitingThresholdMinutes.toString(),
          'elapsedMinutes': elapsed.inMinutes.toString(),
        },
      ),
    );
    return updatedTrip;
  }
}

class MarkTripNoShowRequest {
  const MarkTripNoShowRequest({
    required this.tripId,
    required this.driverId,
  });

  final String tripId;
  final String driverId;
}
