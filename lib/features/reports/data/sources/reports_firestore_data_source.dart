import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/report_trip_query.dart';
import '../models/report_trip_page.dart';
import '../models/report_trip_record.dart';
import 'reports_data_source.dart';

class ReportsFirestoreDataSource implements ReportsDataSource {
  ReportsFirestoreDataSource(this._firestoreService);

  final FirestoreService _firestoreService;

  static const List<String> _completedStatuses = [
    'COMPLETED',
    'CHARGE_APPLIED',
  ];

  @override
  Future<ReportTripPage> fetchTripRecords(ReportTripQuery query) async {
    developer.log(
      'A carregar viagens concluídas para relatórios entre ${query.dateRange.start} e ${query.dateRange.end}.',
      name: 'ReportsFirestoreDataSource',
    );
    final snapshot = await _firestoreService.getCollectionQuerySnapshot(
      path: 'trips',
      queryBuilder: (collection) {
        final fieldPath = _dateFieldPath(query.dateField);
        var firestoreQuery = collection
            .where('status', whereIn: _completedStatuses)
            .where(
              fieldPath,
              isGreaterThanOrEqualTo: query.dateRange.start,
            )
            .where(
              fieldPath,
              isLessThanOrEqualTo: query.dateRange.end,
            )
            .orderBy(fieldPath)
            .orderBy(FieldPath.documentId)
            .limit(query.pageSize);
        final cursor = query.cursor;
        if (cursor != null) {
          firestoreQuery = firestoreQuery.startAfter(
            <Object?>[
              Timestamp.fromDate(cursor.timestamp),
              cursor.documentId,
            ],
          );
        }
        return firestoreQuery;
      },
    );
    final trips = snapshot.docs
        .where((doc) => doc.data().isNotEmpty)
        .map((doc) => _TripReportSnapshot.fromJson(doc.data(), doc.id))
        .toList();
    developer.log(
      'Viagens concluídas recebidas: ${trips.length}.',
      name: 'ReportsFirestoreDataSource',
    );
    if (trips.isEmpty) {
      return const ReportTripPage(
        records: <ReportTripRecord>[],
        nextCursor: null,
      );
    }

    final clientIds = <String>{};
    final driverIds = <String>{};
    final vehicleIds = <String>{};
    for (final trip in trips) {
      if (trip.clientId.isNotEmpty) {
        clientIds.add(trip.clientId);
      }
      if (trip.driverId != null && trip.driverId!.isNotEmpty) {
        driverIds.add(trip.driverId!);
      }
      if (trip.vehicleId != null && trip.vehicleId!.isNotEmpty) {
        vehicleIds.add(trip.vehicleId!);
      }
    }

    final clientNames = await _fetchUserNames(clientIds);
    final driverNames = await _fetchUserNames(driverIds);
    final vehicleNames = await _fetchVehicleNames(vehicleIds);

    final missingStartedAt = trips
        .where((trip) => trip.startedAt == null)
        .length;
    if (missingStartedAt > 0) {
      developer.log(
        'CRITICAL: $missingStartedAt viagens concluídas sem horário de início.',
        name: 'ReportsFirestoreDataSource',
      );
    }

    final records = trips
        .map(
          (trip) => ReportTripRecord(
            id: trip.id,
            clientName: _resolveName(
              clientNames,
              trip.clientId,
            ),
            driverName: _resolveName(
              driverNames,
              trip.driverId,
            ),
            vehicleName: _resolveName(
              vehicleNames,
              trip.vehicleId,
            ),
            startedAt: _resolveStartedAt(trip),
            duration: _resolveDuration(trip),
            distanceKm: _resolveDistance(trip),
            totalCost: _resolveTotalCost(trip),
            totalDebt: _resolveTotalDebt(trip),
          ),
        )
        .toList();
    final nextCursor = _buildNextCursor(
      trips,
      query.dateField,
      query.pageSize,
    );
    return ReportTripPage(records: records, nextCursor: nextCursor);
  }

