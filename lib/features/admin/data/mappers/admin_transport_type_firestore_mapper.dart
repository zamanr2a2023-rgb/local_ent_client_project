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
      packagePriceMultiplierBasisPoints:
          (json['packagePriceMultiplierBasisPoints'] as num?)?.toInt() ?? 10000,
      createdAt: _mapTimestamp(json['createdAt']),
      updatedAt: _mapTimestamp(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(AdminTransportTypeDraft draft) {
    return {
      'name': draft.name,
      'description': draft.description,
      'packagePriceMultiplierBasisPoints':
          draft.packagePriceMultiplierBasisPoints,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateJson({
    required String name,
    required String description,
    required int packagePriceMultiplierBasisPoints,
  }) {
    return <String, dynamic>{
      'name': name,
      'description': description,
      'packagePriceMultiplierBasisPoints': packagePriceMultiplierBasisPoints,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  String formatPackagePriceMultiplier(int basisPoints) {
    final multiplier = basisPoints / 10000;
    return '${multiplier.toStringAsFixed(2)}x';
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
