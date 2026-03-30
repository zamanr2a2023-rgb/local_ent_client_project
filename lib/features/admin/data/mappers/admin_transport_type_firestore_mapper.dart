import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/admin_transport_type.dart';
import '../../domain/entities/admin_transport_type_draft.dart';

class AdminTransportTypeFirestoreMapper {
  const AdminTransportTypeFirestoreMapper();

  AdminTransportType fromJson(Map<String, dynamic> json, String id) {
    return AdminTransportType(
      id: id,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      createdAt: _mapTimestamp(json['createdAt']),
      updatedAt: _mapTimestamp(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(AdminTransportTypeDraft draft) {
    return {
      'name': draft.name,
      'description': draft.description,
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
    return null;
  }
}
