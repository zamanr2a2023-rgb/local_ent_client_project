import '../../domain/entities/driver_status.dart';

class DriverStatusFirestoreMapper {
  const DriverStatusFirestoreMapper();

  DriverStatus fromJson(Map<String, dynamic> json) {
    return DriverStatus(
      isAvailable: json['isAvailable'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson(DriverStatus status) {
    return {
      'isAvailable': status.isAvailable,
    };
  }
}
