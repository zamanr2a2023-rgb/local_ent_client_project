import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/domain/services/short_reference_formatter.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../admin/data/mappers/balance_adjustment_firestore_mapper.dart';
import '../../../admin/data/mappers/client_profile_firestore_mapper.dart';
import '../../../admin/domain/entities/balance_adjustment.dart';
import '../../../admin/domain/entities/client_profile.dart';
import '../../domain/entities/client_statement_entry.dart';
import '../../domain/entities/client_statement_dataset.dart';
import '../../domain/entities/client_statement_page.dart';
import '../../domain/entities/client_statement_query.dart';
import '../../domain/entities/client_statement_reconciliation.dart';
import '../../domain/repositories/client_statement_repository.dart';
import '../models/client_statement_trip_snapshot.dart';

class ClientStatementRepositoryImpl implements ClientStatementRepository {
  ClientStatementRepositoryImpl({
    required FirestoreService firestoreService,
    required BalanceAdjustmentFirestoreMapper balanceAdjustmentMapper,
    required ClientProfileFirestoreMapper clientProfileMapper,
  }) : _firestoreService = firestoreService,
       _balanceAdjustmentMapper = balanceAdjustmentMapper,
       _clientProfileMapper = clientProfileMapper;

  static const int _maxSourcePagesPerRequest = 10;

  final FirestoreService _firestoreService;
  final BalanceAdjustmentFirestoreMapper _balanceAdjustmentMapper;
  final ClientProfileFirestoreMapper _clientProfileMapper;
  final ShortReferenceFormatter _shortReferenceFormatter =
      const ShortReferenceFormatter();

  @override
  Future<ClientStatementDataset> fetchDataset(
    ClientStatementQuery query, {
    required int maxRecords,
  }) async {
    developer.log(
      'A carregar dataset completo do extrato do cliente.',
      name: 'ClientStatementRepositoryImpl',
      error: {
        'clientScope': query.clientId ?? 'all_clients',
        'maxRecords': maxRecords,
      },
    );
    final entries = <ClientStatementEntry>[];
    var cursor = query.cursor;
    var isComplete = true;

    while (entries.length < maxRecords) {
      final page = await fetchPage(
        query.withCursor(cursor),
      );
      entries.addAll(page.entries);
      if (!page.hasMore || page.nextCursor == null) {
        return ClientStatementDataset(entries: entries, isComplete: isComplete);
      }
      cursor = page.nextCursor;
      if (entries.length >= maxRecords) {
        isComplete = false;
        break;
      }
    }

    developer.log(
      'CRITICAL: extrato do cliente excedeu o teto local de exportação.',
      name: 'ClientStatementRepositoryImpl',
      error: {
        'clientScope': query.clientId ?? 'all_clients',
        'loadedEntries': entries.length,
      },
    );
    return ClientStatementDataset(
      entries: entries.take(maxRecords).toList(growable: false),
      isComplete: isComplete,
    );
  }

