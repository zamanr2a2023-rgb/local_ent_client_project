import 'package:flutter/material.dart';

import '../theme/radius.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import '../theme/semantic/app_tones.dart';

enum AppStatusChipEmphasis { subtle, strong }

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({
    super.key,
    required this.label,
    this.tone = Tone.neutral,
    this.emphasis = AppStatusChipEmphasis.subtle,
  });

  final String label;
  final Tone tone;
  final AppStatusChipEmphasis emphasis;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = tone.colors();

    final fontWeight = emphasis == AppStatusChipEmphasis.strong
        ? FontWeight.w600
        : textTheme.labelMedium?.fontWeight;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.chip,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacingSemantics.gap.inline,
          vertical: AppSpacingSemantics.gap.compact,
        ),
        child: Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            color: colors.foreground,
            fontWeight: fontWeight,
          ),
        ),
      ),
    );
  }
}
