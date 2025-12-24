import '../../domain/entities/driver.dart';
import '../../domain/entities/driver_live_location.dart';
import 'drivers_failure_reason.dart';

enum DriversStatus {
  initial,
  loading,
  success,
  failure,
}

class DriversState {
  static const Object _unset = Object();

  const DriversState({
    required this.status,
    required this.drivers,
    required this.liveLocations,
    this.selectedDriverId,
    this.failureReason,
  });

  final DriversStatus status;
  final List<Driver> drivers;
  final Map<String, DriverLiveLocation> liveLocations;
  final String? selectedDriverId;
  final DriversFailureReason? failureReason;

  factory DriversState.initial() {
    return const DriversState(
      status: DriversStatus.initial,
      drivers: [],
      liveLocations: {},
    );
  }

  DriversState copyWith({
    DriversStatus? status,
    List<Driver>? drivers,
    Map<String, DriverLiveLocation>? liveLocations,
    Object? selectedDriverId = _unset,
    DriversFailureReason? failureReason,
  }) {
    return DriversState(
      status: status ?? this.status,
      drivers: drivers ?? this.drivers,
      liveLocations: liveLocations ?? this.liveLocations,
      selectedDriverId: selectedDriverId == _unset
          ? this.selectedDriverId
          : selectedDriverId as String?,
      failureReason: failureReason,
    );
  }
}