  @override
  Future<ClientStatementPage> fetchPage(ClientStatementQuery query) async {
    developer.log(
      'A carregar página do extrato do cliente.',
      name: 'ClientStatementRepositoryImpl',
      error: {
        'clientScope': query.clientId ?? 'all_clients',
        'cursor': query.cursor?.documentId,
        'pageSize': query.pageSize,
        'movementFilter': query.movementFilter.name,
      },
    );
    final entries = <ClientStatementEntry>[];
    final sourcePageSize = _sourcePageSize(query.pageSize);
    var currentCursor = query.cursor;
    ClientStatementCursor? lastVisibleCursor;
    ClientStatementCursor? lastProcessedCursor = query.cursor;
    var sourcePagesFetched = 0;
    var hasMore = false;
    final selectedClientName = await _resolveSelectedClientName(query.clientId);

    while (entries.length < query.pageSize &&
        sourcePagesFetched < _maxSourcePagesPerRequest) {
      final snapshot = await _firestoreService.getCollectionQuerySnapshot(
        path: 'balance_adjustments',
        queryBuilder: (collection) {
          var firestoreQuery = collection
              .where(
                'createdAt',
                isGreaterThanOrEqualTo: Timestamp.fromDate(
                  query.dateRange.start,
                ),
              )
              .where(
                'createdAt',
                isLessThan: Timestamp.fromDate(
                  _toExclusiveRangeEnd(query.dateRange.end),
                ),
              );
          if (query.clientId != null) {
            firestoreQuery = firestoreQuery.where(
              'clientId',
              isEqualTo: query.clientId,
            );
          }
          firestoreQuery = firestoreQuery
              .orderBy('createdAt', descending: true)
              .orderBy(FieldPath.documentId, descending: true)
              .limit(sourcePageSize);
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
      final adjustments = docs
          .map((doc) => _balanceAdjustmentMapper.fromJson(doc.data(), doc.id))
          .toList(growable: false);
      final tripsById = await _fetchTripsById(adjustments);
      final clientNames = query.clientId == null
          ? await _fetchUserNames(
              adjustments
                  .map((adjustment) => adjustment.clientId.trim())
                  .where((id) => id.isNotEmpty)
                  .toSet(),
            )
          : <String, String>{
              if (query.clientId != null)
                query.clientId!: selectedClientName ?? query.clientId!,
            };
      final adminNames = await _fetchUserNames(
        adjustments
            .map((entry) => entry.adminId)
            .where((id) => id.trim().isNotEmpty && id != 'system')
            .toSet(),
      );

      var reachedTarget = false;
      for (var index = 0; index < docs.length; index += 1) {
        final adjustment = adjustments[index];
        final cursor = _buildCursor(
          timestamp:
              adjustment.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
          documentId: adjustment.id,
        );
        lastProcessedCursor = cursor;
        final entry = _mapAdjustmentToEntry(
          adjustment: adjustment,
          trip: adjustment.tripId == null
              ? null
              : tripsById[adjustment.tripId!],
          clientName: clientNames[adjustment.clientId] ?? adjustment.clientId,
          adminName: adminNames[adjustment.adminId],
        );
        if (!_matchesMovementFilter(entry, query.movementFilter)) {
          continue;
        }
        entries.add(entry);
        lastVisibleCursor = cursor;
        if (entries.length >= query.pageSize) {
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

    if (entries.length < query.pageSize &&
        sourcePagesFetched >= _maxSourcePagesPerRequest &&
        lastProcessedCursor != null) {
      developer.log(
        'CRITICAL: limite de páginas fonte atingido no extrato do cliente.',
        name: 'ClientStatementRepositoryImpl',
      );
      hasMore = true;
      lastVisibleCursor ??= lastProcessedCursor;
    }

    return ClientStatementPage(
      entries: entries,
      nextCursor: hasMore ? (lastVisibleCursor ?? lastProcessedCursor) : null,
      hasMore: hasMore,
    );
  }

  @override
  Future<ClientStatementReconciliation> fetchReconciliation({
    required String? clientId,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    developer.log(
      'A calcular reconciliação do extrato.',
      name: 'ClientStatementRepositoryImpl',
      error: {'clientScope': clientId ?? 'all_clients'},
    );
    final adjustments = await _firestoreService.getCollectionQuery(
      path: 'balance_adjustments',
      queryBuilder: (collection) {
        var firestoreQuery = collection.where(
          'createdAt',
          isLessThan: Timestamp.fromDate(_toExclusiveRangeEnd(periodEnd)),
        );
        if (clientId != null) {
          firestoreQuery = firestoreQuery.where(
            'clientId',
            isEqualTo: clientId,
          );
        }
        return firestoreQuery
            .orderBy('createdAt')
            .orderBy(FieldPath.documentId);
      },
      fromFirestore: _balanceAdjustmentMapper.fromJson,
    );
    if (adjustments.length > 500) {
      developer.log(
        'CRITICAL: reconciliação do extrato acima de 500 movimentos no período acumulado.',
        name: 'ClientStatementRepositoryImpl',
        error: {
          'clientScope': clientId ?? 'all_clients',
          'movementCount': adjustments.length,
        },
      );
    }
    final currency = adjustments.isEmpty
        ? CurrencyCode.eur
        : adjustments.first.delta.currency;
    var openingMinor = 0;
    var creditsMinor = 0;
    var debitsMinor = 0;
    for (final adjustment in adjustments) {
      final createdAt = adjustment.createdAt;
      if (createdAt == null) {
        continue;
      }
      if (createdAt.isBefore(periodStart)) {
        openingMinor += adjustment.delta.amountMinor;
        continue;
      }
      if (adjustment.delta.amountMinor >= 0) {
        creditsMinor += adjustment.delta.amountMinor;
      } else {
        debitsMinor += adjustment.delta.amountMinor.abs();
      }
    }
    final closingMinor = openingMinor + creditsMinor - debitsMinor;
    final debtMinor = closingMinor < 0 ? -closingMinor : 0;
    return ClientStatementReconciliation(
      openingBalance: Money(amountMinor: openingMinor, currency: currency),
      creditsTotal: Money(amountMinor: creditsMinor, currency: currency),
      debitsTotal: Money(amountMinor: debitsMinor, currency: currency),
      closingBalance: Money(amountMinor: closingMinor, currency: currency),
      debtAtPeriodEnd: Money(amountMinor: debtMinor, currency: currency),
    );
  }

  Future<ClientProfile?> _fetchClientProfile(String clientId) {
    return _firestoreService.getDocument(
      path: 'users/$clientId',
      fromFirestore: (json) => _clientProfileMapper.fromJson(json, clientId),
    );
  }

  Future<String?> _resolveSelectedClientName(String? clientId) async {
    if (clientId == null) {
      return null;
    }
    final client = await _fetchClientProfile(clientId);
    if (client == null) {
      return null;
    }
    final name = client.name.trim();
    return name.isEmpty ? null : name;
  }

  Future<Map<String, ClientStatementTripSnapshot>> _fetchTripsById(
    List<BalanceAdjustment> adjustments,
  ) async {
    final tripIds = adjustments
        .map((adjustment) => adjustment.tripId)
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet();
    if (tripIds.isEmpty) {
      return const <String, ClientStatementTripSnapshot>{};
    }
    final entries = await Future.wait(
      tripIds.map((tripId) async {
        try {
          // Statement enrichment must not depend on the full Trip aggregate.
          final snapshot = await _firestoreService
              .document('trips/$tripId')
              .get();
          if (!snapshot.exists) {
            developer.log(
              'Viagem ligada ao extrato inexistente: $tripId.',
              name: 'ClientStatementRepositoryImpl',
            );
            return MapEntry<String, ClientStatementTripSnapshot?>(tripId, null);
          }
          final data = snapshot.data();
          if (data == null || data.isEmpty) {
            developer.log(
              'Viagem ligada ao extrato sem dados utilizáveis: $tripId.',
              name: 'ClientStatementRepositoryImpl',
            );
            return MapEntry<String, ClientStatementTripSnapshot?>(tripId, null);
          }
          return MapEntry<String, ClientStatementTripSnapshot?>(
            tripId,
            ClientStatementTripSnapshot.fromJson(data, id: tripId),
          );
        } catch (error, stackTrace) {
          developer.log(
            'Falha ao carregar snapshot leve da viagem ligada ao extrato: $tripId.',
            name: 'ClientStatementRepositoryImpl',
            error: error,
            stackTrace: stackTrace,
          );
          return MapEntry<String, ClientStatementTripSnapshot?>(tripId, null);
        }
      }),
    );
    final resolvedCount = entries.where((entry) => entry.value != null).length;
    if (resolvedCount != tripIds.length) {
      developer.log(
        'Extrato do cliente com snapshots de viagem parciais: '
        '$resolvedCount/${tripIds.length} resolvidos.',
        name: 'ClientStatementRepositoryImpl',
      );
    }
    return <String, ClientStatementTripSnapshot>{
      for (final entry in entries)
        if (entry.value != null) entry.key: entry.value!,
    };
  }

  Future<Map<String, String>> _fetchUserNames(Set<String> userIds) async {
    if (userIds.isEmpty) {
      return const <String, String>{};
    }
    final resolved = <String, String>{};
    final ids = userIds.toList(growable: false);
    for (var start = 0; start < ids.length; start += 10) {
      final end = (start + 10 < ids.length) ? start + 10 : ids.length;
      final chunk = ids.sublist(start, end);
      final users = await _firestoreService.getCollectionQuery<_UserIdentity>(
        path: 'users',
        queryBuilder: (collection) {
          return collection.where(FieldPath.documentId, whereIn: chunk);
        },
        fromFirestore: (json, id) => _UserIdentity(
          id: id,
          name: (json['name'] as String?)?.trim() ?? '',
        ),
      );
      for (final user in users) {
        if (user.name.isNotEmpty) {
          resolved[user.id] = user.name;
        }
      }
    }
    return resolved;
  }

  ClientStatementEntry _mapAdjustmentToEntry({
    required BalanceAdjustment adjustment,
    required ClientStatementTripSnapshot? trip,
    required String clientName,
    required String? adminName,
  }) {
    final type = _resolveEntryType(adjustment);
    final isCredit = adjustment.delta.amountMinor >= 0;
    final isDebit = !isCredit;
    final source = adjustment.adminId == 'system' ? 'system' : 'admin';
    final extensionAmount = type == ClientStatementEntryType.extensionCharge
        ? Money(
            amountMinor: adjustment.delta.amountMinor.abs(),
            currency: adjustment.delta.currency,
          )
        : null;
    final manualAmount = type == ClientStatementEntryType.manualAdjustment
        ? adjustment.delta
        : null;
    final tripFinalCost = trip?.finalCost;
    return ClientStatementEntry(
      operational: ClientStatementOperationalBlock(
        entryId: adjustment.id,
        createdAt: adjustment.createdAt,
        type: type,
        reason: adjustment.reason,
        isLinkedToTrip: adjustment.tripId != null,
      ),
      financial: ClientStatementFinancialBlock(
        delta: adjustment.delta,
        isCredit: isCredit,
        isDebit: isDebit,
        runningBalanceAfterEntry: null,
        tripFinalCost: tripFinalCost,
        extensionChargedAmount: extensionAmount,
        manualAdjustmentAmount: manualAmount,
      ),
      relational: ClientStatementRelationalBlock(
        clientId: adjustment.clientId,
        clientName: clientName,
        tripId: adjustment.tripId,
        driverId: trip?.driverId,
        driverName: trip?.driverName,
        vehicleId: trip?.vehicleId,
        vehicleName: trip?.vehicleName,
        pickupAddress: trip?.pickupAddress,
        destinationAddress: trip?.destinationAddress,
        extensionCycleIndex: adjustment.cycleIndex,
      ),
      audit: ClientStatementAuditBlock(
        adminId: adjustment.adminId,
        adminName: adminName,
        source: source,
        referenceLabel: adjustment.tripId == null
            ? adjustment.reason
            : _buildTripReferenceLabel(adjustment.tripId),
      ),
    );
  }

  String _buildTripReferenceLabel(String? tripId) {
    final shortReference = _shortReferenceFormatter.format(tripId);
    if (shortReference.isEmpty) {
      return 'Viagem sem referência';
    }
    return 'Viagem $shortReference';
  }

  bool _matchesMovementFilter(
    ClientStatementEntry entry,
    ClientStatementMovementFilter filter,
  ) {
    switch (filter) {
      case ClientStatementMovementFilter.all:
        return true;
      case ClientStatementMovementFilter.credit:
        return entry.financial.isCredit;
      case ClientStatementMovementFilter.debit:
        return entry.financial.isDebit;
      case ClientStatementMovementFilter.tripCharge:
        return entry.operational.type == ClientStatementEntryType.tripCharge;
      case ClientStatementMovementFilter.extensionCharge:
        return entry.operational.type ==
            ClientStatementEntryType.extensionCharge;
      case ClientStatementMovementFilter.manualAdjustment:
        return entry.operational.type ==
            ClientStatementEntryType.manualAdjustment;
    }
  }

  ClientStatementEntryType _resolveEntryType(BalanceAdjustment adjustment) {
    final normalizedReason = adjustment.reason.trim().toLowerCase();
    if (adjustment.tripId != null && adjustment.cycleIndex != null) {
      return ClientStatementEntryType.extensionCharge;
    }
    if (adjustment.adminId != 'system') {
      return ClientStatementEntryType.manualAdjustment;
    }
    if (adjustment.tripId != null &&
        normalizedReason.contains('cobrança da viagem')) {
      return ClientStatementEntryType.tripCharge;
    }
    if (adjustment.delta.amountMinor >= 0) {
      return ClientStatementEntryType.otherCredit;
    }
    return ClientStatementEntryType.otherDebit;
  }

  ClientStatementCursor _buildCursor({
    required DateTime timestamp,
    required String documentId,
  }) {
    return ClientStatementCursor(timestamp: timestamp, documentId: documentId);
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
}

class _UserIdentity {
  const _UserIdentity({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}
