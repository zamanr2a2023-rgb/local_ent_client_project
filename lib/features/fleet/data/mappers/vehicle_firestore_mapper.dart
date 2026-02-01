import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_transport_type.dart';

class VehicleFirestoreMapper {
  const VehicleFirestoreMapper();

  Vehicle fromJson(Map<String, dynamic> json, {required String id}) {
    final capacityValue = json['capacity'];
    final capacity = capacityValue is num ? capacityValue.toInt() : 0;
    return Vehicle(
      id: id,
      plate: json['plate'] as String? ?? '',
      model: json['model'] as String? ?? '',
      capacity: capacity,
      isActive: json['isActive'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
      defaultTransportType:
          _mapTransportType(json['defaultTransportType']),
      photoUrl: json['photoUrl'] as String?,
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(Vehicle vehicle) {
    return {
      'plate': vehicle.plate,
      'model': vehicle.model,
      'capacity': vehicle.capacity,
      'isActive': vehicle.isActive,
      'notes': vehicle.notes,
      'defaultTransportType':
          _transportTypeToJson(vehicle.defaultTransportType),
      'photoUrl': vehicle.photoUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateJson({
    required String plate,
    required String model,
    required int capacity,
    required bool isActive,
    required String notes,
    required VehicleTransportType? defaultTransportType,
    required String? photoUrl,
  }) {
    final data = <String, dynamic>{
      'plate': plate,
      'model': model,
      'capacity': capacity,
      'isActive': isActive,
      'notes': notes,
      'defaultTransportType': _transportTypeToJson(defaultTransportType),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (photoUrl != null) {
      data['photoUrl'] = photoUrl;
    }
    return data;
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

  VehicleTransportType? _mapTransportType(Object? value) {
    if (value is Map<String, dynamic>) {
      final id = value['id'] as String? ?? '';
      final name = value['name'] as String? ?? '';
      if (id.isEmpty && name.isEmpty) {
        return null;
      }
      return VehicleTransportType(id: id, name: name);
    }
    return null;
  }

  Map<String, dynamic>? _transportTypeToJson(
    VehicleTransportType? transportType,
  ) {
    if (transportType == null) {
      return null;
    }
    return {
      'id': transportType.id,
      'name': transportType.name,
    };
  }
}
