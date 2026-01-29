import '../../domain/entities/driver_status.dart';

class DriverStatusFirestoreMapper {
  const DriverStatusFirestoreMapper();

  DriverStatus fromJson(Map<String, dynamic> json) {
    final availabilityValue = json['availability'];
    final isAvailableValue = json['isAvailable'];
    return DriverStatus(
      isAvailable: (availabilityValue as bool?) ??
          (isAvailableValue as bool?) ??
          false,
    );
  }

  Map<String, dynamic> toJson(DriverStatus status) {
    return {
      'availability': status.isAvailable,
    };
  }
}
