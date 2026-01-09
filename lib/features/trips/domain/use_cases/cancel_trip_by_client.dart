import 'dart:developer';

import '../../../billing/domain/use_cases/apply_charge.dart';
import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../tariffs/domain/repositories/tariff_repository.dart';
import '../../../audit/domain/entities/audit_log_entry.dart';
import '../../../audit/domain/repositories/audit_repository.dart';
import '../../../billing/domain/repositories/balance_repository.dart';
import '../entities/trip.dart';
import '../entities/trip_status.dart';
import '../repositories/trips_repository.dart';
import '../../../../core/time/clock.dart';
import 'trip_cancellation_exceptions.dart';

class CancelTripByClientUseCase {
  CancelTripByClientUseCase(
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

  Future<Trip> execute(String tripId) async {
    log(
      'Client cancellation requested for tripId=$tripId.',
      name: 'CancelTripByClientUseCase',
    );
    final trip = await _tripsRepository.fetchTrip(tripId: tripId);
    if (!_canCancel(trip.status)) {
      throw const TripCancellationNotAllowedException();
    }
    final tariffConfig = await _tariffRepository.fetchTariffConfig();
    final feeCents = _cancellationFeeForStatus(trip.status, tariffConfig);
    final cancelled = await _tripsRepository.cancelTrip(
      tripId: tripId,
      status: TripStatus.cancelledByClient,
      cancellationFeeCents: feeCents,
    );
    if (feeCents > 0) {
      await ApplyChargeUseCase(_balanceRepository).execute(
        ApplyChargeRequest(tripId: tripId, amountCents: feeCents),
      );
    }
    await _auditRepository.appendEntry(
      AuditLogEntry(
        id: 'audit-${_clock.now().microsecondsSinceEpoch}',
        actorId: trip.riderId,
        action: 'trip_cancelled_client',
        targetId: tripId,
        timestamp: _clock.now(),
        metadata: {
          'status': trip.status.name,
          'feeCents': feeCents.toString(),
        },
      ),
    );
    return cancelled;
  }

  bool _canCancel(TripStatus status) {
    return status == TripStatus.requested ||
        status == TripStatus.assigned ||
        status == TripStatus.accepted ||
        status == TripStatus.enRoute ||
        status == TripStatus.arrived;
  }

  int _cancellationFeeForStatus(
    TripStatus status,
    TariffConfig tariffConfig,
  ) {
    if (status == TripStatus.arrived) {
      return tariffConfig.cancellationFeeAfterArrivalCents;
    }
    return tariffConfig.cancellationFeeBeforeArrivalCents;
  }
}
