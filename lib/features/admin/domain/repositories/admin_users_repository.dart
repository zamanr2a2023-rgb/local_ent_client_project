import 'dart:typed_data';

import '../entities/admin_user.dart';
import '../entities/admin_user_draft.dart';
import '../entities/admin_user_update.dart';

abstract class AdminUsersRepository {
  Stream<List<AdminUser>> watchUsers();
  Stream<List<AdminUser>> watchDriverUsers();
  Stream<List<AdminUser>> watchClientUsers();
  Future<String> createUser(AdminUserDraft draft);
  Future<void> updateUser(AdminUserUpdate update);
  Future<void> deleteUser(String userId);
  Future<String> uploadUserPhoto({
    required String userId,
    required Uint8List bytes,
    required String contentType,
  });
}
