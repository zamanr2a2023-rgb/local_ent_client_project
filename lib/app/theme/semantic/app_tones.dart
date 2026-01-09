import 'package:flutter/material.dart';

import 'app_color_semantics.dart';

enum Tone { neutral, info, success, warning, error }

class AppToneColors {
  const AppToneColors({
    required this.background,
    required this.foreground,
    required this.accent,
  });

  final Color background;
  final Color foreground;
  final Color accent;
}

extension ToneX on Tone {
  AppToneColors colors() {
    switch (this) {
      case Tone.neutral:
        return AppToneColors(
          background: AppColorSemantics.surface.containerHigh,
          foreground: AppColorSemantics.text.secondary,
          accent: AppColorSemantics.accent.primary,
        );
      case Tone.info:
        return AppToneColors(
          background: AppColorSemantics.accent.primaryContainer,
          foreground: AppColorSemantics.accent.onPrimaryContainer,
          accent: AppColorSemantics.accent.primary,
        );
      case Tone.success:
        return AppToneColors(
          background: AppColorSemantics.accent.tertiaryContainer,
          foreground: AppColorSemantics.accent.onTertiaryContainer,
          accent: AppColorSemantics.accent.tertiary,
        );
      case Tone.warning:
        return AppToneColors(
          background: AppColorSemantics.status.warningContainer,
          foreground: AppColorSemantics.status.onWarningContainer,
          accent: AppColorSemantics.status.warning,
        );
      case Tone.error:
        return AppToneColors(
          background: AppColorSemantics.status.errorContainer,
          foreground: AppColorSemantics.status.onErrorContainer,
          accent: AppColorSemantics.status.error,
        );
    }
  }
}
