import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/admin_users_repository.dart';
import '../usecases/create_admin_user.dart';
import '../usecases/update_admin_user.dart';
import '../usecases/upload_admin_user_photo.dart';
import '../usecases/watch_admin_users.dart';
import '../usecases/watch_driver_users.dart';

final adminUsersRepositoryProvider = Provider<AdminUsersRepository>((ref) {
  throw UnimplementedError('AdminUsersRepository deve ser fornecido.');
});

final watchAdminUsersProvider = Provider<WatchAdminUsers>((ref) {
  return WatchAdminUsers(ref.watch(adminUsersRepositoryProvider));
});

final watchDriverUsersProvider = Provider<WatchDriverUsers>((ref) {
  return WatchDriverUsers(ref.watch(adminUsersRepositoryProvider));
});

final createAdminUserProvider = Provider<CreateAdminUser>((ref) {
  return CreateAdminUser(ref.watch(adminUsersRepositoryProvider));
});

final updateAdminUserProvider = Provider<UpdateAdminUser>((ref) {
  return UpdateAdminUser(ref.watch(adminUsersRepositoryProvider));
});

final uploadAdminUserPhotoProvider = Provider<UploadAdminUserPhoto>((ref) {
  return UploadAdminUserPhoto(ref.watch(adminUsersRepositoryProvider));
});
