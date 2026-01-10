import 'package:flutter/material.dart';

import 'primitives/app_type_primitives.dart';
import 'semantic/app_color_semantics.dart';
import 'semantic/app_typography_semantics.dart';

class AppTypography {
  const AppTypography._();

  static TextTheme textTheme() {
    return TextTheme(
      displayLarge: AppTypographySemantics.display.large,
      displayMedium: AppTypographySemantics.display.medium,
      displaySmall: AppTypographySemantics.display.small,
      headlineLarge: AppTypographySemantics.headline.large,
      headlineMedium: AppTypographySemantics.headline.medium,
      headlineSmall: AppTypographySemantics.headline.small,
      titleLarge: AppTypographySemantics.title.large,
      titleMedium: AppTypographySemantics.title.medium,
      titleSmall: AppTypographySemantics.title.small,
      bodyLarge: AppTypographySemantics.body.large,
      bodyMedium: AppTypographySemantics.body.medium,
      bodySmall: AppTypographySemantics.body.small,
      labelLarge: AppTypographySemantics.label.large,
      labelMedium: AppTypographySemantics.label.medium,
      labelSmall: AppTypographySemantics.label.small,
    );
  }
}

extension AppFunctionalTextTheme on TextTheme {
  TextStyle get title => titleLarge ?? AppTypographySemantics.title.large;

  TextStyle get section => titleMedium ?? AppTypographySemantics.title.medium;

  TextStyle get body => bodyMedium ?? AppTypographySemantics.body.medium;

  TextStyle get label => labelMedium ?? AppTypographySemantics.label.medium;

  TextStyle get caption => bodySmall ?? AppTypographySemantics.caption.standard;
}

extension AppTextTheme on TextTheme {
  TextStyle get priceLarge => (titleLarge ?? const TextStyle()).copyWith(
        fontWeight: AppTypePrimitives.weightSemiBold,
        color: AppColorSemantics.text.primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  TextStyle get etaPrimary => (titleMedium ?? const TextStyle()).copyWith(
        fontWeight: AppTypePrimitives.weightSemiBold,
        color: AppColorSemantics.text.primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  TextStyle get distanceSecondary => (bodyMedium ?? const TextStyle()).copyWith(
        fontWeight: AppTypePrimitives.weightSemiBold,
        color: AppColorSemantics.text.primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
