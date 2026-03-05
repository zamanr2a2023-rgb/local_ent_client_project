import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/profile_role.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/exceptions/user_profile_exceptions.dart';

class UserProfileFirestoreMapper {
  const UserProfileFirestoreMapper();

  UserProfile fromJson(Map<String, dynamic> json, {required String uid}) {
    final roleValue = json['role'];
    final role = _mapRole(roleValue);
    final createdAt = _mapCreatedAt(json['createdAt']);
    final updatedAt = _mapCreatedAt(json['updatedAt']);
    return UserProfile(
      uid: uid,
      role: role,
      name: json['name'] as String,
      phone: json['phone'] as String,
      photoUrl: json['photoUrl'] as String?,
      isActive: json['isActive'] as bool,
      discountPercentGlobal: (json['discountPercentGlobal'] as num?)
          ?.toDouble(),
      discountPercentByTime: (json['discountPercentByTime'] as num?)
          ?.toDouble(),
      discountPercentByDistance: (json['discountPercentByDistance'] as num?)
          ?.toDouble(),
      discountFixed: json['discountFixed'] == null
          ? null
          : Money.fromJson(
              json['discountFixed'],
              fieldName: 'discountFixed',
            ),
      uiCurrency: _mapUiCurrency(json['uiCurrency']),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toCreateJson(UserProfile profile) {
    return {
      'role': _roleToValue(profile.role),
      'name': profile.name,
      'phone': profile.phone,
      'isActive': profile.isActive,
      if (profile.discountPercentGlobal != null)
        'discountPercentGlobal': profile.discountPercentGlobal,
      if (profile.discountPercentByTime != null)
        'discountPercentByTime': profile.discountPercentByTime,
      if (profile.discountPercentByDistance != null)
        'discountPercentByDistance': profile.discountPercentByDistance,
      if (profile.discountFixed != null)
        'discountFixed': profile.discountFixed!.toJson(),
      'uiCurrency': (profile.uiCurrency ?? CurrencyCode.cve).code,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateJson(UserProfile profile) {
    return {
      'role': _roleToValue(profile.role),
      'name': profile.name,
      'phone': profile.phone,
      'isActive': profile.isActive,
      if (profile.discountPercentGlobal != null)
        'discountPercentGlobal': profile.discountPercentGlobal,
      if (profile.discountPercentByTime != null)
        'discountPercentByTime': profile.discountPercentByTime,
      if (profile.discountPercentByDistance != null)
        'discountPercentByDistance': profile.discountPercentByDistance,
      if (profile.discountFixed != null)
        'discountFixed': profile.discountFixed!.toJson(),
      if (profile.uiCurrency != null) 'uiCurrency': profile.uiCurrency!.code,
      if (profile.createdAt != null)
        'createdAt': Timestamp.fromDate(profile.createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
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
      default:
        throw UserProfileRoleUnsupportedException(roleValue ?? '');
    }
  }

  DateTime? _mapCreatedAt(Object? value) {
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

  CurrencyCode? _mapUiCurrency(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    try {
      return CurrencyCode.fromCode(value);
    } catch (_) {
      return null;
    }
  }
}
