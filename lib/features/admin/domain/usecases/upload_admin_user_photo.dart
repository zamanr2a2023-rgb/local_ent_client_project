import 'dart:typed_data';

import '../repositories/admin_users_repository.dart';

class UploadAdminUserPhoto {
  final AdminUsersRepository repository;

  const UploadAdminUserPhoto(this.repository);

  Future<String> call({
    required String userId,
    required Uint8List bytes,
    required String contentType,
  }) {
    return repository.uploadUserPhoto(
      userId: userId,
      bytes: bytes,
      contentType: contentType,
    );
  }
}
