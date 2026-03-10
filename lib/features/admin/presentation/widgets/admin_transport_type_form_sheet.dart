import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../domain/entities/admin_transport_type.dart';

enum AdminTransportTypeFormMode { create, edit }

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
    required this.mode,
    required this.onSubmit,
    required this.isSubmitting,
    required this.errorMessage,
    this.transportType,
    super.key,
  });

  final AdminTransportTypeFormMode mode;
  final AdminTransportType? transportType;
  final Future<bool> Function(AdminTransportTypeFormPayload payload) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;

  @override
  State<AdminTransportTypeFormSheet> createState() =>
      _AdminTransportTypeFormSheetState();
}

class _AdminTransportTypeFormSheetState
    extends State<AdminTransportTypeFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _idFieldKey = GlobalKey<FormFieldState<String>>();
  final _nameFieldKey = GlobalKey<FormFieldState<String>>();
  final _descriptionFieldKey = GlobalKey<FormFieldState<String>>();
  final _multiplierFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _multiplierController;
  late final FocusNode _idFocusNode;
  late final FocusNode _nameFocusNode;
  late final FocusNode _descriptionFocusNode;
  late final FocusNode _multiplierFocusNode;

  @override
  void initState() {
    super.initState();
    final transportType = widget.transportType;
    _idController = TextEditingController(text: transportType?.id ?? '');
    _nameController = TextEditingController(text: transportType?.name ?? '');
    _descriptionController = TextEditingController(
      text: transportType?.description ?? '',
    );
    _multiplierController = TextEditingController(
      text: transportType == null
          ? '1.0'
          : transportType.multiplier.toStringAsFixed(2),
    );
    _idFocusNode = FocusNode();
    _nameFocusNode = FocusNode();
    _descriptionFocusNode = FocusNode();
    _multiplierFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _multiplierController.dispose();
    _idFocusNode.dispose();
    _nameFocusNode.dispose();
    _descriptionFocusNode.dispose();
    _multiplierFocusNode.dispose();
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
    final isCreate = widget.mode == AdminTransportTypeFormMode.create;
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
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        isCreate
                            ? l10n.adminTransportTypesCreateTitle
                            : l10n.adminTransportTypesEditTitle,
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
                  key: _idFieldKey,
                  focusNode: _idFocusNode,
                  controller: _idController,
                  enabled: isCreate,
                  decoration: _inputDecoration(
                    l10n.adminTransportTypesIdLabel,
                  ),
                  textInputAction: TextInputAction.next,
                  inputFormatters: [AppInputFormatters.slugId(maxLength: 40)],
                  validator: AppValidators.compose([
                    AppValidators.requiredTrimmed(
                      message: l10n.adminTransportTypesMissingFieldsError,
                    ),
                    AppValidators.maxLength(
                      max: 40,
                      message: 'Introduza no máximo 40 caracteres.',
                      trim: true,
                    ),
                  ]),
                  onChanged: isCreate ? (_) => setState(() {}) : null,
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  key: _nameFieldKey,
                  focusNode: _nameFocusNode,
                  controller: _nameController,
                  decoration: _inputDecoration(
                    l10n.adminTransportTypesNameLabel,
                  ),
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.compose([
                    AppValidators.requiredTrimmed(
                      message: l10n.adminTransportTypesMissingFieldsError,
                    ),
                    AppValidators.minLength(
                      min: 2,
                      message: 'Introduza pelo menos 2 caracteres.',
                    ),
                    AppValidators.maxLength(
                      max: 120,
                      message: 'Introduza no máximo 120 caracteres.',
                    ),
                  ]),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  key: _descriptionFieldKey,
                  focusNode: _descriptionFocusNode,
                  controller: _descriptionController,
                  decoration: _inputDecoration(
                    l10n.adminTransportTypesDescriptionLabel,
                  ),
                  textInputAction: TextInputAction.newline,
                  maxLines: 3,
                  validator: AppValidators.maxLength(
                    max: 500,
                    message: 'Introduza no máximo 500 caracteres.',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  key: _multiplierFieldKey,
                  focusNode: _multiplierFocusNode,
                  controller: _multiplierController,
                  decoration: _inputDecoration(
                    l10n.adminTransportTypesMultiplierLabel,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  inputFormatters: [
                    AppInputFormatters.decimalLocalized(maxDecimalDigits: 2),
                  ],
                  textInputAction: TextInputAction.done,
                  validator: AppValidators.decimalRange(
                    minValue: '0.50',
                    maxValue: '10.00',
                    requiredMessage: l10n.adminTransportTypesMissingFieldsError,
                    invalidMessage: 'Introduza um multiplicador válido.',
                    outOfRangeMessage:
                        'Multiplicador fora do intervalo (0,50 a 10,00).',
                  ),
                  onChanged: (_) => setState(() {}),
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
                      ? l10n.adminTransportTypesCreateAction
                      : l10n.adminTransportTypesEditAction,
                  onPressed: widget.isSubmitting || !_canSubmit()
                      ? null
                      : _handleSubmit,
                ),
              ],
            ),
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
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        if (widget.mode == AdminTransportTypeFormMode.create)
          FormFieldFocusTarget(fieldKey: _idFieldKey, focusNode: _idFocusNode),
        FormFieldFocusTarget(
          fieldKey: _nameFieldKey,
          focusNode: _nameFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _descriptionFieldKey,
          focusNode: _descriptionFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _multiplierFieldKey,
          focusNode: _multiplierFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }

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

  bool _canSubmit() {
    final id = _idController.text.trim();
    final name = _nameController.text.trim();
    final description = _descriptionController.text;
    final multiplier = AppValidators.parseDecimal(
      _multiplierController.text,
      requirePositive: true,
    );
    if (id.isEmpty || name.length < 2 || description.length > 500) {
      return false;
    }
    if (multiplier == null) {
      return false;
    }
    final min = AppValidators.parseDecimal('0.50')!;
    final max = AppValidators.parseDecimal('10.00')!;
    final value =
        multiplier.numerator * min.denominator >=
            min.numerator * multiplier.denominator &&
        multiplier.numerator * max.denominator <=
            max.numerator * multiplier.denominator;
    return value;
  }
}
