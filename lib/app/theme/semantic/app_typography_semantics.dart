import 'package:flutter/material.dart';

import '../primitives/app_type_primitives.dart';
import 'app_color_semantics.dart';

class AppTypographySemantics {
  const AppTypographySemantics._();

  static const display = AppDisplayTypographySemantics();
  static const headline = AppHeadlineTypographySemantics();
  static const title = AppTitleTypographySemantics();
  static const body = AppBodyTypographySemantics();
  static const bodyStrong = AppBodyStrongTypographySemantics();
  static const caption = AppCaptionTypographySemantics();
  static const label = AppLabelTypographySemantics();
}

class AppDisplayTypographySemantics {
  const AppDisplayTypographySemantics();

  TextStyle get large => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.displayLargeSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.displayLargeHeight,
        letterSpacing: AppTypePrimitives.displayLargeLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get medium => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.displayMediumSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.displayMediumHeight,
        letterSpacing: AppTypePrimitives.displayMediumLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get small => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.displaySmallSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.displaySmallHeight,
        letterSpacing: AppTypePrimitives.displaySmallLetterSpacing,
        color: AppColorSemantics.text.primary,
      );
}

class AppHeadlineTypographySemantics {
  const AppHeadlineTypographySemantics();

  TextStyle get large => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.headlineLargeSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.headlineLargeHeight,
        letterSpacing: AppTypePrimitives.headlineLargeLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get medium => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.headlineMediumSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.headlineMediumHeight,
        letterSpacing: AppTypePrimitives.headlineMediumLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get small => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.headlineSmallSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.headlineSmallHeight,
        letterSpacing: AppTypePrimitives.headlineSmallLetterSpacing,
        color: AppColorSemantics.text.primary,
      );
}

class AppTitleTypographySemantics {
  const AppTitleTypographySemantics();

  TextStyle get large => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.titleLargeSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.titleLargeHeight,
        letterSpacing: AppTypePrimitives.titleLargeLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get medium => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.titleMediumSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.titleMediumHeight,
        letterSpacing: AppTypePrimitives.titleMediumLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get small => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.titleSmallSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.titleSmallHeight,
        letterSpacing: AppTypePrimitives.titleSmallLetterSpacing,
        color: AppColorSemantics.text.primary,
      );
}

class AppBodyTypographySemantics {
  const AppBodyTypographySemantics();

  TextStyle get large => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodyLargeSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.bodyLargeHeight,
        letterSpacing: AppTypePrimitives.bodyLargeLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get medium => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodyMediumSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.bodyMediumHeight,
        letterSpacing: AppTypePrimitives.bodyMediumLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get small => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodySmallSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.bodySmallHeight,
        letterSpacing: AppTypePrimitives.bodySmallLetterSpacing,
        color: AppColorSemantics.text.primary,
      );
}

class AppBodyStrongTypographySemantics {
  const AppBodyStrongTypographySemantics();

  TextStyle get large => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodyLargeSize,
        fontWeight: AppTypePrimitives.weightSemiBold,
        height: AppTypePrimitives.bodyLargeHeight,
        letterSpacing: AppTypePrimitives.bodyLargeLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get medium => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodyMediumSize,
        fontWeight: AppTypePrimitives.weightSemiBold,
        height: AppTypePrimitives.bodyMediumHeight,
        letterSpacing: AppTypePrimitives.bodyMediumLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get small => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodySmallSize,
        fontWeight: AppTypePrimitives.weightSemiBold,
        height: AppTypePrimitives.bodySmallHeight,
        letterSpacing: AppTypePrimitives.bodySmallLetterSpacing,
        color: AppColorSemantics.text.primary,
      );
}

class AppCaptionTypographySemantics {
  const AppCaptionTypographySemantics();

  TextStyle get standard => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.bodySmallSize,
        fontWeight: AppTypePrimitives.weightRegular,
        height: AppTypePrimitives.bodySmallHeight,
        letterSpacing: AppTypePrimitives.bodySmallLetterSpacing,
        color: AppColorSemantics.text.secondary,
      );
}

class AppLabelTypographySemantics {
  const AppLabelTypographySemantics();

  TextStyle get large => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.labelLargeSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.labelLargeHeight,
        letterSpacing: AppTypePrimitives.labelLargeLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get medium => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.labelMediumSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.labelMediumHeight,
        letterSpacing: AppTypePrimitives.labelMediumLetterSpacing,
        color: AppColorSemantics.text.primary,
      );

  TextStyle get small => TextStyle(
        fontFamily: AppTypePrimitives.baseFontFamily,
        fontSize: AppTypePrimitives.labelSmallSize,
        fontWeight: AppTypePrimitives.weightMedium,
        height: AppTypePrimitives.labelSmallHeight,
        letterSpacing: AppTypePrimitives.labelSmallLetterSpacing,
        color: AppColorSemantics.text.primary,
      );
}
