import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_cancellation.dart';
import '../../domain/entities/trip_package_snapshot.dart';
import '../../domain/entities/trip_package_transport_snapshot.dart';

class TripPackageFirestoreMapper {
  const TripPackageFirestoreMapper();

  TripPackage fromJson(Map<String, dynamic> json, {required String id}) {
    return TripPackage(
      id: id,
      name: _readString(json, 'name'),
      photoUrl: _readString(json, 'photoUrl'),
      description: _readString(json, 'description'),
      destination: _readLocation(json['destination'], fieldName: 'destination'),
      price: Money.fromJson(json['price'], fieldName: 'tripPackages.price'),
      allowedTransportTypes: _readTransportSnapshots(
        json['allowedTransportTypes'],
        fieldName: 'allowedTransportTypes',
      ),
      isActive: json['isActive'] == true,
      snapshotVersion: _readInt(json, 'snapshotVersion', fallback: 1),
      archivedAt: _readDate(json['archivedAt']),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }

  TripPackageSnapshot snapshotFromJson(Object? value) {
    final json = _asMap(value);
    return TripPackageSnapshot(
      packageId: _readString(json, 'packageId'),
      snapshotVersion: _readInt(json, 'snapshotVersion'),
      name: _readString(json, 'name'),
      photoUrl: _readString(json, 'photoUrl'),
      description: _readString(json, 'description'),
      destination: _readLocation(
        json['destination'],
        fieldName: 'packageSnapshot.destination',
      ),
      price: Money.fromJson(
        json['price'],
        fieldName: 'tripPackageSnapshot.price',
      ),
      allowedTransportTypes: _readTransportSnapshots(
        json['allowedTransportTypes'],
        fieldName: 'packageSnapshot.allowedTransportTypes',
      ),
    );
  }

  TripPackageSnapshot snapshotFromPackage(TripPackage value) {
    return TripPackageSnapshot(
      packageId: value.id,
      snapshotVersion: value.snapshotVersion,
      name: value.name,
      photoUrl: value.photoUrl,
      description: value.description,
      destination: value.destination,
      price: value.price,
      allowedTransportTypes: value.allowedTransportTypes,
    );
  }

  Map<String, dynamic> snapshotToJson(TripPackageSnapshot value) {
    return <String, dynamic>{
      'packageId': value.packageId,
      'snapshotVersion': value.snapshotVersion,
      'name': value.name.trim(),
      'photoUrl': value.photoUrl.trim(),
      'description': value.description.trim(),
      'destination': locationToJson(value.destination),
      'price': value.price.toJson(),
      'allowedTransportTypes': value.allowedTransportTypes
          .map(transportSnapshotToJson)
          .toList(growable: false),
    };
  }

  Map<String, dynamic> toCallablePayload({
    required TripPackage value,
  }) {
    return <String, dynamic>{
      'id': value.id,
      'name': value.name.trim(),
      'photoUrl': value.photoUrl.trim(),
      'description': value.description.trim(),
      'destination': locationToJson(value.destination),
      'price': value.price.toJson(),
      'allowedTransportTypes': value.allowedTransportTypes
          .map(transportSnapshotToJson)
          .toList(growable: false),
      'isActive': value.isActive,
      'snapshotVersion': value.snapshotVersion,
      if (value.archivedAt != null)
        'archivedAt': Timestamp.fromDate(value.archivedAt!),
    };
  }

  TripPackageTransportSnapshot transportSnapshotFromJson(
    Object? value, {
    String fieldName = 'transportType',
  }) {
    final json = _asMap(value);
    final id = _readString(json, 'id', fieldName: '$fieldName.id');
    final name = _readString(json, 'name', fieldName: '$fieldName.name');
    final packagePriceMultiplierBasisPoints = _readMultiplierBasisPoints(
      json,
      'packagePriceMultiplierBasisPoints',
      fieldName: '$fieldName.packagePriceMultiplierBasisPoints',
      fallback: 10000,
    );
    return TripPackageTransportSnapshot(
      id: id,
      name: name,
      packagePriceMultiplierBasisPoints: packagePriceMultiplierBasisPoints,
    );
  }

  Map<String, dynamic> transportSnapshotToJson(
    TripPackageTransportSnapshot value,
  ) {
    return <String, dynamic>{
      'id': value.id.trim(),
      'name': value.name.trim(),
      'packagePriceMultiplierBasisPoints':
          value.packagePriceMultiplierBasisPoints,
    };
  }

  List<TripPackageTransportSnapshot> _readTransportSnapshots(
    Object? rawValue, {
    required String fieldName,
  }) {
    if (rawValue is! List) {
      throw StateError('$fieldName inválido.');
    }
    final snapshots = rawValue
        .map(
          (value) => transportSnapshotFromJson(value, fieldName: fieldName),
        )
        .toList(growable: false);
    if (snapshots.isEmpty) {
      throw StateError('$fieldName não pode estar vazio.');
    }
    return snapshots;
  }

  TripPackageCancellation? readCancellation(Object? value) {
    if (value is! Map) {
      return null;
    }
    final json = Map<String, dynamic>.from(value);
    final rawReasonCode = _readNullableString(json, 'reasonCode');
    if (rawReasonCode == null) {
      return null;
    }
    return TripPackageCancellation(
      reasonCode: TripPackageCancellationReasonCode.fromCode(rawReasonCode),
      reasonLabel: _readNullableString(json, 'reasonLabel'),
      cancelledAt: _readDate(json['cancelledAt']),
      cancelledBy: _readNullableString(json, 'cancelledBy'),
    );
  }

  Map<String, dynamic> cancellationToJson(TripPackageCancellation value) {
    return <String, dynamic>{
      'reasonCode': value.reasonCode.code,
      if (value.reasonLabel != null && value.reasonLabel!.trim().isNotEmpty)
        'reasonLabel': value.reasonLabel!.trim(),
      if (value.cancelledAt != null)
        'cancelledAt': Timestamp.fromDate(value.cancelledAt!),
      if (value.cancelledBy != null && value.cancelledBy!.trim().isNotEmpty)
        'cancelledBy': value.cancelledBy!.trim(),
    };
  }

  TripLocation readLocation(
    Object? value, {
    String fieldName = 'location',
  }) {
    return _readLocation(value, fieldName: fieldName);
  }

  Map<String, dynamic> locationToJson(TripLocation value) {
    return <String, dynamic>{
      'latitude': value.latitude,
      'longitude': value.longitude,
      'address': value.address.trim(),
    };
  }

  TripLocation _readLocation(Object? value, {required String fieldName}) {
    final json = _asMap(value, fieldName: fieldName);
    final latitude = (json['latitude'] as num?)?.toDouble();
    final longitude = (json['longitude'] as num?)?.toDouble();
    final address = _readString(
      json,
      'address',
      fieldName: '$fieldName.address',
    );
    if (latitude == null || longitude == null) {
      throw StateError('$fieldName inválido.');
    }
    return TripLocation(
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }

  Map<String, dynamic> _asMap(
    Object? value, {
    String fieldName = 'map',
  }) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw StateError('$fieldName inválido.');
  }

  String _readString(
    Map<String, dynamic> json,
    String key, {
    String? fieldName,
  }) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw StateError(fieldName ?? '$key inválido.');
  }

  String? _readNullableString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  int _readInt(Map<String, dynamic> json, String key, {int? fallback}) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (fallback != null) {
      return fallback;
    }
    throw StateError('$key inválido.');
  }

  int _readMultiplierBasisPoints(
    Map<String, dynamic> json,
    String key, {
    required String fieldName,
    int? fallback,
  }) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (fallback != null) {
      return fallback;
    }
    throw StateError('$fieldName inválido.');
  }

  DateTime? _readDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
