import '../../../../core/domain/value_objects/money.dart';
import 'trip_cancellation_actor.dart';
import 'trip_cancellation_type.dart';

class TripCancellationInfo {
  final TripCancellationActor actor;
  final TripCancellationType type;
  final String? reason;
  final Money fee;

  const TripCancellationInfo({
    required this.actor,
    required this.type,
    required this.fee,
    this.reason,
  });

  int get feeMinor => fee.amountMinor;
}
