import 'package:flutter/material.dart';

import '../theme/semantic/app_spacing_semantics.dart';
import 'app_text.dart';

class AppSummaryRow extends StatelessWidget {
  const AppSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.labelStyle = AppTextStyle.labelSmall,
    this.valueStyle = AppTextStyle.bodyStrongMedium,
    this.labelTone = AppTextTone.secondary,
    this.valueTone = AppTextTone.primary,
    this.valueTextAlign = TextAlign.end,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final String label;
  final String value;
  final AppTextStyle labelStyle;
  final AppTextStyle valueStyle;
  final AppTextTone labelTone;
  final AppTextTone valueTone;
  final TextAlign valueTextAlign;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    assert(() {
      debugPrint('AppSummaryRow: label="$label" value="$value"');
      return true;
    }());

    return Row(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Expanded(
          child: AppText(
            label,
            style: labelStyle,
            tone: labelTone,
          ),
        ),
        const SizedBox(width: AppSpacingSemantics.gap.inline),
        Flexible(
          child: AppText(
            value,
            style: valueStyle,
            tone: valueTone,
            textAlign: valueTextAlign,
          ),
        ),
      ],
    );
  }
}
