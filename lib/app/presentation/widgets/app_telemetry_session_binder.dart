import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/services/providers/analytics_service_provider.dart';
import '../../../core/services/providers/crash_reporting_service_provider.dart';
import '../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../features/auth/presentation/providers/auth_status_provider.dart';

class AppTelemetrySessionBinder extends ConsumerStatefulWidget {
  const AppTelemetrySessionBinder({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  ConsumerState<AppTelemetrySessionBinder> createState() =>
      _AppTelemetrySessionBinderState();
}

class _AppTelemetrySessionBinderState
    extends ConsumerState<AppTelemetrySessionBinder> {
  final AppLogger _logger = const AppLogger('AppTelemetrySessionBinder');
  String? _boundUserId;
  String? _boundUserRole;

  @override
  Widget build(BuildContext context) {
    ref.listen(authStatusProvider, (previous, next) {
      final previousStatus = previous?.asData?.value;
      final status = next.asData?.value;
      if (status == null) {
        return;
      }

      final analyticsService = ref.read(analyticsServiceProvider);
      final crashReportingService = ref.read(crashReportingServiceProvider);

      if (!status.isAvailable) {
        final shouldLogLogout = previousStatus?.isAvailable ?? false;
        _boundUserId = null;
        _boundUserRole = null;
        unawaited(analyticsService.clearUser());
        unawaited(crashReportingService.clearUser());
        if (shouldLogLogout) {
          _logger.info('Sessão terminada. A limpar contexto de telemetria.');
          unawaited(analyticsService.logLogout());
        }
        return;
      }

      final userId = ref.read(getCurrentUserIdProvider)();
      if (userId == null || userId.isEmpty) {
        _logger.warn(
          'Estado autenticado sem userId disponível para telemetria.',
        );
        return;
      }

      final roleName = status.role.name;
      final shouldRefreshBinding =
          _boundUserId != userId || _boundUserRole != roleName;
      final shouldLogLogin =
          previousStatus != null &&
          !previousStatus.isAvailable &&
          status.isAvailable;

      _boundUserId = userId;
      _boundUserRole = roleName;

      if (shouldRefreshBinding) {
        _logger.info(
          'A associar utilizador à telemetria.',
          requestId: userId,
        );
        unawaited(
          analyticsService.setUser(
            userId: userId,
            userRole: roleName,
          ),
        );
        unawaited(
          crashReportingService.setUser(
            userId: userId,
            userRole: roleName,
          ),
        );
      }

      if (shouldLogLogin) {
        unawaited(analyticsService.logLogin(method: 'email_password'));
      }
    });

    return widget.child;
  }
}
