import '../../domain/entities/driver.dart';

enum DriversStatus {
  initial,
  loading,
  success,
  failure,
}

class DriversState {
  const DriversState({
    required this.status,
    required this.drivers,
    this.selectedDriverId,
    this.errorMessage,
  });

  final DriversStatus status;
  final List<Driver> drivers;
  final String? selectedDriverId;
  final String? errorMessage;

  factory DriversState.initial() {
    return const DriversState(
      status: DriversStatus.initial,
      drivers: [],
    );
  }

  DriversState copyWith({
    DriversStatus? status,
    List<Driver>? drivers,
    String? selectedDriverId,
    String? errorMessage,
  }) {
    return DriversState(
      status: status ?? this.status,
      drivers: drivers ?? this.drivers,
      selectedDriverId: selectedDriverId ?? this.selectedDriverId,
      errorMessage: errorMessage,
    );
  }
}
