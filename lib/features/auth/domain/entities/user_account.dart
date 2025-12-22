class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final UserRole role;
}

enum UserRole {
  client,
  driver,
  dispatcher,
  admin,
  superAdmin,
}
