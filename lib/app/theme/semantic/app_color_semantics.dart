import 'package:flutter/material.dart';

import '../primitives/app_color_primitives.dart';

class AppColorSemantics {
  const AppColorSemantics._();

  static const text = AppTextColorSemantics();
  static const surface = AppSurfaceColorSemantics();
  static const border = AppBorderColorSemantics();
  static const accent = AppAccentColorSemantics();
  static const status = AppStatusColorSemantics();
  static const focus = AppFocusColorSemantics();

  static const Color scrim = AppColorPrimitives.neutralBlack;
  static const Color overlayFill = AppColorPrimitives.neutralBlack;
}

class AppTextColorSemantics {
  const AppTextColorSemantics();

  final Color primary = AppColorPrimitives.neutralInk;
  final Color secondary = AppColorPrimitives.neutralOnSurfaceVariant;
  final Color onInverse = AppColorPrimitives.neutralOnInverseSurface;
  final Color onAccent = AppColorPrimitives.neutralWhite;
}

class AppSurfaceColorSemantics {
  const AppSurfaceColorSemantics();

  final Color primary = AppColorPrimitives.neutralSurface;
  final Color dim = AppColorPrimitives.neutralSurfaceDim;
  final Color bright = AppColorPrimitives.neutralSurfaceBright;
  final Color containerLowest = AppColorPrimitives.neutralSurfaceContainerLowest;
  final Color containerLow = AppColorPrimitives.neutralSurfaceContainerLow;
  final Color container = AppColorPrimitives.neutralSurfaceContainer;
  final Color containerHigh = AppColorPrimitives.neutralSurfaceContainerHigh;
  final Color containerHighest = AppColorPrimitives.neutralSurfaceContainerHighest;
  final Color inverse = AppColorPrimitives.neutralInverseSurface;
}

class AppBorderColorSemantics {
  const AppBorderColorSemantics();

  final Color defaultBorder = AppColorPrimitives.neutralOutline;
  final Color subtle = AppColorPrimitives.neutralOutlineVariant;
}

class AppAccentColorSemantics {
  const AppAccentColorSemantics();

  final Color primary = AppColorPrimitives.bluePrimary;
  final Color onPrimary = AppColorPrimitives.neutralWhite;
  final Color primaryContainer = AppColorPrimitives.bluePrimaryContainer;
  final Color onPrimaryContainer = AppColorPrimitives.blueOnPrimaryContainer;

  final Color secondary = AppColorPrimitives.amberPrimary;
  final Color onSecondary = AppColorPrimitives.neutralWhite;
  final Color secondaryContainer = AppColorPrimitives.amberContainer;
  final Color onSecondaryContainer = AppColorPrimitives.amberOnContainer;

  final Color tertiary = AppColorPrimitives.blueTertiary;
  final Color onTertiary = AppColorPrimitives.neutralWhite;
  final Color tertiaryContainer = AppColorPrimitives.blueTertiaryContainer;
  final Color onTertiaryContainer = AppColorPrimitives.blueOnTertiaryContainer;

  final Color inversePrimary = AppColorPrimitives.blueInversePrimary;
}

class AppStatusColorSemantics {
  const AppStatusColorSemantics();

  final Color error = AppColorPrimitives.redPrimary;
  final Color onError = AppColorPrimitives.neutralWhite;
  final Color errorContainer = AppColorPrimitives.redContainer;
  final Color onErrorContainer = AppColorPrimitives.redOnContainer;
  final Color warning = AppColorPrimitives.amberPrimary;
  final Color warningContainer = AppColorPrimitives.amberContainer;
  final Color onWarningContainer = AppColorPrimitives.amberOnContainer;
}

class AppFocusColorSemantics {
  const AppFocusColorSemantics();

  final Color ring = AppColorPrimitives.bluePrimary;
  final Color fill = AppColorPrimitives.bluePrimaryContainer;
}
