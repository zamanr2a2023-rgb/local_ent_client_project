import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/manager_permission.dart';
import 'manager_permissions_controller.dart';

final managerCanAccessProvider = Provider.family<bool, ManagerPermission>((
  ref,
  permission,
) {
  return ref.watch(managerHasPermissionProvider(permission));
});
