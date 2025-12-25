import '../../domain/entities/ride_option.dart';
import 'ride_options_failure_reason.dart';

enum RideOptionsStatus {
  initial,
  loading,
  success,
  failure,
}

class RideOptionsState {
  const RideOptionsState({
    required this.status,
    required this.options,
    this.failureReason,
  });

  final RideOptionsStatus status;
  final List<RideOption> options;
  final RideOptionsFailureReason? failureReason;

  factory RideOptionsState.initial() {
    return const RideOptionsState(
      status: RideOptionsStatus.initial,
      options: [],
    );
  }

  RideOptionsState copyWith({
    RideOptionsStatus? status,
    List<RideOption>? options,
    RideOptionsFailureReason? failureReason,
  }) {
    return RideOptionsState(
      status: status ?? this.status,
      options: options ?? this.options,
      failureReason: failureReason,
    );
  }
}
