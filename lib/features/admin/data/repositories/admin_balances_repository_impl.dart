import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/balance_adjustment.dart';
import '../../domain/entities/balance_adjustment_draft.dart';
import '../../domain/entities/client_balance_summary.dart';
import '../../domain/entities/client_profile.dart';
import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_entry_draft.dart';
import '../../domain/repositories/admin_balances_repository.dart';
import '../../domain/repositories/admin_audit_repository.dart';
import '../mappers/balance_adjustment_firestore_mapper.dart';
import '../mappers/client_profile_firestore_mapper.dart';

class AdminBalancesRepositoryImpl implements AdminBalancesRepository {
  AdminBalancesRepositoryImpl(
    this._firestoreService,
    this._clientProfileMapper,
    this._adjustmentMapper,
    this._auditRepository,
  );

  static const int _defaultDebtLimitMinor = -2000;

  final FirestoreService _firestoreService;
  final ClientProfileFirestoreMapper _clientProfileMapper;
  final BalanceAdjustmentFirestoreMapper _adjustmentMapper;
  final AdminAuditRepository _auditRepository;

  @override
  Stream<List<ClientBalanceSummary>> watchClientBalances() {
    developer.log(
      'A observar saldos de clientes.',
      name: 'AdminBalancesRepositoryImpl',
    );
    final profilesStream = _firestoreService.streamCollection(
      path: 'users',
      queryBuilder: (collection) =>
          collection.where('role', isEqualTo: 'client'),
      fromFirestore: _clientProfileMapper.fromJson,
    );
    final balancesStream = _firestoreService.streamCollection(
      path: 'balances',
      queryBuilder: (collection) => collection,
      fromFirestore: _mapBalanceSnapshot,
    );
    return _combineProfilesAndBalances(profilesStream, balancesStream);
  }

  @override
  Stream<List<BalanceAdjustment>> watchBalanceAdjustments({
    String? clientId,
  }) {
    developer.log(
      'A observar ajustes de saldo.',
      name: 'AdminBalancesRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'balance_adjustments',
      queryBuilder: (collection) {
        var query = collection.orderBy('createdAt', descending: true);
        if (clientId != null && clientId.isNotEmpty) {
          query = query.where('clientId', isEqualTo: clientId);
        }
        return query;
      },
      fromFirestore: _adjustmentMapper.fromJson,
    );
  }

