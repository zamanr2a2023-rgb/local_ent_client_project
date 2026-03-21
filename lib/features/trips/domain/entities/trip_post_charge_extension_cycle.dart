import '../../../../core/domain/value_objects/money.dart';
import 'trip_post_charge_extension_cycle_charge_status.dart';

class TripPostChargeExtensionCycle {
  final int cycleIndex;
  final int requestedMinutes;
  final DateTime? requestedAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? endsAt;
  final DateTime? endedAt;
  final String? endedBy;
  final int? actualSeconds;
  final int? billedMinutes;
  final Money? waitRateApplied;
  final Money? chargedAmount;
  final TripPostChargeExtensionCycleChargeStatus chargeStatus;
  final String? chargeFailedReason;

  const TripPostChargeExtensionCycle({
    required this.cycleIndex,
    required this.requestedMinutes,
    this.requestedAt,
    this.acceptedAt,
    this.startedAt,
    this.endsAt,
    this.endedAt,
    this.endedBy,
    this.actualSeconds,
    this.billedMinutes,
    this.waitRateApplied,
    this.chargedAmount,
    this.chargeStatus = TripPostChargeExtensionCycleChargeStatus.pending,
    this.chargeFailedReason,
  });
}
