import 'package:flutter/material.dart';

import '../theme/radius.dart';
import '../theme/semantic/app_color_semantics.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import '../theme/semantic/app_tones.dart';
import '../theme/semantic/app_typography_semantics.dart';
import 'app_icon.dart';

class AppMetricTile extends StatelessWidget {
  const AppMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.supportingText,
    this.icon,
    this.tone = Tone.neutral,
    this.onTap,
  });

  final String label;
  final String value;
  final String? supportingText;
  final IconData? icon;
  final Tone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = tone.colors();
    final accentColor = tone == Tone.neutral
        ? AppColorSemantics.accent.primary
        : colors.accent;

    assert(() {
      debugPrint('AppMetricTile: label="$label" tone=${tone.name}');
      return true;
    }());

    final content = Padding(
      padding: const EdgeInsets.all(AppSpacingSemantics.inset.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                AppIcon(
                  icon!,
                  tone: tone,
                  size: AppIconSize.small,
                ),
                const SizedBox(width: AppSpacingSemantics.gap.inline),
              ],
              Expanded(
                child: Text(
                  label,
                  style: AppTypographySemantics.label.medium.copyWith(
                    color: AppColorSemantics.text.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacingSemantics.gap.compact),
          Text(
            value,
            style: AppTypographySemantics.headline.small.copyWith(
              color: accentColor,
            ),
          ),
          if (supportingText != null) ...[
            const SizedBox(height: AppSpacingSemantics.gap.compact),
            Text(
              supportingText!,
              style: AppTypographySemantics.body.small.copyWith(
                color: AppColorSemantics.text.secondary,
              ),
            ),
          ],
        ],
      ),
    );

    return Material(
      color: colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: AppColorSemantics.border.subtle),
      ),
      child: onTap == null
          ? content
          : InkWell(
              borderRadius: AppRadius.card,
              onTap: onTap,
              child: content,
            ),
    );
  }
}
