import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../providers/driver_background_tracking_runtime_controller.dart';

class DriverBackgroundTrackingRuntimeBinder extends ConsumerStatefulWidget {
  const DriverBackgroundTrackingRuntimeBinder({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  ConsumerState<DriverBackgroundTrackingRuntimeBinder> createState() =>
      _DriverBackgroundTrackingRuntimeBinderState();
}

class _DriverBackgroundTrackingRuntimeBinderState
    extends ConsumerState<DriverBackgroundTrackingRuntimeBinder>
    with WidgetsBindingObserver {
  ProviderSubscription<AsyncValue<AuthStatus>>? _authStatusSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authStatusSubscription = ref.listenManual(authStatusProvider, (
      previous,
      next,
    ) {
      next.whenData((authStatus) {
        final controller = ref.read(
          driverBackgroundTrackingRuntimeControllerProvider.notifier,
        );
        if (authStatus.isAvailable && authStatus.role == ProfileRole.driver) {
          unawaited(controller.activate());
          return;
        }
        unawaited(controller.deactivate());
      });
    }, fireImmediately: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final lifecycleState =
          WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
      unawaited(
        ref
            .read(driverBackgroundTrackingRuntimeControllerProvider.notifier)
            .handleAppLifecycleState(lifecycleState),
      );
    });
  }

  @override
  void dispose() {
    _authStatusSubscription?.close();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(
      ref
          .read(driverBackgroundTrackingRuntimeControllerProvider.notifier)
          .handleAppLifecycleState(state),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
