import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/services/post_charge_extension_duration_policy.dart';
import 'post_charge_extension_estimate_summary.dart';

class PostChargeExtensionCustomDurationDialog extends StatefulWidget {
  const PostChargeExtensionCustomDurationDialog({
    super.key,
    required this.locale,
    required this.moneyFormatter,
    required this.estimateForMinutes,
  });

  final String locale;
  final CurrencyFormatter moneyFormatter;
  final Money Function(int minutes) estimateForMinutes;

  @override
  State<PostChargeExtensionCustomDurationDialog> createState() =>
      _PostChargeExtensionCustomDurationDialogState();
}

class _PostChargeExtensionCustomDurationDialogState
    extends State<PostChargeExtensionCustomDurationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _minutesFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _textController;
  late final FocusNode _minutesFocusNode;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _minutesFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _textController.dispose();
    _minutesFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final minutes = int.tryParse(_textController.text.trim());
    final estimate =
        minutes != null && PostChargeExtensionDurationPolicy.isValid(minutes)
        ? widget.estimateForMinutes(minutes)
        : null;

    return AlertDialog(
      title: Text(l10n.clientPostChargeExtensionCustomDialogTitle),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              key: _minutesFieldKey,
              focusNode: _minutesFocusNode,
              controller: _textController,
              keyboardType: TextInputType.number,
              inputFormatters: [AppInputFormatters.integerOnly],
              autofocus: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: InputDecoration(
                labelText: l10n.clientPostChargeExtensionCustomDialogFieldLabel,
                hintText: l10n.clientPostChargeExtensionCustomDialogFieldHint,
              ),
              validator: AppValidators.intRange(
                min: PostChargeExtensionDurationPolicy.minMinutes,
                max: PostChargeExtensionDurationPolicy.maxMinutes,
                requiredMessage:
                    l10n.clientPostChargeExtensionInvalidDurationRange,
                invalidMessage:
                    l10n.clientPostChargeExtensionInvalidDurationRange,
                outOfRangeMessage:
                    l10n.clientPostChargeExtensionInvalidDurationRange,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (estimate != null) ...[
              const SizedBox(height: AppSpacing.s12),
              PostChargeExtensionEstimateSummary(
                requestedMinutes: minutes!,
                estimatedCharge: estimate,
                locale: widget.locale,
                moneyFormatter: widget.moneyFormatter,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.clientPostChargeExtensionCustomDialogCancel),
        ),
        FilledButton(
          onPressed: _canSubmit() ? _handleSubmit : null,
          child: Text(l10n.clientPostChargeExtensionCustomDialogSubmit),
        ),
      ],
    );
  }

  Future<void> _handleSubmit() async {
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _minutesFieldKey,
          focusNode: _minutesFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }
    final value = int.tryParse(_textController.text.trim());
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(value);
  }

  bool _canSubmit() {
    final value = int.tryParse(_textController.text.trim());
    return value != null && PostChargeExtensionDurationPolicy.isValid(value);
  }
}
