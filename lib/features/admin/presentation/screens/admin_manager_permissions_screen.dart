import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/domain/entities/manager_permission.dart';
import '../../application/providers/admin_manager_permissions_domain_providers.dart';
import '../../domain/entities/admin_manager_permissions_entry.dart';
import '../providers/admin_manager_updated_by_label_provider.dart';

class AdminManagerPermissionsScreen extends ConsumerStatefulWidget {
  const AdminManagerPermissionsScreen({super.key});

  @override
  ConsumerState<AdminManagerPermissionsScreen> createState() =>
      _AdminManagerPermissionsScreenState();
}

class _AdminManagerPermissionsScreenState
    extends ConsumerState<AdminManagerPermissionsScreen> {
  final Map<String, Map<ManagerPermission, bool>> _draftsByManagerId =
      <String, Map<ManagerPermission, bool>>{};
  final Set<String> _savingManagerIds = <String>{};
  bool _isBulkApplying = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final managersAsync = ref.watch(managerPermissionsEntriesStreamProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminManagerPermissionsTitle),
        actions: <Widget>[
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: managersAsync.when(
          data: (managers) {
            if (managers.isEmpty) {
              return Center(
                child: Text(
                  l10n.adminManagerPermissionsEmpty,
                  style: AppTypography.body,
                ),
              );
            }
            final unconfigured = managers.where((entry) => !entry.isConfigured);
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.s24),
              children: <Widget>[
                Text(
                  l10n.adminManagerPermissionsHeadline,
                  style: AppTypography.headline,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.adminManagerPermissionsDescription,
                  style: AppTypography.body,
                ),
                if (unconfigured.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.s16),
                  _UnconfiguredManagersBanner(
                    count: unconfigured.length,
                    isLoading: _isBulkApplying,
                    onApplyOperationalPreset: _isBulkApplying
                        ? null
                        : () => _applyPresetToUnconfigured(
                            managers: unconfigured.toList(growable: false),
                            preset: _operationalPreset(),
                          ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                ...managers.map((entry) => _buildManagerCard(context, entry)),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar managers para configuração de permissões.',
              name: 'AdminManagerPermissionsScreen',
              error: error,
              stackTrace: stackTrace,
            );
            return Center(
              child: Text(
                l10n.adminManagerPermissionsLoadError,
                style: AppTypography.body,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildManagerCard(
    BuildContext context,
    AdminManagerPermissionsEntry entry,
  ) {
    final l10n = AppLocalizations.of(context);
    final draft = _draftsByManagerId.putIfAbsent(
      entry.userId,
      () => Map<ManagerPermission, bool>.from(entry.permissions),
    );
    final isSaving = _savingManagerIds.contains(entry.userId);
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    final updatedAtLabel = entry.updatedAt == null
        ? l10n.adminManagerPermissionsNeverUpdated
        : formatter.format(entry.updatedAt!.toLocal());
    final updatedBy = entry.updatedBy?.trim();
    final updatedByLabelAsync = updatedBy == null || updatedBy.isEmpty
        ? const AsyncValue<String?>.data(null)
        : ref.watch(adminManagerUpdatedByLabelProvider(updatedBy));
    final updatedByLabel =
        updatedByLabelAsync.valueOrNull?.trim().isNotEmpty ?? false
        ? updatedByLabelAsync.valueOrNull!.trim()
        : l10n.adminManagerPermissionsUnknownActor;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(entry.displayName, style: AppTypography.title),
                    if (entry.email?.trim().isNotEmpty ?? false)
                      Text(entry.email!, style: AppTypography.bodySmall),
                  ],
                ),
              ),
              _ConfigurationChip(isConfigured: entry.isConfigured),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.adminManagerPermissionsUpdatedBy(
              updatedAtLabel,
              updatedByLabel,
            ),
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              OutlinedButton(
                onPressed: () => _applyPreset(
                  userId: entry.userId,
                  preset: _readOnlyPreset(),
                ),
                child: Text(l10n.adminManagerPermissionsPresetReadOnly),
              ),
              OutlinedButton(
                onPressed: () => _applyPreset(
                  userId: entry.userId,
                  preset: _operationalPreset(),
                ),
                child: Text(l10n.adminManagerPermissionsPresetOperational),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          ..._buildPermissionSwitches(context, entry.userId, draft),
          const SizedBox(height: AppSpacing.s8),
          FilledButton(
            onPressed: isSaving ? null : () => _save(entry.userId),
            child: isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.adminManagerPermissionsSaveAction),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPermissionSwitches(
    BuildContext context,
    String userId,
    Map<ManagerPermission, bool> draft,
  ) {
    final l10n = AppLocalizations.of(context);
    return ManagerPermission.values
        .map((permission) {
          final value = draft[permission] ?? false;
          return SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(_permissionLabel(l10n, permission)),
            value: value,
            onChanged: (nextValue) {
              setState(() {
                draft[permission] = nextValue;
                _draftsByManagerId[userId] = Map<ManagerPermission, bool>.from(
                  draft,
                );
              });
            },
          );
        })
        .toList(growable: false);
  }

  Future<void> _save(String userId) async {
    final l10n = AppLocalizations.of(context);
    final draft = _draftsByManagerId[userId];
    if (draft == null) {
      return;
    }
    setState(() {
      _savingManagerIds.add(userId);
    });
    try {
      await ref.read(setManagerPermissionsProvider)(
        userId: userId,
        permissions: draft,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminManagerPermissionsSaveSuccess)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar permissões de manager.',
        name: 'AdminManagerPermissionsScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminManagerPermissionsSaveError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingManagerIds.remove(userId);
        });
      }
    }
  }

  void _applyPreset({
    required String userId,
    required Map<ManagerPermission, bool> preset,
  }) {
    setState(() {
      _draftsByManagerId[userId] = Map<ManagerPermission, bool>.from(preset);
    });
  }

  Future<void> _applyPresetToUnconfigured({
    required List<AdminManagerPermissionsEntry> managers,
    required Map<ManagerPermission, bool> preset,
  }) async {
    if (managers.isEmpty) {
      return;
    }
    setState(() {
      _isBulkApplying = true;
    });
    try {
      for (final manager in managers) {
        await ref.read(setManagerPermissionsProvider)(
          userId: manager.userId,
          permissions: preset,
        );
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).adminManagerPermissionsBulkApplied,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isBulkApplying = false;
        });
      }
    }
  }

  Map<ManagerPermission, bool> _readOnlyPreset() {
    return <ManagerPermission, bool>{
      for (final permission in ManagerPermission.values) permission: false,
      ManagerPermission.viewTrips: true,
      ManagerPermission.viewReports: true,
      ManagerPermission.viewAudit: true,
      ManagerPermission.viewDrivers: true,
      ManagerPermission.viewClients: true,
      ManagerPermission.viewSupportRequests: true,
      ManagerPermission.manageClientChats: true,
    };
  }

  Map<ManagerPermission, bool> _operationalPreset() {
    return <ManagerPermission, bool>{
      for (final permission in ManagerPermission.values) permission: true,
    };
  }

  String _permissionLabel(AppLocalizations l10n, ManagerPermission permission) {
    switch (permission) {
      case ManagerPermission.viewTrips:
        return l10n.managerPermissionViewTrips;
      case ManagerPermission.viewReports:
        return l10n.managerPermissionViewReports;
      case ManagerPermission.viewAudit:
        return l10n.managerPermissionViewAudit;
      case ManagerPermission.viewDrivers:
        return l10n.managerPermissionViewDrivers;
      case ManagerPermission.viewClients:
        return l10n.managerPermissionViewClients;
      case ManagerPermission.viewSupportRequests:
        return l10n.managerPermissionViewSupportRequests;
      case ManagerPermission.manageClientChats:
        return 'Gerir conversas de clientes';
      case ManagerPermission.cancelTripBySupport:
        return l10n.managerPermissionCancelTripBySupport;
      case ManagerPermission.updateTripSupport:
        return l10n.managerPermissionUpdateTripSupport;
      case ManagerPermission.resolvePasswordHelpRequest:
        return l10n.managerPermissionResolvePasswordHelpRequest;
      case ManagerPermission.manageEvents:
        return l10n.managerPermissionManageEvents;
      case ManagerPermission.assignVehicleToDriver:
        return l10n.managerPermissionAssignVehicleToDriver;
      case ManagerPermission.editDriverStatus:
        return l10n.managerPermissionEditDriverStatus;
      case ManagerPermission.manageTariffs:
        return l10n.adminTariffsTitle;
      case ManagerPermission.manageTripPackages:
        return l10n.managerPermissionManageTripPackages;
    }
  }
}

class _ConfigurationChip extends StatelessWidget {
  const _ConfigurationChip({required this.isConfigured});

  final bool isConfigured;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = isConfigured ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.s8),
      ),
      child: Text(
        isConfigured
            ? l10n.adminManagerPermissionsConfigured
            : l10n.adminManagerPermissionsUnconfigured,
        style: AppTypography.caption.copyWith(color: color),
      ),
    );
  }
}

class _UnconfiguredManagersBanner extends StatelessWidget {
  const _UnconfiguredManagersBanner({
    required this.count,
    required this.isLoading,
    required this.onApplyOperationalPreset,
  });

  final int count;
  final bool isLoading;
  final VoidCallback? onApplyOperationalPreset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.adminManagerPermissionsUnconfiguredCount(count),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.warning,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          OutlinedButton(
            onPressed: onApplyOperationalPreset,
            child: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.adminManagerPermissionsApplyOperationalToPending),
          ),
        ],
      ),
    );
  }
}
