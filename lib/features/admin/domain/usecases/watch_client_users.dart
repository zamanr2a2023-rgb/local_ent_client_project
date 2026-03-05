import 'dart:developer' as developer;

import '../entities/admin_user.dart';
import '../repositories/admin_users_repository.dart';

class WatchClientUsers {
  WatchClientUsers(this._repository);

  final AdminUsersRepository _repository;

  Stream<List<AdminUser>> call() {
    developer.log(
      'A subscrever lista de clientes.',
      name: 'WatchClientUsers',
    );
    return _repository.watchClientUsers();
  }
}
