import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/driver_status.dart';

class DriverStatusFirestoreMapper {
  const DriverStatusFirestoreMapper();

  DriverStatus fromJson(Map<String, dynamic> json) {
    return DriverStatus(
      isAvailable: json['isAvailable'] as bool? ?? false,
      isActive: json['isActive'] as bool?,
      availabilityEnabled: json['availabilityEnabled'] as bool?,
      vehicleId: json['vehicleId'] as String?,
      lastSeenAt: _asDateTime(json['lastSeenAt']),
      currentTripId: json['currentTripId'] as String?,
      isBusy: json['isBusy'] as bool?,
    );
  }

  Map<String, dynamic> toJson(DriverStatus status) {
    final data = <String, dynamic>{
      'isAvailable': status.isAvailable,
    };
    if (status.isActive != null) {
      data['isActive'] = status.isActive;
    }
    if (status.availabilityEnabled != null) {
      data['availabilityEnabled'] = status.availabilityEnabled;
    }
    if (status.vehicleId != null) {
      data['vehicleId'] = status.vehicleId;
    }
    if (status.lastSeenAt != null) {
      data['lastSeenAt'] = Timestamp.fromDate(status.lastSeenAt!);
    }
    if (status.currentTripId != null) {
      data['currentTripId'] = status.currentTripId;
    }
    if (status.isBusy != null) {
      data['isBusy'] = status.isBusy;
    }
    data['updatedAt'] = FieldValue.serverTimestamp();
    return data;
  }

  DateTime? _asDateTime(Object? value) {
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
