import 'package:flutter/material.dart';

import '../theme/semantic/app_color_semantics.dart';
import '../theme/semantic/app_typography_semantics.dart';

enum AppTextStyle {
  displayLarge,
  displayMedium,
  displaySmall,
  headlineLarge,
  headlineMedium,
  headlineSmall,
  titleLarge,
  titleMedium,
  titleSmall,
  bodyLarge,
  bodyMedium,
  bodySmall,
  bodyStrongLarge,
  bodyStrongMedium,
  bodyStrongSmall,
  caption,
  labelLarge,
  labelMedium,
  labelSmall,
}

enum AppTextTone { primary, secondary, onInverse, onAccent }

class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    super.key,
    this.style = AppTextStyle.bodyMedium,
    this.tone = AppTextTone.primary,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  });

  final String text;
  final AppTextStyle style;
  final AppTextTone tone;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = _resolveStyle(style).copyWith(
      color: _resolveToneColor(tone),
    );

    assert(() {
      debugPrint('AppText: style=${style.name} tone=${tone.name}');
      return true;
    }());

    return Text(
      text,
      style: resolvedStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }

  TextStyle _resolveStyle(AppTextStyle style) {
    switch (style) {
      case AppTextStyle.displayLarge:
        return AppTypographySemantics.display.large;
      case AppTextStyle.displayMedium:
        return AppTypographySemantics.display.medium;
      case AppTextStyle.displaySmall:
        return AppTypographySemantics.display.small;
      case AppTextStyle.headlineLarge:
        return AppTypographySemantics.headline.large;
      case AppTextStyle.headlineMedium:
        return AppTypographySemantics.headline.medium;
      case AppTextStyle.headlineSmall:
        return AppTypographySemantics.headline.small;
      case AppTextStyle.titleLarge:
        return AppTypographySemantics.title.large;
      case AppTextStyle.titleMedium:
        return AppTypographySemantics.title.medium;
      case AppTextStyle.titleSmall:
        return AppTypographySemantics.title.small;
      case AppTextStyle.bodyLarge:
        return AppTypographySemantics.body.large;
      case AppTextStyle.bodyMedium:
        return AppTypographySemantics.body.medium;
      case AppTextStyle.bodySmall:
        return AppTypographySemantics.body.small;
      case AppTextStyle.bodyStrongLarge:
        return AppTypographySemantics.bodyStrong.large;
      case AppTextStyle.bodyStrongMedium:
        return AppTypographySemantics.bodyStrong.medium;
      case AppTextStyle.bodyStrongSmall:
        return AppTypographySemantics.bodyStrong.small;
      case AppTextStyle.caption:
        return AppTypographySemantics.caption.standard;
      case AppTextStyle.labelLarge:
        return AppTypographySemantics.label.large;
      case AppTextStyle.labelMedium:
        return AppTypographySemantics.label.medium;
      case AppTextStyle.labelSmall:
        return AppTypographySemantics.label.small;
    }
  }

  Color _resolveToneColor(AppTextTone tone) {
    switch (tone) {
      case AppTextTone.primary:
        return AppColorSemantics.text.primary;
      case AppTextTone.secondary:
        return AppColorSemantics.text.secondary;
      case AppTextTone.onInverse:
        return AppColorSemantics.text.onInverse;
      case AppTextTone.onAccent:
        return AppColorSemantics.text.onAccent;
    }
  }
}
