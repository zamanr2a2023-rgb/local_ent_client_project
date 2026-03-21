import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/data/mappers/trip_firestore_mapper.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_payment_status.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_cycle.dart';
import '../../../trips/domain/entities/trip_surcharge_status.dart';
import '../../domain/entities/report_debt_filter.dart';
import '../../domain/entities/trip_explorer_dataset.dart';
import '../../domain/entities/trip_explorer_page.dart';
import '../../domain/entities/trip_explorer_query.dart';
import '../../domain/entities/trip_explorer_record.dart';
import '../../domain/repositories/trip_explorer_repository.dart';

class TripExplorerRepositoryImpl implements TripExplorerRepository {
  TripExplorerRepositoryImpl(this._firestoreService);

  static const int _maxSourcePagesPerRequest = 10;
  static const int _datasetPageSize = TripExplorerQuery.maxPageSize;

  final FirestoreService _firestoreService;
  final TripFirestoreMapper _tripMapper = const TripFirestoreMapper();

  @override
  Future<TripExplorerDataset> fetchDataset(
    TripExplorerQuery query, {
    required int maxRecords,
  }) async {
    developer.log(
      'A carregar dataset operacional completo.',
      name: 'TripExplorerRepositoryImpl',
      error: {
        'maxRecords': maxRecords,
        'status': query.tripStatus?.name,
        'exactClientId': query.exactClientId,
        'exactDriverId': query.exactDriverId,
        'exactVehicleId': query.exactVehicleId,
      },
    );
    final records = <TripExplorerRecord>[];
    var cursor = query.cursor;
    var isComplete = true;

    while (records.length < maxRecords) {
      final page = await fetchPage(
        query.withCursor(cursor).copyWith(pageSize: _datasetPageSize),
      );
      records.addAll(page.records);
      if (!page.hasMore || page.nextCursor == null) {
        return TripExplorerDataset(records: records, isComplete: isComplete);
      }
      cursor = page.nextCursor;
      if (records.length >= maxRecords) {
        isComplete = false;
        break;
      }
    }

    developer.log(
      'CRITICAL: dataset operacional excedeu o teto local de exportação.',
      name: 'TripExplorerRepositoryImpl',
      error: {'loadedRecords': records.length, 'maxRecords': maxRecords},
    );
    return TripExplorerDataset(
      records: records.take(maxRecords).toList(growable: false),
      isComplete: isComplete,
    );
  }

  @override
  Future<TripExplorerPage> fetchPage(TripExplorerQuery query) async {
    developer.log(
      'A carregar página do explorador de viagens.',
      name: 'TripExplorerRepositoryImpl',
      error: {
        'cursor': query.cursor?.documentId,
        'pageSize': query.pageSize,
        'status': query.tripStatus?.name,
      },
    );
    final records = <TripExplorerRecord>[];
    final sourcePageSize = _sourcePageSize(query.pageSize);
    var currentCursor = query.cursor;
    TripExplorerCursor? lastVisibleCursor;
    TripExplorerCursor? lastProcessedCursor = query.cursor;
    var sourcePagesFetched = 0;
    var hasMore = false;

    while (records.length < query.pageSize &&
        sourcePagesFetched < _maxSourcePagesPerRequest) {
      final snapshot = await _firestoreService.getCollectionQuerySnapshot(
        path: 'trips',
        queryBuilder: (collection) {
          var firestoreQuery = collection
              .where(
                'requestedAt',
                isGreaterThanOrEqualTo: Timestamp.fromDate(
                  query.dateRange.start,
                ),
              )
              .where(
                'requestedAt',
                isLessThan: Timestamp.fromDate(
                  _toExclusiveRangeEnd(query.dateRange.end),
                ),
              )
              .orderBy('requestedAt', descending: true)
              .orderBy(FieldPath.documentId, descending: true)
              .limit(sourcePageSize);
          if (query.tripStatus != null) {
            firestoreQuery = firestoreQuery.where(
              'status',
              isEqualTo: _tripMapper.stateToValue(query.tripStatus!),
            );
          }
          if (currentCursor != null) {
            firestoreQuery = firestoreQuery.startAfter(<Object?>[
              Timestamp.fromDate(currentCursor.timestamp),
              currentCursor.documentId,
            ]);
          }
          return firestoreQuery;
        },
      );
      final docs = snapshot.docs.where((doc) => doc.data().isNotEmpty).toList();
      if (docs.isEmpty) {
        hasMore = false;
        break;
      }
      sourcePagesFetched += 1;

      var reachedTarget = false;
      for (var index = 0; index < docs.length; index += 1) {
        final doc = docs[index];
        final trip = _tripMapper.fromJson(doc.data(), id: doc.id);
        final cursor = _buildCursor(
          timestamp: _resolveRequestedAt(trip),
          documentId: doc.id,
        );
        lastProcessedCursor = cursor;
        final record = _mapTripToRecord(trip);
        if (!_matchesStructuredFilters(record, query)) {
          continue;
        }
        records.add(record);
        lastVisibleCursor = cursor;
        if (records.length >= query.pageSize) {
          reachedTarget = true;
          hasMore = index < docs.length - 1 || docs.length == sourcePageSize;
          break;
        }
      }

      if (reachedTarget) {
        break;
      }

      currentCursor = lastProcessedCursor;
      hasMore = docs.length == sourcePageSize;
      if (!hasMore) {
        break;
      }
    }

    if (records.length < query.pageSize &&
        sourcePagesFetched >= _maxSourcePagesPerRequest &&
        lastProcessedCursor != null) {
      developer.log(
        'CRITICAL: limite de páginas fonte atingido no explorador de viagens.',
        name: 'TripExplorerRepositoryImpl',
      );
      hasMore = true;
      lastVisibleCursor ??= lastProcessedCursor;
    }

    return TripExplorerPage(
      records: records,
      nextCursor: hasMore ? (lastVisibleCursor ?? lastProcessedCursor) : null,
      hasMore: hasMore,
    );
  }

