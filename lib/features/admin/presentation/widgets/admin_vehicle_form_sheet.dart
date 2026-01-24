import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/entities/vehicle_transport_type.dart';

enum AdminVehicleFormMode { create, edit }

class AdminVehicleFormPayload {
  final String plate;
  final String model;
  final String capacity;
  final bool isActive;
  final String notes;
  final VehicleTransportType? defaultTransportType;

  const AdminVehicleFormPayload({
    required this.plate,
    required this.model,
    required this.capacity,
    required this.isActive,
    required this.notes,
    required this.defaultTransportType,
  });
}

class AdminVehicleFormSheet extends StatefulWidget {
  const AdminVehicleFormSheet({
    required this.mode,
    required this.onSubmit,
    required this.isSubmitting,
    required this.errorMessage,
    required this.transportTypes,
    this.vehicle,
    super.key,
  });

  final AdminVehicleFormMode mode;
  final Vehicle? vehicle;
  final Future<bool> Function(AdminVehicleFormPayload payload) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;
  final List<VehicleTransportType> transportTypes;

  @override
  State<AdminVehicleFormSheet> createState() => _AdminVehicleFormSheetState();
}

class _AdminVehicleFormSheetState extends State<AdminVehicleFormSheet> {
  late final TextEditingController _plateController;
  late final TextEditingController _modelController;
  late final TextEditingController _capacityController;
  late final TextEditingController _notesController;
  late bool _isActive;
  VehicleTransportType? _selectedTransportType;

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _plateController = TextEditingController(text: vehicle?.plate ?? '');
    _modelController = TextEditingController(text: vehicle?.model ?? '');
    _capacityController = TextEditingController(
      text: vehicle == null ? '' : vehicle.capacity.toString(),
    );
    _notesController = TextEditingController(text: vehicle?.notes ?? '');
    _isActive = vehicle?.isActive ?? true;
    _selectedTransportType = vehicle?.defaultTransportType;
  }

  @override
  void dispose() {
    _plateController.dispose();
    _modelController.dispose();
    _capacityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTypography.bodySmall,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.brand),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCreate = widget.mode == AdminVehicleFormMode.create;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.s24,
          right: AppSpacing.s24,
          top: AppSpacing.s24,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.s24,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isCreate ? l10n.adminFleetCreateTitle : l10n.adminFleetEditTitle,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s16),
              if (!isCreate && widget.vehicle != null) ...[
                Text(
                  widget.vehicle!.plate,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  widget.vehicle!.model,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s16),
              ],
              TextFormField(
                controller: _plateController,
                decoration: _inputDecoration(l10n.adminFleetPlateLabel),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _modelController,
                decoration: _inputDecoration(l10n.adminFleetModelLabel),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _capacityController,
                decoration: _inputDecoration(l10n.adminFleetCapacityLabel),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.s12),
              DropdownButtonFormField<VehicleTransportType?>(
                initialValue: _selectedTransportType,
                decoration:
                    _inputDecoration(l10n.adminFleetDefaultTransportLabel),
                items: [
                  DropdownMenuItem<VehicleTransportType?>(
                    value: null,
                    child: Text(l10n.adminFleetDefaultTransportPlaceholder),
                  ),
                  ...widget.transportTypes.map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(type.name),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedTransportType = value;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _notesController,
                decoration: _inputDecoration(l10n.adminFleetNotesLabel),
                textInputAction: TextInputAction.newline,
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.s12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
                title: Text(
                  l10n.adminFleetActiveToggle,
                  style: AppTypography.body,
                ),
              ),
              if (widget.errorMessage != null) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  widget.errorMessage!,
                  style: AppTypography.bodySmall.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                label: isCreate
                    ? l10n.adminFleetCreateAction
                    : l10n.adminFleetSaveAction,
                onPressed: widget.isSubmitting ? null : _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    developer.log(
      'Submeter formulário de viatura.',
      name: 'AdminVehicleFormSheet',
    );
    final payload = AdminVehicleFormPayload(
      plate: _plateController.text,
      model: _modelController.text,
      capacity: _capacityController.text,
      isActive: _isActive,
      notes: _notesController.text,
      defaultTransportType: _selectedTransportType,
    );
    final success = await widget.onSubmit(payload);
    if (!mounted || !success) {
      return;
    }
    Navigator.of(context).pop();
  }
}
