import '../../domain/entities/driver.dart';
import '../../domain/entities/driver_live_location.dart';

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
    this.errorMessage,
  });

  final DriversStatus status;
  final List<Driver> drivers;
  final Map<String, DriverLiveLocation> liveLocations;
  final String? selectedDriverId;
  final String? errorMessage;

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
    String? errorMessage,
  }) {
    return DriversState(
      status: status ?? this.status,
      drivers: drivers ?? this.drivers,
      liveLocations: liveLocations ?? this.liveLocations,
      selectedDriverId: selectedDriverId == _unset
          ? this.selectedDriverId
          : selectedDriverId as String?,
      errorMessage: errorMessage,
    );
  }
}
