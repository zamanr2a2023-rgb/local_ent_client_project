import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';
import '../../domain/entities/trip_package.dart';

class TripPackageFirestoreMapper {
  const TripPackageFirestoreMapper();

  TripPackage fromJson(Map<String, dynamic> json, {required String id}) {
    return TripPackage(
      id: id,
      name: (json['name'] as String? ?? '').trim(),
      description: (json['description'] as String? ?? '').trim(),
      photoUrl: (json['photoUrl'] as String? ?? '').trim(),
      destination: _mapLocation(json['destination']),
      transportType: _mapTransportType(json['transportType']),
      oneWayPrice: Money.fromJson(
        json['oneWayPrice'],
        fieldName: 'tripPackages.oneWayPrice',
      ),
      roundTripPrice: Money.fromJson(
        json['roundTripPrice'],
        fieldName: 'tripPackages.roundTripPrice',
      ),
      isActive: json['isActive'] == true,
      minimumLeadTimeMinutes:
          (json['minimumLeadTimeMinutes'] as num?)?.toInt() ?? 15,
      minimumReturnGapMinutes:
          (json['minimumReturnGapMinutes'] as num?)?.toInt() ?? 30,
      activationLeadTimeMinutes:
          (json['activationLeadTimeMinutes'] as num?)?.toInt() ?? 15,
      snapshotVersion: (json['snapshotVersion'] as num?)?.toInt() ?? 1,
      checkoutCopy: (json['checkoutCopy'] as String? ?? '').trim(),
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson(TripPackage value, {required String actorId}) {
    return <String, dynamic>{
      'name': value.name.trim(),
      'description': value.description.trim(),
      'photoUrl': value.photoUrl.trim(),
      'destination': _locationToJson(value.destination),
      'transportType': _transportTypeToJson(value.transportType),
      'oneWayPrice': value.oneWayPrice.toJson(),
      'roundTripPrice': value.roundTripPrice.toJson(),
      'isActive': value.isActive,
      'minimumLeadTimeMinutes': value.minimumLeadTimeMinutes,
      'minimumReturnGapMinutes': value.minimumReturnGapMinutes,
      'activationLeadTimeMinutes': value.activationLeadTimeMinutes,
      'snapshotVersion': value.snapshotVersion,
      'checkoutCopy': value.checkoutCopy.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': actorId,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': actorId,
    };
  }

  Map<String, dynamic> toUpdateJson(
    TripPackage value, {
    required String actorId,
  }) {
    return <String, dynamic>{
      'name': value.name.trim(),
      'description': value.description.trim(),
      'photoUrl': value.photoUrl.trim(),
      'destination': _locationToJson(value.destination),
      'transportType': _transportTypeToJson(value.transportType),
      'oneWayPrice': value.oneWayPrice.toJson(),
      'roundTripPrice': value.roundTripPrice.toJson(),
      'isActive': value.isActive,
      'minimumLeadTimeMinutes': value.minimumLeadTimeMinutes,
      'minimumReturnGapMinutes': value.minimumReturnGapMinutes,
      'activationLeadTimeMinutes': value.activationLeadTimeMinutes,
      'snapshotVersion': value.snapshotVersion,
      'checkoutCopy': value.checkoutCopy.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': actorId,
    };
  }

  TripLocation _mapLocation(Object? value) {
    final map = _asMap(value);
    return TripLocation(
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      address: (map['address'] as String? ?? '').trim(),
    );
  }

  TripTransportType _mapTransportType(Object? value) {
    final map = _asMap(value);
    return TripTransportType(
      id: (map['id'] as String? ?? '').trim(),
      name: (map['name'] as String? ?? '').trim(),
    );
  }

  Map<String, dynamic> _locationToJson(TripLocation value) {
    return <String, dynamic>{
      'latitude': value.latitude,
      'longitude': value.longitude,
      'address': value.address.trim(),
    };
  }

  Map<String, dynamic> _transportTypeToJson(TripTransportType value) {
    return <String, dynamic>{
      'id': value.id.trim(),
      'name': value.name.trim(),
    };
  }

  DateTime? _mapDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return null;
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return const <String, dynamic>{};
  }
}
