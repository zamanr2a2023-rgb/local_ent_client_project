import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../../l10n/app_localizations.dart';

class AdminBalanceAdjustmentSheet extends StatefulWidget {
  const AdminBalanceAdjustmentSheet({
    required this.clientName,
    required this.clientId,
    required this.selectedCurrency,
    required this.buildEurEquivalent,
    required this.onSubmit,
    required this.isSubmitting,
    required this.errorMessage,
    super.key,
  });

  final String clientName;
  final String clientId;
  final CurrencyCode selectedCurrency;
  final String? Function(String amountText) buildEurEquivalent;
  final bool isSubmitting;
  final String? errorMessage;
  final Future<bool> Function({
    required String amountText,
    required String reason,
    required bool isCredit,
  })
  onSubmit;

  @override
  State<AdminBalanceAdjustmentSheet> createState() =>
      _AdminBalanceAdjustmentSheetState();
}

class _AdminBalanceAdjustmentSheetState
    extends State<AdminBalanceAdjustmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountFieldKey = GlobalKey<FormFieldState<String>>();
  final _reasonFieldKey = GlobalKey<FormFieldState<String>>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  final _amountFocusNode = FocusNode();
  final _reasonFocusNode = FocusNode();
  bool _isCredit = true;

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    _amountFocusNode.dispose();
    _reasonFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.adminBalancesAdjustTitle,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  '${widget.clientName} · ${widget.clientId}',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s16),
                _AdjustmentTypeSelector(
                  isCredit: _isCredit,
                  onChanged: (value) {
                    setState(() => _isCredit = value);
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  key: _amountFieldKey,
                  focusNode: _amountFocusNode,
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    AppInputFormatters.decimalLocalized(
                      maxDecimalDigits:
                          widget.selectedCurrency.minorUnitExponent,
                    ),
                  ],
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText:
                        '${l10n.adminBalancesAdjustAmountLabel} (${widget.selectedCurrency.code})',
                    hintText: l10n.adminBalancesAdjustAmountHint,
                  ),
                  validator: AppValidators.moneyAmount(
                    currency: widget.selectedCurrency,
                    requiredMessage: l10n.adminBalancesAdjustMissingFields,
                    invalidMessage: l10n.adminBalancesAdjustInvalidAmount,
                    outOfRangeMessage: l10n.adminBalancesAdjustInvalidAmount,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  _eurEquivalentLabel(
                    l10n,
                    widget.buildEurEquivalent(_amountController.text),
                  ),
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  key: _reasonFieldKey,
                  focusNode: _reasonFocusNode,
                  controller: _reasonController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.adminBalancesAdjustReasonLabel,
                    hintText: l10n.adminBalancesAdjustReasonHint,
                  ),
                  validator: AppValidators.compose([
                    AppValidators.requiredTrimmed(
                      message: l10n.adminBalancesAdjustMissingFields,
                    ),
                    AppValidators.minLength(
                      min: 3,
                      message: 'Introduza pelo menos 3 caracteres.',
                    ),
                    AppValidators.maxLength(
                      max: 240,
                      message: 'Introduza no máximo 240 caracteres.',
                    ),
                  ]),
                  onChanged: (_) => setState(() {}),
                ),
                if (widget.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    widget.errorMessage!,
                    style: AppTypography.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s24),
                AppPrimaryButton(
                  label: widget.isSubmitting
                      ? l10n.adminBalancesAdjustSubmitting
                      : l10n.adminBalancesAdjustConfirm,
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
      'Submissão de ajuste de saldo.',
      name: 'AdminBalanceAdjustmentSheet',
    );
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _amountFieldKey,
          focusNode: _amountFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _reasonFieldKey,
          focusNode: _reasonFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }

    final success = await widget.onSubmit(
      amountText: _amountController.text,
      reason: _reasonController.text,
      isCredit: _isCredit,
    );
    if (!mounted || !success) {
      return;
    }
    Navigator.of(context).pop();
  }

  bool _canSubmit() {
    final amountValid =
        AppValidators.parseMoneyToMinor(
          raw: _amountController.text,
          currency: widget.selectedCurrency,
          requirePositive: true,
        ) !=
        null;
    final reason = _reasonController.text.trim();
    return amountValid && reason.length >= 3 && reason.length <= 240;
  }

  String _eurEquivalentLabel(AppLocalizations l10n, String? equivalent) {
    if (equivalent == null || equivalent.isEmpty) {
      return l10n.adminBalancesAdjustEurEquivalentUnknown;
    }
    return l10n.adminBalancesAdjustEurEquivalentValue(equivalent);
  }
}

class _AdjustmentTypeSelector extends StatelessWidget {
  const _AdjustmentTypeSelector({
    required this.isCredit,
    required this.onChanged,
  });

  final bool isCredit;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _AdjustmentTypeCard(
            label: l10n.adminBalancesAdjustCredit,
            isSelected: isCredit,
            onTap: () => onChanged(true),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: _AdjustmentTypeCard(
            label: l10n.adminBalancesAdjustDebit,
            isSelected: !isCredit,
            onTap: () => onChanged(false),
          ),
        ),
      ],
    );
  }
}

class _AdjustmentTypeCard extends StatelessWidget {
  const _AdjustmentTypeCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.s12),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brand.withValues(alpha: 0.12) : null,
          borderRadius: BorderRadius.circular(AppSpacing.s12),
          border: Border.all(
            color: isSelected ? AppColors.brand : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? AppColors.brand : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
