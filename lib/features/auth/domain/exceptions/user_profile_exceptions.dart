class UserProfileMissingException implements Exception {
  const UserProfileMissingException(this.uid);

  final String uid;

  @override
  String toString() => 'UserProfileMissingException(uid: $uid)';
}

class UserProfileRoleUnsupportedException implements Exception {
  const UserProfileRoleUnsupportedException(this.role);

  final String role;

  @override
  String toString() => 'UserProfileRoleUnsupportedException(role: $role)';
}
