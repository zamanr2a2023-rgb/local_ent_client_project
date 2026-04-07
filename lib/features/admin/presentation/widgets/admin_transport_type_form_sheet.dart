import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../formatters/admin_tariff_money_codec.dart';
import '../formatters/admin_tariff_money_input_formatter.dart';
import '../../domain/entities/admin_transport_type.dart';

enum AdminTransportTypeFormMode { create, edit }

class AdminTransportTypeFormPayload {
  final String name;
  final String description;
  final String baseFare;
  final String packagePriceMultiplier;

  const AdminTransportTypeFormPayload({
    required this.name,
    required this.description,
    required this.baseFare,
    required this.packagePriceMultiplier,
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
  final _nameFieldKey = GlobalKey<FormFieldState<String>>();
  final _baseFareFieldKey = GlobalKey<FormFieldState<String>>();
  final _packagePriceMultiplierFieldKey = GlobalKey<FormFieldState<String>>();
  final _descriptionFieldKey = GlobalKey<FormFieldState<String>>();
  final AdminTariffMoneyCodec _moneyCodec = const AdminTariffMoneyCodec();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _baseFareController;
  late final TextEditingController _packagePriceMultiplierController;
  late final FocusNode _nameFocusNode;
  late final FocusNode _baseFareFocusNode;
  late final FocusNode _packagePriceMultiplierFocusNode;
  late final FocusNode _descriptionFocusNode;

  @override
  void initState() {
    super.initState();
    final transportType = widget.transportType;
    _nameController = TextEditingController(text: transportType?.name ?? '');
    _descriptionController = TextEditingController(
      text: transportType?.description ?? '',
    );
    _baseFareController = TextEditingController(
      text: _formatBaseFare(transportType?.baseFare),
    );
    _packagePriceMultiplierController = TextEditingController(
      text: _formatPackageMultiplier(
        transportType?.packagePriceMultiplierBasisPoints,
      ),
    );
    _nameFocusNode = FocusNode();
    _baseFareFocusNode = FocusNode();
    _packagePriceMultiplierFocusNode = FocusNode();
    _descriptionFocusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant AdminTransportTypeFormSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previousBaseFare = oldWidget.transportType?.baseFare;
    final nextBaseFare = widget.transportType?.baseFare;
    if (previousBaseFare == nextBaseFare ||
        _baseFareController.text.trim().isNotEmpty) {
      return;
    }
    final formattedBaseFare = _formatBaseFare(nextBaseFare);
    if (formattedBaseFare.isEmpty) {
      return;
    }
    _baseFareController.value = TextEditingValue(
      text: formattedBaseFare,
      selection: TextSelection.collapsed(offset: formattedBaseFare.length),
      composing: TextRange.empty,
    );
    if (_packagePriceMultiplierController.text.trim().isEmpty) {
      final formattedPackageMultiplier = _formatPackageMultiplier(
        widget.transportType?.packagePriceMultiplierBasisPoints,
      );
      _packagePriceMultiplierController.value = TextEditingValue(
        text: formattedPackageMultiplier,
        selection: TextSelection.collapsed(
          offset: formattedPackageMultiplier.length,
        ),
        composing: TextRange.empty,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _baseFareController.dispose();
    _packagePriceMultiplierController.dispose();
    _nameFocusNode.dispose();
    _baseFareFocusNode.dispose();
    _packagePriceMultiplierFocusNode.dispose();
    _descriptionFocusNode.dispose();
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
    final locale = Intl.getCurrentLocale();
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
                  key: _baseFareFieldKey,
                  focusNode: _baseFareFocusNode,
                  controller: _baseFareController,
                  decoration: _inputDecoration(
                    isCreate
                        ? l10n.adminTransportTypesMultiplierLabel
                        : l10n.adminTransportTypesBaseFareLabel,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  inputFormatters: [
                    AdminTariffMoneyInputFormatter(
                      codec: _moneyCodec,
                      currency: CurrencyCode.eur,
                      locale: locale,
                    ),
                  ],
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.moneyAmount(
                    currency: CurrencyCode.eur,
                    requiredMessage: l10n.adminTransportTypesMissingFieldsError,
                    invalidMessage: 'Introduza uma tarifa base válida.',
                    outOfRangeMessage: 'Introduza uma tarifa base válida.',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextFormField(
                  key: _packagePriceMultiplierFieldKey,
                  focusNode: _packagePriceMultiplierFocusNode,
                  controller: _packagePriceMultiplierController,
                  decoration: _inputDecoration('Ajuste de preço do package'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.decimalRange(
                    minValue: '0.50',
                    maxValue: '3.00',
                    requiredMessage: l10n.adminTransportTypesMissingFieldsError,
                    invalidMessage:
                        'Introduza um fator válido entre 0,50 e 3,00.',
                    outOfRangeMessage:
                        'Introduza um fator válido entre 0,50 e 3,00.',
                  ),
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
        FormFieldFocusTarget(
          fieldKey: _nameFieldKey,
          focusNode: _nameFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _baseFareFieldKey,
          focusNode: _baseFareFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _packagePriceMultiplierFieldKey,
          focusNode: _packagePriceMultiplierFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _descriptionFieldKey,
          focusNode: _descriptionFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }

    final payload = AdminTransportTypeFormPayload(
      name: _nameController.text,
      description: _descriptionController.text,
      baseFare: _baseFareController.text,
      packagePriceMultiplier: _packagePriceMultiplierController.text,
    );
    final success = await widget.onSubmit(payload);
    if (!mounted || !success) {
      return;
    }
    Navigator.of(context).pop();
  }

  bool _canSubmit() {
    final name = _nameController.text.trim();
    final description = _descriptionController.text;
    if (name.length < 2 || description.length > 500) {
      return false;
    }
    return AppValidators.parseMoneyToMinor(
              raw: _baseFareController.text.trim(),
              currency: CurrencyCode.eur,
            ) !=
            null &&
        _isPackageMultiplierWithinRange();
  }

  String _formatBaseFare(Money? value) {
    if (value == null) {
      return '';
    }
    return _moneyCodec.formatMinor(
      amountMinor: value.amountMinor,
      currency: value.currency,
      locale: Intl.getCurrentLocale(),
    );
  }

  String _formatPackageMultiplier(int? basisPoints) {
    if (basisPoints == null) {
      return '1.00';
    }
    return (basisPoints / 10000).toStringAsFixed(2);
  }

  bool _isPackageMultiplierWithinRange() {
    final parsed = AppValidators.parseDecimal(
      _packagePriceMultiplierController.text.trim(),
      requirePositive: true,
    );
    if (parsed == null) {
      return false;
    }
    final basisPoints = _roundHalfUp(
      numerator: parsed.numerator * BigInt.from(10000),
      denominator: parsed.denominator,
    ).toInt();
    return basisPoints >= 5000 && basisPoints <= 30000;
  }

  BigInt _roundHalfUp({
    required BigInt numerator,
    required BigInt denominator,
  }) {
    final quotient = numerator ~/ denominator;
    final remainder = numerator % denominator;
    if (remainder == BigInt.zero) {
      return quotient;
    }
    return remainder * BigInt.from(2) >= denominator
        ? quotient + BigInt.one
        : quotient;
  }
}
