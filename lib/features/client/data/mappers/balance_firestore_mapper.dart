import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/balance.dart';

class BalanceFirestoreMapper {
  const BalanceFirestoreMapper();

  Balance fromJson(Map<String, dynamic> json, {required String clientId}) {
    final debtLimitCents =
        _readIntOrDefault(json, 'debtLimitCents', defaultValue: -2000);
    if (!json.containsKey('debtLimitCents')) {
      developer.log(
        'debtLimitCents em falta para $clientId. A usar valor por omissão.',
        name: 'BalanceFirestoreMapper',
      );
    }
    return Balance(
      clientId: clientId,
      balanceCents: _requireInt(json, 'balanceCents'),
      debtLimitCents: debtLimitCents,
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toUpdateJson(Balance balance) {
    return {
      'balanceCents': balance.balanceCents,
      'debtLimitCents': balance.debtLimitCents,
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

  int _requireInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    throw StateError('$key inválido no saldo.');
  }

  int _readIntOrDefault(
    Map<String, dynamic> json,
    String key, {
    required int defaultValue,
  }) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return defaultValue;
  }
}
