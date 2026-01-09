import 'package:flutter/material.dart';

import 'app_color_schemes.dart';
import 'elevation.dart';
import 'radius.dart';
import 'semantic/app_spacing_semantics.dart';
import 'semantic/app_typography_semantics.dart';
import 'typography.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    debugPrint('AppTheme: building light theme');

    final colorScheme = AppColorSchemes.light;
    final disabledForeground = colorScheme.onSurface.withOpacity(0.38);
    final disabledBackground = colorScheme.onSurface.withOpacity(0.12);
    final focusOverlay = colorScheme.primary.withOpacity(0.12);
    final hoverOverlay = colorScheme.primary.withOpacity(0.08);

    final textTheme = AppTypography.textTheme(
      semantics: const AppTypographySemantics(),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      focusColor: focusOverlay,
      hoverColor: hoverOverlay,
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
        contentPadding: AppSpacingSemantics.control.paddingRegular,
        constraints: BoxConstraints(
          minHeight: AppSpacingSemantics.control.minHeight,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.button,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.button,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        disabledBorder: OutlineInputBorder(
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
          padding: AppSpacingSemantics.control.paddingRegular,
          elevation: AppElevation.floating,
          shadowColor: AppElevation.shadow,
          surfaceTintColor: AppElevation.surfaceTint,
          disabledBackgroundColor: disabledBackground,
          disabledForegroundColor: disabledForeground,
          minimumSize: Size(
            0,
            AppSpacingSemantics.control.minHeight,
          ),
        ).copyWith(
          overlayColor: _buttonOverlayColor(
            focusOverlay,
            hoverOverlay,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          side: BorderSide(color: colorScheme.outline),
          textStyle: textTheme.labelLarge,
          padding: AppSpacingSemantics.control.paddingRegular,
          minimumSize: Size(
            0,
            AppSpacingSemantics.control.minHeight,
          ),
          disabledForegroundColor: disabledForeground,
        ).copyWith(
          overlayColor: _buttonOverlayColor(
            focusOverlay,
            hoverOverlay,
          ),
          side: _outlinedButtonBorder(colorScheme, disabledForeground),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: textTheme.labelLarge,
          padding: AppSpacingSemantics.control.paddingRegular,
          minimumSize: Size(
            0,
            AppSpacingSemantics.control.minHeight,
          ),
          disabledForegroundColor: disabledForeground,
        ).copyWith(
          overlayColor: _buttonOverlayColor(
            focusOverlay,
            hoverOverlay,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          padding: const EdgeInsets.all(AppSpacingSemantics.gap.compact),
          minimumSize: Size(
            AppSpacingSemantics.control.minHeight,
            AppSpacingSemantics.control.minHeight,
          ),
          disabledForegroundColor: disabledForeground,
        ).copyWith(
          overlayColor: _buttonOverlayColor(
            focusOverlay,
            hoverOverlay,
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
        checkColor: MaterialStateProperty.all(colorScheme.onPrimary),
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return disabledBackground;
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return Colors.transparent;
        }),
        side: MaterialStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return BorderSide(color: disabledForeground);
          }
          if (states.contains(WidgetState.selected)) {
            return BorderSide(color: colorScheme.primary);
          }
          return BorderSide(color: colorScheme.outline);
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return disabledForeground;
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.outline;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return disabledBackground;
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primaryContainer;
          }
          return colorScheme.outlineVariant;
        }),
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

  static MaterialStateProperty<Color?> _buttonOverlayColor(
    Color focusOverlay,
    Color hoverOverlay,
  ) {
    return MaterialStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return focusOverlay;
      }
      if (states.contains(WidgetState.hovered)) {
        return hoverOverlay;
      }
      if (states.contains(WidgetState.pressed)) {
        return focusOverlay;
      }
      return null;
    });
  }

  static MaterialStateProperty<BorderSide?> _outlinedButtonBorder(
    ColorScheme colorScheme,
    Color disabledForeground,
  ) {
    return MaterialStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return BorderSide(color: disabledForeground);
      }
      return BorderSide(color: colorScheme.outline);
    });
  }
}
