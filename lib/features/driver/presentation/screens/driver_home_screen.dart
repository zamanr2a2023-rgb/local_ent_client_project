import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/driver_home_controller.dart';

class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(driverHomeControllerProvider);
    final controller = ref.read(driverHomeControllerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.driverHomeTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.driverHomeHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.driverHomeBody,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s24),
              _AvailabilityCard(
                isAvailable: state.isAvailable,
                isLoading: state.isLoading,
                helperText: state.isAvailable
                    ? l10n.driverAvailabilityActiveHint
                    : l10n.driverAvailabilityInactiveHint,
                onChanged: (value) => controller.toggleAvailability(value),
              ),
              if (state.errorType != null) ...[
                const SizedBox(height: AppSpacing.s16),
                _ErrorCard(message: _errorMessage(l10n, state.errorType!)),
              ],
              const SizedBox(height: AppSpacing.s24),
              _EmptyTripCard(
                title: l10n.driverNoActiveTripTitle,
                description: l10n.driverNoActiveTripBody,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _errorMessage(AppLocalizations l10n, DriverHomeErrorType errorType) {
    switch (errorType) {
      case DriverHomeErrorType.missingDriverId:
        return l10n.driverAvailabilityMissingDriverId;
      case DriverHomeErrorType.loadFailed:
        return l10n.driverAvailabilityLoadError;
      case DriverHomeErrorType.updateFailed:
        return l10n.driverAvailabilityUpdateError;
      case DriverHomeErrorType.locationFailed:
        return l10n.driverAvailabilityLocationError;
    }
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({
    required this.isAvailable,
    required this.isLoading,
    required this.helperText,
    required this.onChanged,
  });

  final bool isAvailable;
  final bool isLoading;
  final String helperText;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.driverAvailabilityTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          SwitchListTile.adaptive(
            value: isAvailable,
            onChanged: isLoading ? null : onChanged,
            activeThumbColor: AppColors.brand,
            activeTrackColor: AppColors.brand.withAlpha(51),
            contentPadding: EdgeInsets.zero,
            title: Text(
              isAvailable
                  ? l10n.driverAvailabilityAvailable
                  : l10n.driverAvailabilityOffline,
              style: AppTypography.body,
            ),
            subtitle: Text(
              helperText,
              style: AppTypography.bodySmall,
            ),
          ),
          if (isLoading) ...[
            const SizedBox(height: AppSpacing.s8),
            Row(
              children: [
                const SizedBox(
                  width: AppSpacing.s16,
                  height: AppSpacing.s16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  l10n.driverAvailabilityUpdating,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyTripCard extends StatelessWidget {
  const _EmptyTripCard({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(description, style: AppTypography.body),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}
