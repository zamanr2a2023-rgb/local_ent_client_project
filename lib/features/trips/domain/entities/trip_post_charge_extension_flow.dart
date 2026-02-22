import 'trip_post_charge_extension_closed_reason.dart';
import 'trip_post_charge_extension_cycle.dart';
import 'trip_post_charge_extension_error_code.dart';
import 'trip_post_charge_extension_status.dart';

class TripPostChargeExtensionFlow {
  final int? schemaVersion;
  final bool isActive;
  final TripPostChargeExtensionStatus status;
  final int maxCycles;
  final int completedCyclesCount;
  final DateTime? nextActionAt;
  final TripPostChargeExtensionCycle? currentCycle;
  final List<TripPostChargeExtensionCycle> history;
  final TripPostChargeExtensionClosedReason? closedReason;
  final TripPostChargeExtensionErrorCode? lastErrorCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TripPostChargeExtensionFlow({
    this.schemaVersion,
    required this.isActive,
    required this.status,
    this.maxCycles = 6,
    this.completedCyclesCount = 0,
    this.nextActionAt,
    this.currentCycle,
    this.history = const [],
    this.closedReason,
    this.lastErrorCode,
    this.createdAt,
    this.updatedAt,
  });

  const TripPostChargeExtensionFlow.none()
    : schemaVersion = null,
      isActive = false,
      status = TripPostChargeExtensionStatus.closed,
      maxCycles = 6,
      completedCyclesCount = 0,
      nextActionAt = null,
      currentCycle = null,
      history = const [],
      closedReason = null,
      lastErrorCode = null,
      createdAt = null,
      updatedAt = null;

  bool get exists => schemaVersion != null;
}
