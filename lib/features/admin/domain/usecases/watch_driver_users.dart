import 'dart:developer' as developer;

import '../../../auth/domain/entities/profile_role.dart';
import '../entities/admin_user.dart';
import '../repositories/admin_users_repository.dart';

class WatchDriverUsers {
  WatchDriverUsers(this._repository);

  final AdminUsersRepository _repository;

  Stream<List<AdminUser>> call() {
    developer.log(
      'A subscrever lista de motoristas para alertas.',
      name: 'WatchDriverUsers',
    );
    return _repository.watchUsers().map(
          (users) => users
              .where((user) => user.role == ProfileRole.driver)
              .toList(growable: false),
        );
  }
}
