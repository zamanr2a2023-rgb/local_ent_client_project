import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/presentation/providers/manager_permissions_controller.dart';
import '../../application/providers/admin_users_domain_providers.dart';
import '../../domain/entities/admin_user.dart';

final managerVisibleUsersProvider = StreamProvider<List<AdminUser>>((ref) {
  ref.watch(managerPermissionRevisionProvider);
  final canViewDrivers = ref.watch(
    managerHasPermissionProvider(ManagerPermission.viewDrivers),
  );
  final canViewClients = ref.watch(
    managerHasPermissionProvider(ManagerPermission.viewClients),
  );

  if (!canViewDrivers && !canViewClients) {
    developer.log(
      'Manager sem permissões para visualizar utilizadores.',
      name: 'ManagerVisibleUsersProvider',
    );
    return Stream<List<AdminUser>>.value(const <AdminUser>[]);
  }

  final watchDrivers = ref.watch(watchDriverUsersProvider);
  final watchClients = ref.watch(watchClientUsersProvider);
  if (canViewDrivers && !canViewClients) {
    return watchDrivers();
  }
  if (!canViewDrivers && canViewClients) {
    return watchClients();
  }
  return _mergeUserStreams(
    watchDrivers(),
    watchClients(),
  );
});

Stream<List<AdminUser>> _mergeUserStreams(
  Stream<List<AdminUser>> drivers,
  Stream<List<AdminUser>> clients,
) {
  final controller = StreamController<List<AdminUser>>();
  var driversState = const <AdminUser>[];
  var clientsState = const <AdminUser>[];
  late final StreamSubscription<List<AdminUser>> driverSubscription;
  late final StreamSubscription<List<AdminUser>> clientSubscription;

  void emitMerged() {
    final mergedById = <String, AdminUser>{};
    for (final user in driversState) {
      mergedById[user.id] = user;
    }
    for (final user in clientsState) {
      mergedById[user.id] = user;
    }
    final merged = mergedById.values.toList()
      ..sort((left, right) {
        final leftName = left.name.trim().toLowerCase();
        final rightName = right.name.trim().toLowerCase();
        return leftName.compareTo(rightName);
      });
    controller.add(merged);
  }

  controller.onListen = () {
    driverSubscription = drivers.listen(
      (event) {
        driversState = event;
        emitMerged();
      },
      onError: controller.addError,
    );
    clientSubscription = clients.listen(
      (event) {
        clientsState = event;
        emitMerged();
      },
      onError: controller.addError,
    );
  };

  controller.onCancel = () async {
    await driverSubscription.cancel();
    await clientSubscription.cancel();
    await controller.close();
  };

  return controller.stream;
}
