import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/admin_users_repository.dart';
import '../../domain/usecases/create_admin_user.dart';
import '../../domain/usecases/update_admin_user.dart';
import '../../domain/usecases/upload_admin_user_photo.dart';
import '../../domain/usecases/watch_admin_users.dart';
import '../../domain/usecases/watch_client_users.dart';
import '../../domain/usecases/watch_driver_users.dart';

final adminUsersRepositoryProvider = Provider<AdminUsersRepository>((ref) {
  throw UnimplementedError('AdminUsersRepository deve ser fornecido.');
});

final watchAdminUsersProvider = Provider<WatchAdminUsers>((ref) {
  return WatchAdminUsers(ref.watch(adminUsersRepositoryProvider));
});

final watchDriverUsersProvider = Provider<WatchDriverUsers>((ref) {
  return WatchDriverUsers(ref.watch(adminUsersRepositoryProvider));
});

final watchClientUsersProvider = Provider<WatchClientUsers>((ref) {
  return WatchClientUsers(ref.watch(adminUsersRepositoryProvider));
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
