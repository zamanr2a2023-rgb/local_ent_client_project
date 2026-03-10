import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/support_contact_config.dart';

class SupportContactConfigFirestoreMapper {
  const SupportContactConfigFirestoreMapper();

  SupportContactConfig fromJson(Map<String, dynamic> json) {
    return SupportContactConfig(
      supportPhone: (json['supportPhone'] as String?)?.trim() ?? '',
      updatedAt: _asDateTime(json['updatedAt']),
      updatedBy: (json['updatedBy'] as String?)?.trim(),
      version: json['version'] is int ? json['version'] as int : null,
    );
  }

  Map<String, dynamic> toCreateJson(SupportContactConfigDraft draft) {
    return <String, dynamic>{
      'supportPhone': draft.supportPhone.trim(),
      'updatedBy': draft.updatedBy.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
      if (draft.version != null) 'version': draft.version,
    };
  }

  DateTime? _asDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