  bool _matchesStructuredFilters(
    TripExplorerRecord record,
    TripExplorerQuery query,
  ) {
    final exactClientId = query.exactClientId?.trim() ?? '';
    if (exactClientId.isNotEmpty &&
        record.relational.clientId.trim() != exactClientId) {
      return false;
    }
    final exactDriverId = query.exactDriverId?.trim() ?? '';
    if (exactDriverId.isNotEmpty &&
        (record.relational.driverId?.trim() ?? '') != exactDriverId) {
      return false;
    }
    final exactVehicleId = query.exactVehicleId?.trim() ?? '';
    if (exactVehicleId.isNotEmpty &&
        (record.relational.vehicleId?.trim() ?? '') != exactVehicleId) {
      return false;
    }
    if (!_matchesTripFilter(
      query.clientFilterText,
      values: <String>[
        record.relational.clientId,
        record.relational.clientName,
      ],
    )) {
      return false;
    }
    if (!_matchesTripFilter(
      query.driverFilterText,
      values: <String>[
        record.relational.driverId ?? '',
        record.relational.driverName ?? '',
      ],
    )) {
      return false;
    }
    if (!_matchesTripFilter(
      query.vehicleFilterText,
      values: <String>[
        record.relational.vehicleId ?? '',
        record.relational.vehicleName ?? '',
        record.relational.vehiclePlate ?? '',
      ],
    )) {
      return false;
    }
    final debtMinor = record.financial.totalDebt?.amountMinor ?? 0;
    switch (query.debtFilter) {
      case ReportDebtFilter.all:
        return true;
      case ReportDebtFilter.withDebt:
        return debtMinor > 0;
      case ReportDebtFilter.withoutDebt:
        return debtMinor <= 0;
    }
  }

  bool _matchesTripFilter(String filter, {required List<String> values}) {
    final normalizedFilter = _normalize(filter);
    if (normalizedFilter.isEmpty) {
      return true;
    }
    return values.any((value) => _normalize(value).contains(normalizedFilter));
  }