  Future<Map<String, String>> _fetchUserNames(Set<String> ids) async {
    if (ids.isEmpty) {
      return <String, String>{};
    }
    developer.log(
      'A carregar nomes de utilizadores: ${ids.length}.',
      name: 'ReportsFirestoreDataSource',
    );
    final result = <String, String>{};
    for (final chunk in _chunkIds(ids)) {
      final snapshots = await _firestoreService
          .getCollectionQuery<_IdNameSnapshot>(
            path: 'users',
            queryBuilder: (collection) =>
                collection.where(FieldPath.documentId, whereIn: chunk),
            fromFirestore: (json, id) => _IdNameSnapshot(
              id: id,
              name: json['name'] as String? ?? '',
            ),
          );
      for (final snapshot in snapshots) {
        if (snapshot.name.isNotEmpty) {
          result[snapshot.id] = snapshot.name;
        }
      }
    }
    return result;
  }

  Future<Map<String, String>> _fetchVehicleNames(Set<String> ids) async {
    if (ids.isEmpty) {
      return <String, String>{};
    }
    developer.log(
      'A carregar nomes de veículos: ${ids.length}.',
      name: 'ReportsFirestoreDataSource',
    );
    final result = <String, String>{};
    for (final chunk in _chunkIds(ids)) {
      final snapshots = await _firestoreService
          .getCollectionQuery<_IdNameSnapshot>(
            path: 'vehicles',
            queryBuilder: (collection) =>
                collection.where(FieldPath.documentId, whereIn: chunk),
            fromFirestore: (json, id) => _IdNameSnapshot(
              id: id,
              name: _vehicleLabelFromJson(json),
            ),
          );
      for (final snapshot in snapshots) {
        if (snapshot.name.isNotEmpty) {
          result[snapshot.id] = snapshot.name;
        }
      }
    }
    return result;
  }

  Iterable<List<String>> _chunkIds(Set<String> ids, {int size = 10}) sync* {
    final list = ids.toList();
    for (var i = 0; i < list.length; i += size) {
      final end = i + size > list.length ? list.length : i + size;
      yield list.sublist(i, end);
    }
  }

  String _resolveName(Map<String, String> names, String? id) {
    if (id == null || id.isEmpty) {
      return 'Desconhecido';
    }
    return names[id] ?? id;
  }

