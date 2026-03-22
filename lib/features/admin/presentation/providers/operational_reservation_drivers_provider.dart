import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/profile_role.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/presentation/providers/manager_permissions_controller.dart';
import '../../application/providers/admin_users_domain_providers.dart';
import '../../domain/entities/admin_user.dart';

final operationalReservationDriversProvider = StreamProvider<List<AdminUser>>((
  ref,
) {
  final authStatus = ref.watch(authStatusProvider).valueOrNull;
  if (authStatus == null || !authStatus.isAvailable) {
    return Stream<List<AdminUser>>.value(const <AdminUser>[]);
  }
  if (authStatus.role == ProfileRole.admin) {
    return ref.watch(watchDriverUsersProvider)();
  }
  final canViewDrivers = ref.watch(
    managerHasPermissionProvider(ManagerPermission.viewDrivers),
  );
  if (!canViewDrivers) {
    return Stream<List<AdminUser>>.value(const <AdminUser>[]);
  }
  return ref.watch(watchDriverUsersProvider)();
});
