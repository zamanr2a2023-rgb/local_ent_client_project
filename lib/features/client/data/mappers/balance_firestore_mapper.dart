import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/balance.dart';

class BalanceFirestoreMapper {
  const BalanceFirestoreMapper();

  Balance fromJson(Map<String, dynamic> json, {required String clientId}) {
    return Balance(
      clientId: clientId,
      balanceCents: json['balanceCents'] as int? ?? 0,
      debtLimitCents: json['debtLimitCents'] as int? ?? -2000,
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
}
