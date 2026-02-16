import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';

class AdminTransportTypeFormPayload {
  final String id;
  final String name;
  final String description;
  final String multiplier;

  const AdminTransportTypeFormPayload({
    required this.id,
    required this.name,
    required this.description,
    required this.multiplier,
  });
}

class AdminTransportTypeFormSheet extends StatefulWidget {
  const AdminTransportTypeFormSheet({
    required this.onSubmit,
    required this.isSubmitting,
    required this.errorMessage,
    super.key,
  });

  final Future<bool> Function(AdminTransportTypeFormPayload payload) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;

  @override
  State<AdminTransportTypeFormSheet> createState() =>
      _AdminTransportTypeFormSheetState();
}

class _AdminTransportTypeFormSheetState
    extends State<AdminTransportTypeFormSheet> {
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _multiplierController;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _multiplierController = TextEditingController(text: '1.0');
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _multiplierController.dispose();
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
    final rawBottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeBottomInset = rawBottomInset.isFinite && rawBottomInset > 0
        ? rawBottomInset
        : 0.0;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.s24,
          right: AppSpacing.s24,
          top: AppSpacing.s24,
          bottom: safeBottomInset + AppSpacing.s24,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      l10n.adminTransportTypesCreateTitle,
                      style: AppTypography.headline,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    color: AppColors.icon,
                    tooltip: l10n.closeActionLabel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              TextFormField(
                controller: _idController,
                decoration: _inputDecoration(
                  l10n.adminTransportTypesIdLabel,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration(
                  l10n.adminTransportTypesNameLabel,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _descriptionController,
                decoration: _inputDecoration(
                  l10n.adminTransportTypesDescriptionLabel,
                ),
                textInputAction: TextInputAction.newline,
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _multiplierController,
                decoration: _inputDecoration(
                  l10n.adminTransportTypesMultiplierLabel,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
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
                label: l10n.adminTransportTypesCreateAction,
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
      'Submeter formulário de tipo de transporte.',
      name: 'AdminTransportTypeFormSheet',
    );
    final payload = AdminTransportTypeFormPayload(
      id: _idController.text,
      name: _nameController.text,
      description: _descriptionController.text,
      multiplier: _multiplierController.text,
    );
    final success = await widget.onSubmit(payload);
    if (!mounted || !success) {
      return;
    }
    Navigator.of(context).pop();
  }
}
