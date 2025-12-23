import '../../domain/entities/device_location.dart';

enum DeviceLocationStatus { initial, loading, active, failure }

class DeviceLocationState {
  const DeviceLocationState({
    required this.status,
    this.location,
    this.message,
  });

  const DeviceLocationState.initial()
    : status = DeviceLocationStatus.initial,
      location = null,
      message = null;

  final DeviceLocationStatus status;
  final DeviceLocation? location;
  final String? message;

  DeviceLocationState copyWith({
    DeviceLocationStatus? status,
    DeviceLocation? location,
    String? message,
  }) {
    return DeviceLocationState(
      status: status ?? this.status,
      location: location ?? this.location,
      message: message,
    );
  }
}
