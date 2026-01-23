import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/vehicle.dart';

class VehicleFirestoreMapper {
  const VehicleFirestoreMapper();

  Vehicle fromJson(Map<String, dynamic> json, {required String id}) {
    return Vehicle(
      id: id,
      driverId: json['driverId'] as String? ?? '',
      plate: json['plate'] as String? ?? '',
      make: json['make'] as String? ?? '',
      model: json['model'] as String? ?? '',
      color: json['color'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(Vehicle vehicle) {
    return {
      'driverId': vehicle.driverId,
      'plate': vehicle.plate,
      'make': vehicle.make,
      'model': vehicle.model,
      'color': vehicle.color,
      'isActive': vehicle.isActive,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  DateTime? _mapDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
