import 'package:flutter/material.dart';

import 'primitives/app_type_primitives.dart';
import 'semantic/app_color_semantics.dart';
import 'semantic/app_typography_semantics.dart';

class AppTypography {
  const AppTypography._();

  static TextTheme textTheme({
    AppTypographySemantics semantics = const AppTypographySemantics(),
  }) {
    return TextTheme(
      displayLarge: semantics.display.large,
      displayMedium: semantics.display.medium,
      displaySmall: semantics.display.small,
      headlineLarge: semantics.headline.large,
      headlineMedium: semantics.headline.medium,
      headlineSmall: semantics.headline.small,
      titleLarge: semantics.title.large,
      titleMedium: semantics.title.medium,
      titleSmall: semantics.title.small,
      bodyLarge: semantics.body.large,
      bodyMedium: semantics.body.medium,
      bodySmall: semantics.body.small,
      labelLarge: semantics.label.large,
      labelMedium: semantics.label.medium,
      labelSmall: semantics.label.small,
    );
  }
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
