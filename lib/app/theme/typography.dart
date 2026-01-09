import 'package:flutter/material.dart';

import 'colors.dart';
import 'primitives/app_type_primitives.dart';

class AppTypography {
  const AppTypography._();

  static TextTheme textTheme() {
    const baseColor = AppColors.onSurface;

    return const TextTheme(
      displayLarge: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.displayLargeSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.displayLargeHeight,
        letterSpacing: AppTypePrimitives.displayLargeLetterSpacing,
        color: baseColor,
      ),
      displayMedium: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.displayMediumSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.displayMediumHeight,
        letterSpacing: AppTypePrimitives.displayMediumLetterSpacing,
        color: baseColor,
      ),
      displaySmall: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.displaySmallSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.displaySmallHeight,
        letterSpacing: AppTypePrimitives.displaySmallLetterSpacing,
        color: baseColor,
      ),
      headlineLarge: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.headlineLargeSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.headlineLargeHeight,
        letterSpacing: AppTypePrimitives.headlineLargeLetterSpacing,
        color: baseColor,
      ),
      headlineMedium: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.headlineMediumSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.headlineMediumHeight,
        letterSpacing: AppTypePrimitives.headlineMediumLetterSpacing,
        color: baseColor,
      ),
      headlineSmall: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.headlineSmallSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.headlineSmallHeight,
        letterSpacing: AppTypePrimitives.headlineSmallLetterSpacing,
        color: baseColor,
      ),
      titleLarge: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.titleLargeSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.titleLargeHeight,
        letterSpacing: AppTypePrimitives.titleLargeLetterSpacing,
        color: baseColor,
      ),
      titleMedium: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.titleMediumSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.titleMediumHeight,
        letterSpacing: AppTypePrimitives.titleMediumLetterSpacing,
        color: baseColor,
      ),
      titleSmall: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.titleSmallSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.titleSmallHeight,
        letterSpacing: AppTypePrimitives.titleSmallLetterSpacing,
        color: baseColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodyLargeSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.bodyLargeHeight,
        letterSpacing: AppTypePrimitives.bodyLargeLetterSpacing,
        color: baseColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodyMediumSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.bodyMediumHeight,
        letterSpacing: AppTypePrimitives.bodyMediumLetterSpacing,
        color: baseColor,
      ),
      bodySmall: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodySmallSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.bodySmallHeight,
        letterSpacing: AppTypePrimitives.bodySmallLetterSpacing,
        color: baseColor,
      ),
      labelLarge: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.labelLargeSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.labelLargeHeight,
        letterSpacing: AppTypePrimitives.labelLargeLetterSpacing,
        color: baseColor,
      ),
      labelMedium: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.labelMediumSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.labelMediumHeight,
        letterSpacing: AppTypePrimitives.labelMediumLetterSpacing,
        color: baseColor,
      ),
      labelSmall: TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.labelSmallSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.labelSmallHeight,
        letterSpacing: AppTypePrimitives.labelSmallLetterSpacing,
        color: baseColor,
      ),
    );
  }
}

extension AppTextTheme on TextTheme {
  TextStyle get priceLarge => (titleLarge ?? const TextStyle()).copyWith(
        fontWeight: AppTypePrimitives.weightSemiBold,
        color: AppColors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  TextStyle get etaPrimary => (titleMedium ?? const TextStyle()).copyWith(
        fontWeight: AppTypePrimitives.weightSemiBold,
        color: AppColors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  TextStyle get distanceSecondary => (bodyMedium ?? const TextStyle()).copyWith(
        fontWeight: AppTypePrimitives.weightSemiBold,
        color: AppColors.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
