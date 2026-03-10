import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/driver_tracking_permission_status.dart';
import '../providers/driver_background_tracking_runtime_controller.dart';

class DriverBackgroundTrackingPermissionBanner extends ConsumerWidget {
  const DriverBackgroundTrackingPermissionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runtimeState = ref.watch(
      driverBackgroundTrackingRuntimeControllerProvider,
    );
    if (!runtimeState.shouldShowPermissionGate) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final isForegroundOnly =
        runtimeState.permissionStatus ==
        DriverTrackingPermissionStatus.foregroundOnly;
    final title = isForegroundOnly
        ? l10n.driverBackgroundTrackingDisabledTitle
        : l10n.driverBackgroundTrackingPermissionMissingTitle;
    final message = isForegroundOnly
        ? l10n.driverBackgroundTrackingDisabledMessage
        : l10n.driverBackgroundTrackingPermissionMissingMessage;
    final actionLabel = runtimeState.shouldOpenSettingsCta
        ? l10n.driverBackgroundTrackingOpenSettingsAction
        : l10n.driverBackgroundTrackingPermissionAction;
    final controller = ref.read(
      driverBackgroundTrackingRuntimeControllerProvider.notifier,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.32),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.s4),
                  child: Icon(
                    Icons.location_searching,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.title.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: AppSpacing.s6),
                      Text(message, style: AppTypography.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(
              onPressed: runtimeState.isPermissionActionInProgress
                  ? null
                  : () => _handleAction(
                      context: context,
                      ref: ref,
                      runtimeState: runtimeState,
                      controller: controller,
                    ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction({
    required BuildContext context,
    required WidgetRef ref,
    required DriverBackgroundTrackingRuntimeState runtimeState,
    required DriverBackgroundTrackingRuntimeController controller,
  }) async {
    if (runtimeState.shouldOpenSettingsCta) {
      await controller.openPermissionSettings();
      return;
    }
    controller.logDisclosureShown();
    final l10n = AppLocalizations.of(context);
    final accepted =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: Text(l10n.driverBackgroundTrackingDisclosureTitle),
              content: Text(l10n.driverBackgroundTrackingDisclosureMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(
                    l10n.driverBackgroundTrackingDisclosureDismiss,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(
                    l10n.driverBackgroundTrackingDisclosureContinue,
                  ),
                ),
              ],
            );
          },
        ) ??
        false;
    if (accepted) {
      await controller.handlePermissionDisclosureAccepted();
      return;
    }
    controller.handlePermissionDisclosureDeferred();
  }
}