  DateTime _resolveStartedAt(_TripReportSnapshot trip) {
    return trip.startedAt ??
        trip.completedAt ??
        trip.createdAt ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  Duration _resolveDuration(_TripReportSnapshot trip) {
    final receipt = trip.receipt;
    if (receipt != null) {
      return Duration(minutes: receipt.totalMinutes + receipt.totalWaitMinutes);
    }
    final metering = trip.meteringSnapshot;
    if (metering != null) {
      return Duration(
        minutes: metering.totalMinutes + metering.totalWaitMinutes,
      );
    }
    if (trip.startedAt != null && trip.completedAt != null) {
      return trip.completedAt!.difference(trip.startedAt!);
    }
    return Duration.zero;
  }

  double _resolveDistance(_TripReportSnapshot trip) {
    final receipt = trip.receipt;
    if (receipt != null && receipt.totalDistanceKm > 0) {
      return receipt.totalDistanceKm;
    }
    final metering = trip.meteringSnapshot;
    if (metering != null && metering.totalDistanceKm > 0) {
      return metering.totalDistanceKm;
    }
    return 0;
  }

  double _resolveTotalCost(_TripReportSnapshot trip) {
    final receipt = trip.receipt;
    if (receipt != null && receipt.totalMinor > 0) {
      return receipt.totalMinor / 100;
    }
    if (trip.finalCost != null && trip.finalCost!.amountMinor > 0) {
      return trip.finalCost!.amountMinor / 100;
    }
    final metering = trip.meteringSnapshot;
    if (metering != null && metering.estimatedCostMinor > 0) {
      return metering.estimatedCostMinor / 100;
    }
    return 0;
  }

  double _resolveTotalDebt(_TripReportSnapshot trip) {
    final totalCost = _resolveTotalCost(trip);
    if (totalCost == 0) {
      return 0;
    }
    switch (trip.paymentStatus) {
      case _ReportPaymentStatus.paid:
      case _ReportPaymentStatus.none:
        return 0;
      case _ReportPaymentStatus.pending:
      case _ReportPaymentStatus.failed:
        return totalCost;
    }
  }

  String _vehicleLabelFromJson(Map<String, dynamic> json) {
    final plate = json['plate'] as String? ?? '';
    final model = json['model'] as String? ?? '';
    if (model.isNotEmpty && plate.isNotEmpty) {
      return '$model ($plate)';
    }
    return model.isNotEmpty ? model : plate;
  }
}

String _dateFieldPath(ReportTripDateField field) {
  switch (field) {
    case ReportTripDateField.startedAt:
      return 'timestamps.startedAt';
    case ReportTripDateField.completedAt:
      return 'timestamps.completedAt';
  }
}

ReportTripCursor? _buildNextCursor(
  List<_TripReportSnapshot> trips,
  ReportTripDateField field,
  int pageSize,
) {
  if (trips.isEmpty || trips.length < pageSize) {
    return null;
  }
  final lastTrip = trips.last;
  final timestamp = _cursorTimestampForTrip(lastTrip, field);
  if (timestamp == null) {
    developer.log(
      'CRITICAL: cursor indisponível para paginação de relatórios.',
      name: 'ReportsFirestoreDataSource',
    );
    return null;
  }
  return ReportTripCursor(timestamp: timestamp, documentId: lastTrip.id);
}

DateTime? _cursorTimestampForTrip(
  _TripReportSnapshot trip,
  ReportTripDateField field,
) {
  switch (field) {
    case ReportTripDateField.startedAt:
      return trip.startedAt ?? trip.completedAt ?? trip.createdAt;
    case ReportTripDateField.completedAt:
      return trip.completedAt ?? trip.startedAt ?? trip.createdAt;
  }
}

class _TripReportSnapshot {
  _TripReportSnapshot({
    required this.id,
    required this.clientId,
    required this.driverId,
    required this.vehicleId,
    required this.startedAt,
    required this.completedAt,
    required this.createdAt,
    required this.receipt,
    required this.meteringSnapshot,
    required this.finalCost,
    required this.paymentStatus,
  });

  final String id;
  final String clientId;
  final String? driverId;
  final String? vehicleId;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final _TripReceiptSnapshot? receipt;
  final _TripMeteringSnapshot? meteringSnapshot;
  final _MoneySnapshot? finalCost;
  final _ReportPaymentStatus paymentStatus;

  factory _TripReportSnapshot.fromJson(Map<String, dynamic> json, String id) {
    final timestamps = json['timestamps'];
    final timestampsMap = timestamps is Map ? timestamps : null;
    final startedAt = _mapDate(
      timestampsMap?['startedAt'] ?? json['startedAt'],
    );
    final completedAt = _mapDate(
      timestampsMap?['completedAt'] ?? json['completedAt'],
    );
    final createdAt = _mapDate(
      timestampsMap?['createdAt'] ?? json['createdAt'],
    );
    final metering = _TripMeteringSnapshot.fromJson(json['meteringSnapshot']);
    final receipt = _TripReceiptSnapshot.fromJson(json['receipt']);
    final statusValue = (json['status'] ?? json['state'])?.toString();
    final paymentStatusValue = _extractPaymentStatusValue(json);
    final paymentStatus = _resolvePaymentStatus(
      paymentStatusValue,
      statusValue,
      json,
    );
    return _TripReportSnapshot(
      id: id,
      clientId: json['clientId'] as String? ?? '',
      driverId: json['assignedDriverId'] as String?,
      vehicleId: json['vehicleId'] as String?,
      startedAt: startedAt,
      completedAt: completedAt,
      createdAt: createdAt,
      receipt: receipt,
      meteringSnapshot: metering,
      finalCost: _MoneySnapshot.fromJson(json['finalCost']),
      paymentStatus: paymentStatus,
    );
  }
}

class _MoneySnapshot {
  const _MoneySnapshot({
    required this.amountMinor,
    required this.currency,
  });

