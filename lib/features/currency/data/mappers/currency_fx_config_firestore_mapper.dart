import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/currency_fx_config.dart';

class CurrencyFxConfigFirestoreMapper {
  const CurrencyFxConfigFirestoreMapper();

  CurrencyFxConfig fromJson(Map<String, dynamic> json) {
    return CurrencyFxConfig(
      cveToEur: (json['cveToEur'] as String? ?? '').trim(),
      cveToUsd: (json['cveToUsd'] as String? ?? '').trim(),
      updatedAt: _mapTimestamp(json['updatedAt']),
      updatedBy: (json['updatedBy'] as String?)?.trim(),
      version: json['version'] as int?,
    );
  }

  Map<String, dynamic> toCreateJson(CurrencyFxConfigDraft draft) {
    return {
      'cveToEur': draft.cveToEur.trim(),
      'cveToUsd': draft.cveToUsd.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': draft.updatedBy.trim(),
      if (draft.version != null) 'version': draft.version,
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
}
