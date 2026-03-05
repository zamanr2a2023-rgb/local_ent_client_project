import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../ui/components/app_button.dart';

class NoPermissionScreen extends StatelessWidget {
  const NoPermissionScreen({
    required this.onRefreshPermissions,
    this.onSignOut,
    super.key,
  });

  final VoidCallback onRefreshPermissions;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.lock_outline,
                  size: AppSpacing.s48,
                  color: AppColors.warning,
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  l10n.managerNoPermissionTitle,
                  style: AppTypography.headline,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.managerNoPermissionDescription,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s24),
                AppPrimaryButton(
                  label: l10n.managerPermissionsRefreshAction,
                  onPressed: onRefreshPermissions,
                ),
                if (onSignOut != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s12),
                  OutlinedButton(
                    onPressed: onSignOut,
                    child: Text(l10n.settingsSignOutAction),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
