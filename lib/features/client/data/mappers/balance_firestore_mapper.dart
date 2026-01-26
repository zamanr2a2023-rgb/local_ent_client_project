import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/balance.dart';

class BalanceFirestoreMapper {
  const BalanceFirestoreMapper();

  Balance fromJson(Map<String, dynamic> json, {required String clientId}) {
    return Balance(
      clientId: clientId,
      balanceCents: _readInt(json, 'balanceCents', 0, clientId: clientId),
      debtLimitCents: _readInt(
        json,
        'debtLimitCents',
        -2000,
        clientId: clientId,
      ),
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

  int _readInt(
    Map<String, dynamic> json,
    String key,
    int fallback, {
    required String clientId,
  }) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    developer.log(
      'Valor inválido para $key no saldo do cliente $clientId. A usar fallback.',
      name: 'BalanceFirestoreMapper',
    );
    return fallback;
  }
}
