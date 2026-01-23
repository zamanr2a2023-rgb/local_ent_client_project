import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/profile_role.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/exceptions/user_profile_exceptions.dart';

class UserProfileFirestoreMapper {
  const UserProfileFirestoreMapper();

  UserProfile fromJson(
    Map<String, dynamic> json, {
    required String uid,
  }) {
    final roleValue = json['role'];
    final role = _mapRole(roleValue);
    final createdAt = _mapCreatedAt(json['createdAt']);
    return UserProfile(
      uid: uid,
      role: role,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson(UserProfile profile) {
    return {
      'role': _roleToValue(profile.role),
      'name': profile.name,
      'phone': profile.phone,
      'isActive': profile.isActive,
      'createdAt': Timestamp.fromDate(profile.createdAt),
    };
  }

  ProfileRole _mapRole(Object? value) {
    final roleValue = value?.toString();
    switch (roleValue) {
      case 'client':
        return ProfileRole.client;
      case 'driver':
        return ProfileRole.driver;
      case 'admin':
        return ProfileRole.admin;
      default:
        throw UserProfileRoleUnsupportedException(roleValue ?? '');
    }
  }

  DateTime _mapCreatedAt(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.parse(value);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  String _roleToValue(ProfileRole role) {
    switch (role) {
      case ProfileRole.client:
        return 'client';
      case ProfileRole.driver:
        return 'driver';
      case ProfileRole.admin:
        return 'admin';
    }
  }
}