  @override
  Future<void> applyBalanceAdjustment(BalanceAdjustmentDraft draft) async {
    developer.log(
      'A aplicar ajuste ao cliente ${draft.clientId}.',
      name: 'AdminBalancesRepositoryImpl',
    );
    final balancePath = 'balances/${draft.clientId}';
    final adjustmentId = _firestoreService.generateDocumentId(
      'balance_adjustments',
    );
    final currentBalance = await _firestoreService.getDocument(
      path: balancePath,
      fromFirestore: (json) => _mapBalanceSnapshot(json, draft.clientId),
    );
    if (currentBalance == null) {
      final initialBalanceData = <String, dynamic>{
        'balance': {
          'amountMinor': draft.delta.amountMinor,
          'currency': CurrencyCode.eur.code,
        },
        'debtLimit': {
          'amountMinor': _defaultDebtLimitMinor,
          'currency': CurrencyCode.eur.code,
        },
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      developer.log(
        'Sem saldo anterior para ${draft.clientId}. '
        'A criar documento de saldo inicial.',
        name: 'AdminBalancesRepositoryImpl',
        level: 1000,
      );
      await _firestoreService.setDocument<Map<String, dynamic>>(
        path: balancePath,
        value: initialBalanceData,
        toFirestore: (value) => value,
      );
    } else {
      final updateData = <String, dynamic>{
        'balance.amountMinor': FieldValue.increment(draft.delta.amountMinor),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      developer.log(
        'Saldo existente para ${draft.clientId}. '
        'A aplicar incremento de ${draft.delta.amountMinor}.',
        name: 'AdminBalancesRepositoryImpl',
        level: 1000,
      );
      await _firestoreService.updateDocument(
        path: balancePath,
        data: updateData,
      );
    }
    await _firestoreService.setDocument<Map<String, dynamic>>(
      path: 'balance_adjustments/$adjustmentId',
      value: _adjustmentMapper.toCreateJson(draft),
      toFirestore: (value) => value,
    );
    final previousBalanceMinor = currentBalance?.balance.amountMinor ?? 0;
    final previousDebtLimitMinor =
        currentBalance?.debtLimit.amountMinor ?? _defaultDebtLimitMinor;
    final nextBalanceMinor = previousBalanceMinor + draft.delta.amountMinor;
    final auditEntry = AuditEntryDraft(
      actionType: AuditActionType.balanceAdjustment,
      adminId: draft.adminId,
      adminEmail: draft.adminEmail,
      reason: draft.reason,
      subject: draft.clientId,
      subjectDisplayName: draft.clientDisplayName,
      subjectEmail: draft.clientEmail,
      beforeValues: {
        'balance': {
          'amountMinor': previousBalanceMinor,
          'currency': CurrencyCode.eur.code,
        },
        'debtLimit': {
          'amountMinor': previousDebtLimitMinor,
          'currency': CurrencyCode.eur.code,
        },
      },
      afterValues: {
        'balance': {
          'amountMinor': nextBalanceMinor,
          'currency': CurrencyCode.eur.code,
        },
        'debtLimit': {
          'amountMinor': previousDebtLimitMinor,
          'currency': CurrencyCode.eur.code,
        },
      },
    );
    await _auditRepository.createAuditEntry(auditEntry);
    developer.log(
      'Ajuste aplicado e registado para ${draft.clientId}.',
      name: 'AdminBalancesRepositoryImpl',
    );
  }

  Stream<List<ClientBalanceSummary>> _combineProfilesAndBalances(
    Stream<List<ClientProfile>> profilesStream,
    Stream<List<_BalanceSnapshot>> balancesStream,
  ) {
    final controller = StreamController<List<ClientBalanceSummary>>();
    List<ClientProfile> profiles = <ClientProfile>[];
    Map<String, _BalanceSnapshot> balances = <String, _BalanceSnapshot>{};
    late StreamSubscription<List<ClientProfile>> profilesSubscription;
    late StreamSubscription<List<_BalanceSnapshot>> balancesSubscription;

    void forwardError(
      Object error,
      StackTrace stackTrace, {
      required String source,
    }) {
      developer.log(
        'CRITICAL: erro no stream combinado de saldos (fonte=$source): '
        '$error',
        name: 'AdminBalancesRepositoryImpl',
        stackTrace: stackTrace,
        level: 1000,
      );
      if (!controller.isClosed) {
        controller.addError(error, stackTrace);
      }
    }

    void emit() {
      final summaries = profiles.map((profile) {
        final snapshot = balances[profile.id];
        return ClientBalanceSummary(
          profile: profile,
          balance:
              snapshot?.balance ??
              const Money(amountMinor: 0, currency: CurrencyCode.eur),
          debtLimit:
              snapshot?.debtLimit ??
              const Money(
                amountMinor: _defaultDebtLimitMinor,
                currency: CurrencyCode.eur,
              ),
        );
      }).toList()..sort((a, b) => a.profile.name.compareTo(b.profile.name));
      controller.add(summaries);
    }

    controller.onListen = () {
      profilesSubscription = profilesStream.listen(
        (event) {
          profiles = event;
          emit();
        },
        onError: (Object error, StackTrace stackTrace) {
          forwardError(error, stackTrace, source: 'users');
        },
      );
      balancesSubscription = balancesStream.listen(
        (event) {
          balances = {
            for (final snapshot in event) snapshot.clientId: snapshot,
          };
          emit();
        },
        onError: (Object error, StackTrace stackTrace) {
          forwardError(error, stackTrace, source: 'balances');
        },
      );
    };

    controller.onCancel = () async {
      await profilesSubscription.cancel();
      await balancesSubscription.cancel();
      await controller.close();
    };

    return controller.stream;
  }

  _BalanceSnapshot _mapBalanceSnapshot(Map<String, dynamic> json, String id) {
    return _BalanceSnapshot(
      clientId: id,
      balance: Money.fromJson(
        json['balance'],
        fieldName: 'balance',
      ),
      debtLimit: Money.fromJson(
        json['debtLimit'],
        fieldName: 'debtLimit',
      ),
    );
  }
}

class _BalanceSnapshot {
  const _BalanceSnapshot({
    required this.clientId,
    required this.balance,
    required this.debtLimit,
  });

  final String clientId;
  final Money balance;
  final Money debtLimit;
}