  final int amountMinor;
  final String currency;

  static _MoneySnapshot? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    final amountMinor = value['amountMinor'];
    final currency = value['currency'];
    if (amountMinor is! int || currency is! String || currency.trim().isEmpty) {
      return null;
    }
    return _MoneySnapshot(amountMinor: amountMinor, currency: currency.trim());
  }
}

class _TripReceiptSnapshot {
  const _TripReceiptSnapshot({
    required this.totalMinor,
    required this.totalDistanceKm,
    required this.totalMinutes,
    required this.totalWaitMinutes,
  });

  final int totalMinor;
  final double totalDistanceKm;
  final int totalMinutes;
  final int totalWaitMinutes;

  static _TripReceiptSnapshot? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    return _TripReceiptSnapshot(
      totalMinor: value['totalMinor'] as int? ?? 0,
      totalDistanceKm: (value['totalDistanceKm'] as num?)?.toDouble() ?? 0,
      totalMinutes: value['totalMinutes'] as int? ?? 0,
      totalWaitMinutes: value['totalWaitMinutes'] as int? ?? 0,
    );
  }
}

class _TripMeteringSnapshot {
  const _TripMeteringSnapshot({
    required this.totalMinutes,
    required this.totalWaitMinutes,
    required this.totalDistanceKm,
    required this.estimatedCostMinor,
  });

  final int totalMinutes;
  final int totalWaitMinutes;
  final double totalDistanceKm;
  final int estimatedCostMinor;

  static _TripMeteringSnapshot? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    return _TripMeteringSnapshot(
      totalMinutes: value['totalMinutes'] as int? ?? 0,
      totalWaitMinutes: value['totalWaitMinutes'] as int? ?? 0,
      totalDistanceKm: (value['totalDistanceKm'] as num?)?.toDouble() ?? 0,
      estimatedCostMinor: value['estimatedCostMinor'] as int? ?? 0,
    );
  }
}

class _IdNameSnapshot {
  const _IdNameSnapshot({required this.id, required this.name});

  final String id;
  final String name;
}

enum _ReportPaymentStatus {
  none,
  pending,
  paid,
  failed,
}

String? _extractPaymentStatusValue(Map<String, dynamic> json) {
  final payment = json['payment'];
  if (payment is Map && payment['status'] != null) {
    return payment['status']?.toString();
  }
  return json['paymentStatus']?.toString();
}

_ReportPaymentStatus _resolvePaymentStatus(
  String? statusValue,
  String? tripStatus,
  Map<String, dynamic> json,
) {
  if (statusValue != null && statusValue.isNotEmpty) {
    switch (statusValue.toUpperCase()) {
      case 'PAID':
        return _ReportPaymentStatus.paid;
      case 'PENDING':
        return _ReportPaymentStatus.pending;
      case 'FAILED':
        return _ReportPaymentStatus.failed;
      case 'NONE':
        return _ReportPaymentStatus.none;
    }
  }
  if (json['chargeAppliedAt'] != null ||
      _MoneySnapshot.fromJson(json['finalCost']) != null) {
    return _ReportPaymentStatus.paid;
  }
  if (tripStatus?.toUpperCase() == 'COMPLETED') {
    return _ReportPaymentStatus.pending;
  }
  return _ReportPaymentStatus.none;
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
