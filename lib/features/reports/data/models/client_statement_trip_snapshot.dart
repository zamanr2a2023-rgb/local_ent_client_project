import '../../../../core/domain/value_objects/money.dart';

class ClientStatementTripSnapshot {
  const ClientStatementTripSnapshot({
    required this.id,
    required this.driverId,
    required this.driverName,
    required this.vehicleId,
    required this.vehicleName,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.finalCost,
  });

  factory ClientStatementTripSnapshot.fromJson(
    Map<String, dynamic> json, {
    required String id,
  }) {
    final receipt = _ClientStatementTripReceiptSnapshot.fromJson(
      json['receipt'],
    );
    return ClientStatementTripSnapshot(
      id: id,
      driverId: _normalizeString(json['assignedDriverId']),
      driverName: _extractDisplayName(json['driverSummary']),
      vehicleId: _normalizeString(json['vehicleId']),
      vehicleName: _extractVehicleName(json['vehicleSummary']),
      pickupAddress: _extractAddress(json['pickup']),
      destinationAddress: _extractAddress(json['destination']),
      finalCost: receipt == null
          ? null
          : Money(
              amountMinor: receipt.totalMinor,
              currency: CurrencyCode.eur,
            ),
    );
  }

  final String id;
  final String? driverId;
  final String? driverName;
  final String? vehicleId;
  final String? vehicleName;
  final String? pickupAddress;
  final String? destinationAddress;
  final Money? finalCost;
}

class _ClientStatementTripReceiptSnapshot {
  const _ClientStatementTripReceiptSnapshot({
    required this.totalMinor,
  });

  final int totalMinor;

  static _ClientStatementTripReceiptSnapshot? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    final totalMinor = value['totalMinor'];
    if (totalMinor is! int) {
      return null;
    }
    return _ClientStatementTripReceiptSnapshot(totalMinor: totalMinor);
  }
}

String? _extractDisplayName(Object? value) {
  if (value is! Map) {
    return null;
  }
  return _normalizeString(value['displayName']);
}

String? _extractVehicleName(Object? value) {
  if (value is! Map) {
    return null;
  }
  final plate = _normalizeString(value['plate']);
  final model = _normalizeString(value['model']);
  if (plate != null && model != null) {
    return '$model ($plate)';
  }
  return plate ?? model;
}

String? _extractAddress(Object? value) {
  if (value is! Map) {
    return null;
  }
  return _normalizeString(value['address']);
}

String? _normalizeString(Object? value) {
  if (value is! String) {
    return null;
  }
  final normalized = value.trim();
  return normalized.isEmpty ? null : normalized;
}
