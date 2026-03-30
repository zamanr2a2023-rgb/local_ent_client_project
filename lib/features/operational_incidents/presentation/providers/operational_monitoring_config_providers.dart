import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../../auth/presentation/providers/manager_permissions_provider.dart';
import '../../application/providers/operational_monitoring_config_domain_providers.dart';
import '../../domain/entities/operational_monitoring_config.dart';

final operationalMonitoringConfigStreamProvider =
    StreamProvider<OperationalMonitoringConfig?>((ref) {
      return ref.watch(watchOperationalMonitoringConfigProvider)();
    });

final operationalMonitoringConfigCanManageProvider = Provider<bool>((ref) {
  final canUpdateTripSupport = ref.watch(
    managerCanAccessProvider(ManagerPermission.updateTripSupport),
  );
  final profileAsync = ref.watch(currentUserProfileProvider);
  return profileAsync.maybeWhen(
    data: (profile) {
      if (profile == null) {
        return false;
      }
      if (profile.role == ProfileRole.admin) {
        return true;
      }
      return profile.role == ProfileRole.manager && canUpdateTripSupport;
    },
    orElse: () => false,
  );
});