  TripExplorerRecord _mapTripToRecord(Trip trip) {
    final totalMinutes = _resolveOperationalMinutes(trip);
    final totalWaitMinutes = _resolveWaitMinutes(trip);
    final totalDuration = Duration(
      minutes: totalMinutes + totalWaitMinutes,
    );
    final waitDuration = Duration(minutes: totalWaitMinutes);
    final finalCost = _resolveFinalCost(trip);
    final totalDebt = _resolveTotalDebt(trip, finalCost);
    final postChargeTotal = _resolvePostChargeExtensionTotal(trip);
    return TripExplorerRecord(
      operational: TripExplorerOperationalBlock(
        tripId: trip.id,
        status: trip.state,
        transportType: trip.transportType,
        requestedAt: trip.timestamps.requestedAt,
        driverAssignedAt: trip.timestamps.driverAssignedAt,
        acceptedAt: trip.timestamps.acceptedAt,
        driverArrivedAt: trip.timestamps.arrivedAt,
        startedAt: trip.timestamps.startedAt,
        arrivedDestinationAt: trip.timestamps.arrivedDestinationAt,
        completedAt: trip.timestamps.completedAt,
        cancelledAt: trip.timestamps.cancelledAt,
        totalDuration: totalDuration,
        waitDuration: waitDuration,
        distanceKm: _resolveDistanceKm(trip),
        hasMeteringData:
            trip.receipt?.hasMeteringData ?? trip.meteringSnapshot != null,
        pickupAddress: trip.pickup.address,
        destinationAddress: trip.destination.address,
        pickupLatitude: trip.pickup.latitude,
        pickupLongitude: trip.pickup.longitude,
        destinationLatitude: trip.destination.latitude,
        destinationLongitude: trip.destination.longitude,
      ),
      financial: TripExplorerFinancialBlock(
        estimatedTotal: trip.pricingSnapshot.estimatedTotal,
        finalCost: finalCost,
        totalDebt: totalDebt,
        baseFare: _minorMoneyOrNull(trip.receipt?.baseMinor),
        distanceCharge: _minorMoneyOrNull(trip.receipt?.distanceChargeMinor),
        waitCharge: _minorMoneyOrNull(trip.receipt?.waitChargeMinor),
        penalties: _minorMoneyOrNull(trip.receipt?.penaltiesMinor),
        surcharge: _minorMoneyOrNull(trip.receipt?.surchargeMinor),
        subtotal: _minorMoneyOrNull(trip.receipt?.subtotalMinor),
        discount: _minorMoneyOrNull(trip.receipt?.discountMinor),
        multiplier:
            trip.receipt?.multiplier ?? trip.pricingSnapshot.appliedMultiplier,
        multiplierCharge: _minorMoneyOrNull(
          trip.receipt?.multiplierChargeMinor,
        ),
        cancellationFee: trip.cancellationInfo?.fee,
        paymentStatus: trip.payment.status,
        paymentPaidAt: trip.payment.paidAt,
        paymentFailedAt: trip.payment.failedAt,
        pricingSchemaVersion: trip.pricingSnapshot.pricingSchemaVersion,
        appliedMultiplierId: trip.pricingSnapshot.appliedMultiplierId,
        tariffId: trip.pricingSnapshot.tariffId,
        tariffUpdatedAt: trip.pricingSnapshot.tariffUpdatedAt,
        pricingScheduleId: trip.pricingSnapshot.pricingScheduleId,
        specialDayId: trip.pricingSnapshot.specialDayId,
        transportMultiplier: trip.pricingSnapshot.transportMultiplier,
        timeRangeMultiplier: trip.pricingSnapshot.timeRangeMultiplier,
        holidayMultiplier: trip.pricingSnapshot.holidayMultiplier,
        evaluationTimestamp: trip.pricingSnapshot.evaluationTimestamp,
        evaluationTimeZone: trip.pricingSnapshot.evaluationTimeZone,
      ),
      relational: TripExplorerRelationalBlock(
        clientId: trip.participants.clientId,
        clientName: _resolveClientName(trip),
        driverId: trip.participants.driverId,
        driverName: trip.participants.driverSummary?.displayName,
        vehicleId: trip.participants.vehicleId,
        vehicleName: _resolveVehicleName(trip),
        vehiclePlate: trip.participants.vehicleSummary?.plate,
        hasPostChargeExtension:
            trip.postChargeExtension.exists &&
            (trip.postChargeExtension.currentCycle != null ||
                trip.postChargeExtension.history.isNotEmpty),
        postChargeExtensionCyclesCount:
            trip.postChargeExtension.history.length +
            (trip.postChargeExtension.currentCycle == null ? 0 : 1),
        postChargeExtensionChargedTotal: postChargeTotal,
      ),
      audit: TripExplorerAuditBlock(
        statusEnteredAt: trip.statusEnteredAt,
        supportStatus: trip.supportStatus,
        supportNote: trip.supportNote,
        supportUpdatedBy: trip.supportUpdatedBy,
        supportUpdatedAt: trip.supportUpdatedAt,
        unfulfilledReason: trip.unfulfilledReason,
        hasManualSurchargeFlow:
            trip.surchargeRequest.status != TripSurchargeStatus.none,
        manualSurchargeReason: trip.surchargeRequest.reason,
        cancellationReason: trip.cancellationInfo?.reason,
        cancellationActor: trip.cancellationInfo?.actor.name,
        cancellationType: trip.cancellationInfo?.type,
        hasClientRating: trip.rating != null,
      ),
    );
  }

