import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/balance.dart';

class BalanceFirestoreMapper {
  const BalanceFirestoreMapper();

  Balance fromJson(Map<String, dynamic> json, {required String clientId}) {
    final balance = Money.fromJson(json['balance'], fieldName: 'balance');
    final debtLimit = Money.fromJson(json['debtLimit'], fieldName: 'debtLimit');
    balance.assertSameCurrency(
      debtLimit,
      operation: 'balance_schema_validation',
    );
    return Balance(
      clientId: clientId,
      balance: balance,
      debtLimit: debtLimit,
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toUpdateJson(Balance balance) {
    return {
      'balance': balance.balance.toJson(),
      'debtLimit': balance.debtLimit.toJson(),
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
