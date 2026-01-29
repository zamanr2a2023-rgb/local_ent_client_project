import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/admin_transport_type.dart';
import '../../domain/entities/admin_transport_type_draft.dart';

class AdminTransportTypeFirestoreMapper {
  const AdminTransportTypeFirestoreMapper();

  AdminTransportType fromJson(Map<String, dynamic> json, String id) {
    final multiplierValue = json['multiplier'];
    return AdminTransportType(
      id: id,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      multiplier:
          multiplierValue is num ? multiplierValue.toDouble() : 1.0,
      createdAt: _mapTimestamp(json['createdAt']),
      updatedAt: _mapTimestamp(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(AdminTransportTypeDraft draft) {
    return {
      'name': draft.name,
      'description': draft.description,
      'multiplier': draft.multiplier,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  DateTime? _mapTimestamp(Object? value) {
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
