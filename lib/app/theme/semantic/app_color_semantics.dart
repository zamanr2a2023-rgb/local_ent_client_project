import 'package:flutter/material.dart';

import '../app_color_schemes.dart';

class AppColorSemantics {
  const AppColorSemantics._();

  static final AppColorSemanticPalette light =
      AppColorSemanticPalette.fromScheme(
    AppColorSchemes.light,
    AppColorSchemes.surfaceLight,
  );

  static final AppColorSemanticPalette dark =
      AppColorSemanticPalette.fromScheme(
    AppColorSchemes.dark,
    AppColorSchemes.surfaceDark,
  );

  static AppTextColorSemantics get text => light.text;
  static AppSurfaceColorSemantics get surface => light.surface;
  static AppBorderColorSemantics get border => light.border;
  static AppAccentColorSemantics get accent => light.accent;
  static AppStatusColorSemantics get status => light.status;
  static AppFocusColorSemantics get focus => light.focus;
  static Color get scrim => light.scrim;
  static Color get overlayFill => light.overlayFill;
}

class AppColorSemanticPalette {
  AppColorSemanticPalette({
    required this.text,
    required this.surface,
    required this.border,
    required this.accent,
    required this.status,
    required this.focus,
    required this.scrim,
    required this.overlayFill,
  });

  factory AppColorSemanticPalette.fromScheme(
    ColorScheme scheme,
    AppSurfaceTokens surfaceTokens,
  ) {
    return AppColorSemanticPalette(
      text: AppTextColorSemantics.fromScheme(scheme),
      surface: AppSurfaceColorSemantics.fromScheme(scheme, surfaceTokens),
      border: AppBorderColorSemantics.fromScheme(scheme),
      accent: AppAccentColorSemantics.fromScheme(scheme),
      status: AppStatusColorSemantics.fromScheme(scheme),
      focus: AppFocusColorSemantics.fromScheme(scheme),
      scrim: surfaceTokens.scrim,
      overlayFill: surfaceTokens.scrim,
    );
  }

  final AppTextColorSemantics text;
  final AppSurfaceColorSemantics surface;
  final AppBorderColorSemantics border;
  final AppAccentColorSemantics accent;
  final AppStatusColorSemantics status;
  final AppFocusColorSemantics focus;
  final Color scrim;
  final Color overlayFill;
}

class AppTextColorSemantics {
  const AppTextColorSemantics({
    required this.primary,
    required this.secondary,
    required this.onInverse,
    required this.onAccent,
  });

  factory AppTextColorSemantics.fromScheme(ColorScheme scheme) {
    return AppTextColorSemantics(
      primary: scheme.onSurface,
      secondary: scheme.onSurfaceVariant,
      onInverse: scheme.onInverseSurface,
      onAccent: scheme.onPrimary,
    );
  }

  final Color primary;
  final Color secondary;
  final Color onInverse;
  final Color onAccent;
}

class AppSurfaceColorSemantics {
  const AppSurfaceColorSemantics({
    required this.base,
    required this.raised,
    required this.overlay,
    required this.scrim,
    required this.primary,
    required this.dim,
    required this.bright,
    required this.containerLowest,
    required this.containerLow,
    required this.container,
    required this.containerHigh,
    required this.containerHighest,
    required this.inverse,
  });

  factory AppSurfaceColorSemantics.fromScheme(
    ColorScheme scheme,
    AppSurfaceTokens surfaceTokens,
  ) {
    return AppSurfaceColorSemantics(
      base: surfaceTokens.base,
      raised: surfaceTokens.raised,
      overlay: surfaceTokens.overlay,
      scrim: surfaceTokens.scrim,
      primary: scheme.surface,
      dim: scheme.surfaceDim,
      bright: scheme.surfaceBright,
      containerLowest: scheme.surfaceContainerLowest,
      containerLow: scheme.surfaceContainerLow,
      container: scheme.surfaceContainer,
      containerHigh: scheme.surfaceContainerHigh,
      containerHighest: scheme.surfaceContainerHighest,
      inverse: scheme.inverseSurface,
    );
  }

  final Color base;
  final Color raised;
  final Color overlay;
  final Color scrim;
  final Color primary;
  final Color dim;
  final Color bright;
  final Color containerLowest;
  final Color containerLow;
  final Color container;
  final Color containerHigh;
  final Color containerHighest;
  final Color inverse;
}

class AppBorderColorSemantics {
  const AppBorderColorSemantics({
    required this.defaultBorder,
    required this.subtle,
  });

  factory AppBorderColorSemantics.fromScheme(ColorScheme scheme) {
    return AppBorderColorSemantics(
      defaultBorder: scheme.outline,
      subtle: scheme.outlineVariant,
    );
  }

  final Color defaultBorder;
  final Color subtle;
}

class AppAccentColorSemantics {
  const AppAccentColorSemantics({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.inversePrimary,
  });

  factory AppAccentColorSemantics.fromScheme(ColorScheme scheme) {
    return AppAccentColorSemantics(
      primary: scheme.primary,
      onPrimary: scheme.onPrimary,
      primaryContainer: scheme.primaryContainer,
      onPrimaryContainer: scheme.onPrimaryContainer,
      secondary: scheme.secondary,
      onSecondary: scheme.onSecondary,
      secondaryContainer: scheme.secondaryContainer,
      onSecondaryContainer: scheme.onSecondaryContainer,
      tertiary: scheme.tertiary,
      onTertiary: scheme.onTertiary,
      tertiaryContainer: scheme.tertiaryContainer,
      onTertiaryContainer: scheme.onTertiaryContainer,
      inversePrimary: scheme.inversePrimary,
    );
  }

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color inversePrimary;
}

class AppStatusColorSemantics {
  const AppStatusColorSemantics({
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  factory AppStatusColorSemantics.fromScheme(ColorScheme scheme) {
    return AppStatusColorSemantics(
      error: scheme.error,
      onError: scheme.onError,
      errorContainer: scheme.errorContainer,
      onErrorContainer: scheme.onErrorContainer,
      warning: scheme.secondary,
      warningContainer: scheme.secondaryContainer,
      onWarningContainer: scheme.onSecondaryContainer,
    );
  }

  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
}

class AppFocusColorSemantics {
  const AppFocusColorSemantics({
    required this.ring,
    required this.fill,
  });

  factory AppFocusColorSemantics.fromScheme(ColorScheme scheme) {
    return AppFocusColorSemantics(
      ring: scheme.primary,
      fill: scheme.primaryContainer,
    );
  }

  final Color ring;
  final Color fill;
}