  Money? _resolveFinalCost(Trip trip) {
    if (trip.receipt != null) {
      return _minorMoneyOrNull(trip.receipt!.totalMinor);
    }
    if (trip.cancellationInfo != null && trip.cancellationInfo!.feeMinor > 0) {
      return trip.cancellationInfo!.fee;
    }
    return null;
  }

  Money _resolveTotalDebt(Trip trip, Money? finalCost) {
    if (finalCost == null) {
      return const Money(amountMinor: 0, currency: CurrencyCode.eur);
    }
    switch (trip.payment.status) {
      case TripPaymentStatus.pending:
      case TripPaymentStatus.failed:
        return finalCost;
      case TripPaymentStatus.none:
      case TripPaymentStatus.paid:
        return const Money(amountMinor: 0, currency: CurrencyCode.eur);
    }
  }

  Money? _resolvePostChargeExtensionTotal(Trip trip) {
    final chargedCycles = <TripPostChargeExtensionCycle>[
      ...trip.postChargeExtension.history,
      if (trip.postChargeExtension.currentCycle?.chargedAmount != null)
        trip.postChargeExtension.currentCycle!,
    ];
    if (chargedCycles.isEmpty) {
      return null;
    }
    var totalMinor = 0;
    for (final cycle in chargedCycles) {
      totalMinor += cycle.chargedAmount?.amountMinor ?? 0;
    }
    if (totalMinor <= 0) {
      return null;
    }
    return Money(amountMinor: totalMinor, currency: CurrencyCode.eur);
  }

  int _resolveOperationalMinutes(Trip trip) {
    if (trip.receipt != null) {
      return trip.receipt!.totalMinutes;
    }
    if (trip.meteringSnapshot != null) {
      return trip.meteringSnapshot!.totalMinutes;
    }
    final startedAt = trip.timestamps.startedAt;
    final completedAt = trip.timestamps.completedAt;
    if (startedAt != null && completedAt != null) {
      return completedAt.difference(startedAt).inMinutes;
    }
    return 0;
  }

  int _resolveWaitMinutes(Trip trip) {
    if (trip.receipt != null) {
      return trip.receipt!.totalWaitMinutes;
    }
    if (trip.meteringSnapshot != null) {
      return trip.meteringSnapshot!.totalWaitMinutes;
    }
    return 0;
  }

  double _resolveDistanceKm(Trip trip) {
    if (trip.receipt != null) {
      return trip.receipt!.totalDistanceKm;
    }
    if (trip.meteringSnapshot != null) {
      return trip.meteringSnapshot!.totalDistanceKm;
    }
    return 0;
  }

  String _resolveClientName(Trip trip) {
    final displayName =
        trip.participants.clientSummary?.displayName.trim() ?? '';
    if (displayName.isNotEmpty) {
      return displayName;
    }
    final supportName = trip.clientSupport?.displayName.trim() ?? '';
    if (supportName.isNotEmpty) {
      return supportName;
    }
    return trip.participants.clientId;
  }

  String? _resolveVehicleName(Trip trip) {
    final plate = trip.participants.vehicleSummary?.plate.trim();
    if (plate != null && plate.isNotEmpty) {
      return plate;
    }
    return trip.participants.vehicleId;
  }

  Money? _minorMoneyOrNull(int? minor) {
    if (minor == null) {
      return null;
    }
    return Money(amountMinor: minor, currency: CurrencyCode.eur);
  }

  TripExplorerCursor _buildCursor({
    required DateTime timestamp,
    required String documentId,
  }) {
    return TripExplorerCursor(timestamp: timestamp, documentId: documentId);
  }

  DateTime _resolveRequestedAt(Trip trip) {
    return trip.timestamps.requestedAt ??
        trip.timestamps.createdAt ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  int _sourcePageSize(int pageSize) => (pageSize * 2).clamp(20, 50);

  DateTime _toExclusiveRangeEnd(DateTime end) {
    final isMidnight =
        end.hour == 0 &&
        end.minute == 0 &&
        end.second == 0 &&
        end.millisecond == 0 &&
        end.microsecond == 0;
    return isMidnight ? end.add(const Duration(days: 1)) : end;
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
  }
}
