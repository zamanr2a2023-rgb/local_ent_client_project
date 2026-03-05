import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/admin_user_draft.dart';
import '../../domain/entities/admin_user_update.dart';

class AdminUserFirestoreMapper {
  const AdminUserFirestoreMapper();

  AdminUser fromJson(Map<String, dynamic> json, String id) {
    return AdminUser(
      id: id,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      photoUrl: json['photoUrl'] as String?,
      role: _mapRole(json['role']),
      isActive: json['isActive'] as bool,
      createdAt: _mapTimestamp(json['createdAt']),
      updatedAt: _mapTimestamp(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(AdminUserDraft draft) {
    return {
      'name': draft.name,
      'phone': draft.phone,
      'email': draft.email,
      'role': _roleToValue(draft.role),
      'isActive': draft.isActive,
      'uiCurrency': CurrencyCode.cve.code,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateJson(AdminUserUpdate update) {
    final data = <String, dynamic>{
      'name': update.name,
      'phone': update.phone,
      'email': update.email,
      'role': _roleToValue(update.role),
      'isActive': update.isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (update.photoUrl != null) {
      data['photoUrl'] = update.photoUrl;
    }
    return data;
  }

  ProfileRole _mapRole(Object? value) {
    final roleValue = value?.toString();
    switch (roleValue) {
      case 'client':
        return ProfileRole.client;
      case 'driver':
        return ProfileRole.driver;
      case 'manager':
        return ProfileRole.manager;
      case 'admin':
        return ProfileRole.admin;
    }
    throw StateError('role inválido em users: $roleValue');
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

  String _roleToValue(ProfileRole role) {
    switch (role) {
      case ProfileRole.client:
        return 'client';
      case ProfileRole.driver:
        return 'driver';
      case ProfileRole.manager:
        return 'manager';
      case ProfileRole.admin:
        return 'admin';
    }
  }
}
