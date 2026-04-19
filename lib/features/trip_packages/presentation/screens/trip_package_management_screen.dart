import 'dart:developer' as developer;

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_delete_result.dart';
import '../../domain/entities/trip_package_draft.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_form_sheet.dart';
import '../widgets/trip_package_management_card.dart';

class TripPackageManagementScreen extends ConsumerStatefulWidget {
  const TripPackageManagementScreen({
    super.key,
    this.showScaffold = true,
    this.showSettingsAction = true,
  });

  final bool showScaffold;
  final bool showSettingsAction;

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
    final content = SafeArea(
      child: packagesAsync.when(
        data: (packages) => ListView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          children: <Widget>[
            Text(
              l10n.tripPackageManagementHeadline,
              style: AppTypography.headline,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.tripPackageManagementCatalogDescription,
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppPrimaryButton(
              label: l10n.tripPackageManagementCreateAction,
              onPressed: _isSubmitting ? null : () => _openForm(),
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
                child: TripPackageManagementCard(
                  package: package,
                  isSubmitting: _isSubmitting,
                  onEdit: () => _openForm(package: package),
                  onToggleActive: () => _toggleActive(package),
                  onArchive: () => _archivePackage(package.id),
                  onDelete: () => _deletePackage(package.id),
                ),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _TripPackageErrorState(
          message: l10n.tripPackageManagementLoadError,
          onRetry: () => ref.invalidate(managementTripPackagesProvider),
        ),
      ),
    );
    if (!widget.showScaffold) {
      return content;
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.tripPackageManagementTitle),
        actions: widget.showSettingsAction
            ? <Widget>[
                SettingsActionButton(tooltip: l10n.settingsAction),
              ]
            : const <Widget>[],
      ),
      body: content,
    );
  }

  Future<void> _openForm({TripPackage? package}) async {
    final actorId = ref.read(getCurrentUserIdProvider)() ?? '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => TripPackageFormSheet(
        actorId: actorId,
        package: package,
        isSubmitting: _isSubmitting,
        onSubmit: _savePackage,
        onDelete: package == null ? null : () => _deletePackage(package.id),
      ),
    );
  }

  Future<void> _savePackage(TripPackageDraft draft) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      developer.log(
        'A guardar o template do package ${draft.id ?? 'novo'}.',
        name: 'TripPackageManagementScreen.savePackage',
      );
      await ref.read(tripPackageRepositoryProvider).savePackage(draft);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveSuccessLabel)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar o template do package.',
        name: 'TripPackageManagementScreen.savePackage',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _buildSaveErrorMessage(AppLocalizations.of(context), error),
          ),
        ),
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
        photoUrl: package.photoUrl,
        description: package.description,
        destination: package.destination,
        price: package.price,
        allowedTransportTypes: package.allowedTransportTypes,
        isActive: !package.isActive,
        snapshotVersion: package.snapshotVersion,
        archivedAt: package.archivedAt,
      ),
    );
  }

  Future<void> _archivePackage(String packageId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmAction(
      title: l10n.tripPackageManagementArchiveTitle,
      body: l10n.tripPackageManagementArchiveBody,
    );
    if (!confirmed) {
      return;
    }
    await _runRepositoryAction(
      action: () =>
          ref.read(tripPackageRepositoryProvider).archivePackage(packageId),
      actionLogMessage: 'A arquivar o package $packageId.',
      successMessage: l10n.tripPackageManagementArchiveSuccess,
      failureLogName: 'TripPackageManagementScreen.archivePackage',
      failureMessage: l10n.tripPackageManagementArchiveError,
    );
  }

  Future<bool> _deletePackage(String packageId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirmAction(
      title: l10n.tripPackageManagementDeleteTitle,
      body: l10n.tripPackageManagementDeleteBody,
    );
    if (!confirmed) {
      return false;
    }
    setState(() {
      _isSubmitting = true;
    });
    try {
      developer.log(
        'A eliminar o package $packageId.',
        name: 'TripPackageManagementScreen.deletePackage',
      );
      final result = await ref
          .read(tripPackageRepositoryProvider)
          .deletePackage(packageId);
      if (!mounted) {
        return true;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_buildDeleteSuccessMessage(result))),
      );
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Não foi possível eliminar o package.',
        name: 'TripPackageManagementScreen.deletePackage',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return false;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.tripPackageManagementDeleteError)),
      );
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _runRepositoryAction({
    required Future<void> Function() action,
    required String actionLogMessage,
    required String successMessage,
    required String failureLogName,
    required String failureMessage,
  }) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      developer.log(actionLogMessage, name: failureLogName);
      await action();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error, stackTrace) {
      developer.log(
        failureMessage,
        name: failureLogName,
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureMessage)));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<bool> _confirmAction({
    required String title,
    required String body,
  }) async {
    final decision = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              MaterialLocalizations.of(context).cancelButtonLabel,
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
    return decision ?? false;
  }

  String _buildDeleteSuccessMessage(TripPackageDeleteResult result) {
    final l10n = AppLocalizations.of(context);
    if (result.cancelledDeparturesCount == 0 &&
        result.refundedBookingsCount == 0) {
      return l10n.tripPackageManagementDeleteSuccess;
    }
    return l10n.tripPackageManagementDeleteSuccessWithRefunds(
      result.refundedBookingsCount,
    );
  }

  String _buildSaveErrorMessage(AppLocalizations l10n, Object error) {
    if (error is FirebaseFunctionsException &&
        error.code == 'permission-denied') {
      return l10n.tripPackageManagementPermissionError;
    }
    if (error is FirebaseException && error.code == 'unauthorized') {
      return l10n.tripPackageManagementPermissionError;
    }
    return l10n.saveErrorLabel;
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
            Text(message, style: AppTypography.body),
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
