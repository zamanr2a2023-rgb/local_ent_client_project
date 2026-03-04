import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/admin_user.dart';
import '../providers/admin_driver_users_provider.dart';

class AdminEventDriverTargetPicker extends ConsumerWidget {
  const AdminEventDriverTargetPicker({
    required this.selectedDriverIds,
    required this.maxSelectionCount,
    required this.onChanged,
    super.key,
  });

  final Set<String> selectedDriverIds;
  final int maxSelectionCount;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final driversState = ref.watch(adminDriverUsersProvider);
    return driversState.when(
      data: (drivers) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.adminEventsDriverLabel,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s8),
          OutlinedButton.icon(
            onPressed: () => _openDriverPicker(
              context: context,
              drivers: drivers,
            ),
            icon: const Icon(Icons.groups_outlined),
            label: Text(
              selectedDriverIds.isEmpty
                  ? l10n.adminEventsDriverPickerOpenAction
                  : l10n.adminEventsDriverPickerSelectedCount(
                      selectedDriverIds.length,
                      maxSelectionCount,
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.adminEventsDriverPickerSelectedCount(
              selectedDriverIds.length,
              maxSelectionCount,
            ),
            style: AppTypography.bodySmall,
          ),
        ],
      ),
      loading: () => Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: AppSpacing.s8),
          Text(l10n.adminEventsLoadingDrivers),
        ],
      ),
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar motoristas para alertas.',
          name: 'AdminEventDriverTargetPicker',
          error: error,
          stackTrace: stackTrace,
        );
        return Text(
          l10n.adminEventsDriversLoadError,
          style: AppTypography.bodySmall.copyWith(color: AppColors.error),
        );
      },
    );
  }

  Future<void> _openDriverPicker({
    required BuildContext context,
    required List<AdminUser> drivers,
  }) async {
    final selected = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return _DriverTargetPickerSheet(
          drivers: drivers,
          initialSelectedIds: selectedDriverIds,
          maxSelectionCount: maxSelectionCount,
        );
      },
    );
    if (selected == null) {
      return;
    }
    onChanged(selected);
  }
}

class _DriverTargetPickerSheet extends StatefulWidget {
  const _DriverTargetPickerSheet({
    required this.drivers,
    required this.initialSelectedIds,
    required this.maxSelectionCount,
  });

  final List<AdminUser> drivers;
  final Set<String> initialSelectedIds;
  final int maxSelectionCount;

  @override
  State<_DriverTargetPickerSheet> createState() =>
      _DriverTargetPickerSheetState();
}

class _DriverTargetPickerSheetState extends State<_DriverTargetPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  late Set<String> _selectedIds;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedIds = widget.initialSelectedIds.toSet();
    _searchController.addListener(_handleSearchChange);
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearchChange);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filteredDrivers = _filterDrivers(widget.drivers, _searchQuery);
    final mediaQuery = MediaQuery.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24 + mediaQuery.viewInsets.bottom,
        ),
        child: SizedBox(
          height: mediaQuery.size.height * 0.75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adminEventsDriverPickerTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: l10n.adminEventsDriverPickerSearchLabel,
                  filled: true,
                  fillColor: AppColors.surface,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.adminEventsDriverPickerSelectedCount(
                  _selectedIds.length,
                  widget.maxSelectionCount,
                ),
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: AppSpacing.s8),
              Expanded(
                child: _buildDriverList(context, filteredDrivers),
              ),
              const SizedBox(height: AppSpacing.s12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _selectedIds.isEmpty
                      ? null
                      : () => setState(() => _selectedIds = <String>{}),
                  child: Text(l10n.adminEventsDriverPickerClearAction),
                ),
              ),
              AppPrimaryButton(
                label: l10n.adminEventsDriverPickerApplyAction,
                onPressed: () {
                  Navigator.of(context).pop(_selectedIds.toSet());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriverList(BuildContext context, List<AdminUser> drivers) {
    final l10n = AppLocalizations.of(context);
    if (widget.drivers.isEmpty) {
      return Center(
        child: Text(
          l10n.adminEventsDriverPickerEmptyDrivers,
          style: AppTypography.bodySmall,
        ),
      );
    }
    if (drivers.isEmpty) {
      return Center(
        child: Text(
          l10n.adminEventsDriverPickerNoResults,
          style: AppTypography.bodySmall,
        ),
      );
    }
    return ListView.builder(
      itemCount: drivers.length,
      itemBuilder: (context, index) {
        final driver = drivers[index];
        final isSelected = _selectedIds.contains(driver.id);
        final subtitle = driver.email?.trim();
        return CheckboxListTile(
          value: isSelected,
          title: Text(_displayName(driver)),
          subtitle: subtitle == null || subtitle.isEmpty
              ? null
              : Text(subtitle),
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (selected) => _toggleDriver(
            context: context,
            driverId: driver.id,
            shouldSelect: selected ?? false,
          ),
        );
      },
    );
  }

  void _toggleDriver({
    required BuildContext context,
    required String driverId,
    required bool shouldSelect,
  }) {
    if (shouldSelect &&
        !_selectedIds.contains(driverId) &&
        _selectedIds.length >= widget.maxSelectionCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).adminEventsDriverPickerLimitExceeded(
              widget.maxSelectionCount,
            ),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      if (shouldSelect) {
        _selectedIds.add(driverId);
        return;
      }
      _selectedIds.remove(driverId);
    });
  }

  void _handleSearchChange() {
    final nextValue = _searchController.text.trim().toLowerCase();
    if (_searchQuery == nextValue) {
      return;
    }
    setState(() => _searchQuery = nextValue);
  }

  List<AdminUser> _filterDrivers(List<AdminUser> drivers, String query) {
    if (query.isEmpty) {
      return drivers;
    }
    return drivers
        .where((driver) {
          final displayName = _displayName(driver).toLowerCase();
          final email = driver.email?.toLowerCase() ?? '';
          return displayName.contains(query) || email.contains(query);
        })
        .toList(growable: false);
  }

  String _displayName(AdminUser driver) {
    final name = driver.name.trim();
    if (name.isNotEmpty) {
      return name;
    }
    final email = driver.email?.trim();
    if (email != null && email.isNotEmpty) {
      return email;
    }
    return driver.id;
  }
}
