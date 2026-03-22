import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../client/application/providers/client_domain_providers.dart';
import '../../../client/domain/entities/transport_type.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_draft.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_form_sheet.dart';

final _tripPackageTransportTypesProvider = FutureProvider<List<TransportType>>((
  ref,
) {
  return ref.watch(getTransportTypesProvider)();
});

class TripPackageManagementScreen extends ConsumerStatefulWidget {
  const TripPackageManagementScreen({super.key});

  @override
  ConsumerState<TripPackageManagementScreen> createState() =>
      _TripPackageManagementScreenState();
}

class _TripPackageManagementScreenState
    extends ConsumerState<TripPackageManagementScreen> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final packagesAsync = ref.watch(managementTripPackagesProvider);
    final transportTypesAsync = ref.watch(_tripPackageTransportTypesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.tripPackageManagementTitle),
        actions: <Widget>[
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: packagesAsync.when(
          data: (packages) {
            return transportTypesAsync.when(
              data: (transportTypes) => ListView(
                padding: const EdgeInsets.all(AppSpacing.s24),
                children: <Widget>[
                  Text(
                    l10n.tripPackageManagementHeadline,
                    style: AppTypography.headline,
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    l10n.tripPackageManagementDescription,
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppPrimaryButton(
                    label: l10n.tripPackageManagementCreateAction,
                    onPressed: _isSubmitting
                        ? null
                        : () => _openForm(transportTypes: transportTypes),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  if (packages.isEmpty)
                    Text(
                      l10n.tripPackageManagementEmpty,
                      style: AppTypography.body,
                    ),
                  ...packages.map(
                    (package) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                      child: _TripPackageManagementCard(
                        package: package,
                        onEdit: _isSubmitting
                            ? null
                            : () => _openForm(
                                transportTypes: transportTypes,
                                package: package,
                              ),
                        onToggleActive: _isSubmitting
                            ? null
                            : () => _toggleActive(package),
                      ),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _TripPackageErrorState(
                message: l10n.tripPackageManagementTransportTypeLoadError,
                onRetry: () =>
                    ref.invalidate(_tripPackageTransportTypesProvider),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _TripPackageErrorState(
            message: l10n.tripPackageManagementLoadError,
            onRetry: () => ref.invalidate(managementTripPackagesProvider),
          ),
        ),
      ),
    );
  }

  Future<void> _openForm({
    required List<TransportType> transportTypes,
    TripPackage? package,
  }) async {
    final actorId = ref.read(getCurrentUserIdProvider)() ?? '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => TripPackageFormSheet(
        actorId: actorId,
        transportTypes: transportTypes,
        package: package,
        isSubmitting: _isSubmitting,
        onSubmit: _savePackage,
      ),
    );
  }

  Future<void> _savePackage(TripPackageDraft draft) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      await ref.read(tripPackageRepositoryProvider).savePackage(draft);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveSuccessLabel)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar pacote.',
        name: 'TripPackageManagementScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveErrorLabel)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _toggleActive(TripPackage package) {
    return _savePackage(
      TripPackageDraft(
        id: package.id,
        actorId: ref.read(getCurrentUserIdProvider)() ?? '',
        name: package.name,
        description: package.description,
        destination: package.destination,
        transportType: package.transportType,
        oneWayPrice: package.oneWayPrice,
        roundTripPrice: package.roundTripPrice,
        isActive: !package.isActive,
        minimumLeadTimeMinutes: package.minimumLeadTimeMinutes,
        minimumReturnGapMinutes: package.minimumReturnGapMinutes,
        activationLeadTimeMinutes: package.activationLeadTimeMinutes,
        checkoutCopy: package.checkoutCopy,
        photoUrl: package.photoUrl,
        snapshotVersion: package.snapshotVersion,
      ),
    );
  }
}

class _TripPackageManagementCard extends StatelessWidget {
  const _TripPackageManagementCard({
    required this.package,
    required this.onEdit,
    required this.onToggleActive,
  });

  final TripPackage package;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (package.photoUrl.trim().isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.s12),
                child: Image.network(
                  package.photoUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(package.name, style: AppTypography.title),
                ),
                Chip(
                  label: Text(
                    package.isActive
                        ? l10n.tripPackageManagementActiveChip
                        : l10n.tripPackageManagementInactiveChip,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(package.description, style: AppTypography.bodySmall),
            const SizedBox(height: AppSpacing.s8),
            Text(
              package.destination.address,
              style: AppTypography.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: <Widget>[
                OutlinedButton(
                  onPressed: onEdit,
                  child: Text(l10n.tripPackageManagementEditAction),
                ),
                OutlinedButton(
                  onPressed: onToggleActive,
                  child: Text(
                    package.isActive
                        ? l10n.tripPackageManagementDeactivateAction
                        : l10n.tripPackageManagementActivateAction,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TripPackageErrorState extends StatelessWidget {
  const _TripPackageErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).retryActionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
