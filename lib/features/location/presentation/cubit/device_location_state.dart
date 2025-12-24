import '../../domain/entities/device_location.dart';
import 'device_location_failure_reason.dart';

enum DeviceLocationStatus { initial, loading, active, failure }

class DeviceLocationState {
  const DeviceLocationState({
    required this.status,
    this.location,
    this.failureReason,
  });

  const DeviceLocationState.initial()
    : status = DeviceLocationStatus.initial,
      location = null,
      failureReason = null;

  final DeviceLocationStatus status;
  final DeviceLocation? location;
  final DeviceLocationFailureReason? failureReason;

  DeviceLocationState copyWith({
    DeviceLocationStatus? status,
    DeviceLocation? location,
    DeviceLocationFailureReason? failureReason,
  }) {
    return DeviceLocationState(
      status: status ?? this.status,
      location: location ?? this.location,
      failureReason: failureReason,
    );
  }
}
