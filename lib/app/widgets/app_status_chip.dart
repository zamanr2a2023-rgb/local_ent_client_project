import 'package:flutter/material.dart';

import '../theme/radius.dart';
import '../theme/semantic/app_spacing_semantics.dart';

enum AppStatusChipVariant { neutral, info, success, warning, error }

enum AppStatusChipEmphasis { subtle, strong }

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({
    super.key,
    required this.label,
    this.variant = AppStatusChipVariant.neutral,
    this.emphasis = AppStatusChipEmphasis.subtle,
  });

  final String label;
  final AppStatusChipVariant variant;
  final AppStatusChipEmphasis emphasis;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = _colorsForVariant(colorScheme);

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

  _ChipColors _colorsForVariant(ColorScheme colorScheme) {
    switch (variant) {
      case AppStatusChipVariant.neutral:
        return _ChipColors(
          background: colorScheme.surfaceContainerHigh,
          foreground: colorScheme.onSurfaceVariant,
        );
      case AppStatusChipVariant.info:
        return _ChipColors(
          background: colorScheme.primaryContainer,
          foreground: colorScheme.onPrimaryContainer,
        );
      case AppStatusChipVariant.success:
        return _ChipColors(
          background: colorScheme.tertiaryContainer,
          foreground: colorScheme.onTertiaryContainer,
        );
      case AppStatusChipVariant.warning:
        return _ChipColors(
          background: colorScheme.secondaryContainer,
          foreground: colorScheme.onSecondaryContainer,
        );
      case AppStatusChipVariant.error:
        return _ChipColors(
          background: colorScheme.errorContainer,
          foreground: colorScheme.onErrorContainer,
        );
    }
  }
}

class _ChipColors {
  const _ChipColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}
