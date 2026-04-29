import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/admin/presentation/providers/admin_audit_entries_provider.dart';
import '../../../features/admin/presentation/providers/manager_visible_users_provider.dart';
import '../../../features/auth/presentation/providers/auth_status_provider.dart';
import '../../../features/auth/presentation/providers/current_user_profile_provider.dart';
import '../../../features/auth/presentation/providers/manager_permissions_controller.dart';
import '../../../features/chat/presentation/providers/chat_thread_provider.dart';
import '../../../features/manager/presentation/providers/manager_operational_trips_provider.dart';
import '../../../features/reports/presentation/providers/reports_results_provider.dart';
import '../../../features/support/application/providers/support_domain_providers.dart';

class ManagerPermissionsLifecycleBinder extends ConsumerStatefulWidget {
  const ManagerPermissionsLifecycleBinder({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  ConsumerState<ManagerPermissionsLifecycleBinder> createState() =>
      _ManagerPermissionsLifecycleBinderState();
}

class _ManagerPermissionsLifecycleBinderState
    extends ConsumerState<ManagerPermissionsLifecycleBinder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      return;
    }
    ref
        .read(managerPermissionsControllerProvider.notifier)
        .refreshOnForeground();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStatusProvider, (previous, next) {
      final previousStatus = previous?.valueOrNull;
      final nextStatus = next.valueOrNull;
      if (previousStatus == null || nextStatus == null) {
        return;
      }
      if (previousStatus.isAvailable == nextStatus.isAvailable &&
          previousStatus.role == nextStatus.role) {
        return;
      }
      developer.log(
        'Sessão alterada. A invalidar providers dependentes do utilizador.',
        name: 'ManagerPermissionsLifecycleBinder',
      );
      ref.invalidate(currentUserProfileProvider);
      ref.invalidate(chatThreadProvider);
      ref.invalidate(chatMessagesProvider);
      ref.invalidate(opsChatThreadsProvider);
      ref.invalidate(supportRequestsStreamProvider);
      ref.invalidate(clientSupportRequestsStreamProvider);
    });
    ref.listen<int>(managerPermissionRevisionProvider, (previous, next) {
      if (previous == null || previous == next) {
        return;
      }
      developer.log(
        'Permissões alteradas. A invalidar providers dependentes.',
        name: 'ManagerPermissionsLifecycleBinder',
      );
      ref.invalidate(managerOperationalTripsProvider);
      ref.invalidate(managerVisibleUsersProvider);
      ref.invalidate(reportsResultsProvider);
      ref.invalidate(adminAuditEntriesProvider);
      ref.invalidate(supportRequestsStreamProvider);
    });
    return widget.child;
  }
}
