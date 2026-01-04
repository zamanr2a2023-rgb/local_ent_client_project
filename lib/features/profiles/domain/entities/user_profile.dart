import '../../../auth/domain/entities/user_account.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.role,
    required this.displayName,
    required this.balanceCents,
    required this.debtLimitCents,
    this.phoneNumber,
    this.email,
    this.isSuspended = false,
  });

  final String id;
  final UserRole role;
  final String displayName;
  final String? phoneNumber;
  final String? email;
  final int balanceCents;
  final int debtLimitCents;
  final bool isSuspended;

  UserProfile copyWith({
    String? displayName,
    String? phoneNumber,
    String? email,
    int? balanceCents,
    int? debtLimitCents,
    bool? isSuspended,
  }) {
    return UserProfile(
      id: id,
      role: role,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      balanceCents: balanceCents ?? this.balanceCents,
      debtLimitCents: debtLimitCents ?? this.debtLimitCents,
      isSuspended: isSuspended ?? this.isSuspended,
    );
  }
}
