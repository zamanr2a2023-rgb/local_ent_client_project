import 'package:flutter/material.dart';

import 'primitives/app_color_primitives.dart';

class AppSurfaceTokens {
  const AppSurfaceTokens({
    required this.base,
    required this.raised,
    required this.overlay,
    required this.scrim,
  });

  final Color base;
  final Color raised;
  final Color overlay;
  final Color scrim;
}

class AppColorSchemes {
  const AppColorSchemes._();

  static const AppSurfaceTokens surfaceLight = AppSurfaceTokens(
    base: AppColorPrimitives.neutralSurface,
    raised: AppColorPrimitives.neutralSurfaceContainerLow,
    overlay: AppColorPrimitives.neutralSurfaceContainerHighest,
    scrim: AppColorPrimitives.neutralScrim,
  );

  static final AppSurfaceTokens surfaceDark = surfaceLight;

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: AppColorPrimitives.bluePrimary,
    onPrimary: AppColorPrimitives.neutralWhite,
    primaryContainer: AppColorPrimitives.bluePrimaryContainer,
    onPrimaryContainer: AppColorPrimitives.blueOnPrimaryContainer,
    secondary: AppColorPrimitives.amberPrimary,
    onSecondary: AppColorPrimitives.neutralWhite,
    secondaryContainer: AppColorPrimitives.amberContainer,
    onSecondaryContainer: AppColorPrimitives.amberOnContainer,
    tertiary: AppColorPrimitives.blueTertiary,
    onTertiary: AppColorPrimitives.neutralWhite,
    tertiaryContainer: AppColorPrimitives.blueTertiaryContainer,
    onTertiaryContainer: AppColorPrimitives.blueOnTertiaryContainer,
    error: AppColorPrimitives.redPrimary,
    onError: AppColorPrimitives.neutralWhite,
    errorContainer: AppColorPrimitives.redContainer,
    onErrorContainer: AppColorPrimitives.redOnContainer,
    surface: AppColorPrimitives.neutralSurface,
    onSurface: AppColorPrimitives.neutralInk,
    onSurfaceVariant: AppColorPrimitives.neutralOnSurfaceVariant,
    surfaceDim: AppColorPrimitives.neutralSurfaceDim,
    surfaceBright: AppColorPrimitives.neutralSurfaceBright,
    surfaceContainerLowest: AppColorPrimitives.neutralSurfaceContainerLowest,
    surfaceContainerLow: AppColorPrimitives.neutralSurfaceContainerLow,
    surfaceContainer: AppColorPrimitives.neutralSurfaceContainer,
    surfaceContainerHigh: AppColorPrimitives.neutralSurfaceContainerHigh,
    surfaceContainerHighest: AppColorPrimitives.neutralSurfaceContainerHighest,
    outline: AppColorPrimitives.neutralOutline,
    outlineVariant: AppColorPrimitives.neutralOutlineVariant,
    shadow: AppColorPrimitives.neutralBlack,
    scrim: AppColorPrimitives.neutralScrim,
    inverseSurface: AppColorPrimitives.neutralInverseSurface,
    onInverseSurface: AppColorPrimitives.neutralOnInverseSurface,
    inversePrimary: AppColorPrimitives.blueInversePrimary,
    surfaceTint: AppColorPrimitives.bluePrimary,
  );

  static final ColorScheme dark = light.copyWith(
    brightness: Brightness.dark,
  );
}
