import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/admin_manager_permissions_repository.dart';
import '../../domain/entities/admin_manager_permissions_entry.dart';
import '../../domain/usecases/set_manager_permissions.dart';
import '../../domain/usecases/watch_manager_permissions_entries.dart';

final adminManagerPermissionsRepositoryProvider =
    Provider<AdminManagerPermissionsRepository>((ref) {
      throw UnimplementedError(
        'AdminManagerPermissionsRepository deve ser fornecido.',
      );
    });

final watchManagerPermissionsEntriesProvider =
    Provider<WatchManagerPermissionsEntries>((ref) {
      return WatchManagerPermissionsEntries(
        ref.watch(adminManagerPermissionsRepositoryProvider),
      );
    });

final managerPermissionsEntriesStreamProvider =
    StreamProvider<List<AdminManagerPermissionsEntry>>((ref) {
      return ref.watch(watchManagerPermissionsEntriesProvider)();
    });

final setManagerPermissionsProvider = Provider<SetManagerPermissions>((ref) {
  return SetManagerPermissions(
    ref.watch(adminManagerPermissionsRepositoryProvider),
  );
});
