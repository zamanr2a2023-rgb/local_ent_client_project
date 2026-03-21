import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/balance_adjustment.dart';
import '../../domain/entities/balance_adjustment_draft.dart';

class BalanceAdjustmentFirestoreMapper {
  const BalanceAdjustmentFirestoreMapper();

  BalanceAdjustment fromJson(Map<String, dynamic> json, String id) {
    return BalanceAdjustment(
      id: id,
      clientId: json['clientId'] as String? ?? '',
      adminId: json['adminId'] as String? ?? '',
      delta: Money.fromJson(json['delta'], fieldName: 'delta'),
      reason: json['reason'] as String? ?? '',
      createdAt: _mapTimestamp(json['createdAt']),
      tripId: json['tripId'] as String?,
      cycleIndex: _mapInteger(json['cycleIndex']),
    );
  }

  Map<String, dynamic> toCreateJson(BalanceAdjustmentDraft draft) {
    return {
      'clientId': draft.clientId,
      'adminId': draft.adminId,
      'delta': draft.delta.toJson(),
      'reason': draft.reason,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  DateTime? _mapTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  int? _mapInteger(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return null;
  }
}
