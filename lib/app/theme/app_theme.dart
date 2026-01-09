import 'package:flutter/material.dart';

import 'elevation.dart';
import 'radius.dart';
import 'semantic/app_color_semantics.dart';
import 'semantic/app_spacing_semantics.dart';
import 'semantic/app_typography_semantics.dart';
import 'typography.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    debugPrint('AppTheme: building light theme');

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColorSemantics.accent.primary,
      onPrimary: AppColorSemantics.accent.onPrimary,
      primaryContainer: AppColorSemantics.accent.primaryContainer,
      onPrimaryContainer: AppColorSemantics.accent.onPrimaryContainer,
      secondary: AppColorSemantics.accent.secondary,
      onSecondary: AppColorSemantics.accent.onSecondary,
      secondaryContainer: AppColorSemantics.accent.secondaryContainer,
      onSecondaryContainer: AppColorSemantics.accent.onSecondaryContainer,
      tertiary: AppColorSemantics.accent.tertiary,
      onTertiary: AppColorSemantics.accent.onTertiary,
      tertiaryContainer: AppColorSemantics.accent.tertiaryContainer,
      onTertiaryContainer: AppColorSemantics.accent.onTertiaryContainer,
      error: AppColorSemantics.status.error,
      onError: AppColorSemantics.status.onError,
      errorContainer: AppColorSemantics.status.errorContainer,
      onErrorContainer: AppColorSemantics.status.onErrorContainer,
      surface: AppColorSemantics.surface.primary,
      onSurface: AppColorSemantics.text.primary,
      onSurfaceVariant: AppColorSemantics.text.secondary,
      surfaceDim: AppColorSemantics.surface.dim,
      surfaceBright: AppColorSemantics.surface.bright,
      surfaceContainerLowest: AppColorSemantics.surface.containerLowest,
      surfaceContainerLow: AppColorSemantics.surface.containerLow,
      surfaceContainer: AppColorSemantics.surface.container,
      surfaceContainerHigh: AppColorSemantics.surface.containerHigh,
      surfaceContainerHighest: AppColorSemantics.surface.containerHighest,
      outline: AppColorSemantics.border.defaultBorder,
      outlineVariant: AppColorSemantics.border.subtle,
      shadow: AppColorSemantics.scrim,
      scrim: AppColorSemantics.scrim,
      inverseSurface: AppColorSemantics.surface.inverse,
      onInverseSurface: AppColorSemantics.text.onInverse,
      inversePrimary: AppColorSemantics.accent.inversePrimary,
      surfaceTint: AppColorSemantics.accent.primary,
    );

    final textTheme = AppTypography.textTheme(
      semantics: const AppTypographySemantics(),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: AppElevation.card,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
        shadowColor: AppElevation.shadow,
        surfaceTintColor: AppElevation.surfaceTint,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surface,
        selectedColor: colorScheme.surfaceContainerHigh,
        disabledColor: colorScheme.surfaceContainerLow,
        padding: AppSpacingSemantics.control.paddingCompact,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.chip),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        brightness: Brightness.light,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: AppRadius.button,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.button,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.button,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.button,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.button,
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          textStyle: textTheme.labelLarge,
          elevation: AppElevation.floating,
          shadowColor: AppElevation.shadow,
          surfaceTintColor: AppElevation.surfaceTint,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          side: BorderSide(color: colorScheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        actionTextColor: colorScheme.inversePrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: AppElevation.surfaceTint,
        elevation: AppElevation.sheet,
        shadowColor: AppElevation.shadow,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      ),
    );
  }
}
