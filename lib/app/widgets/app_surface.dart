import 'package:flutter/material.dart';

import '../theme/elevation.dart';
import '../theme/radius.dart';
import '../theme/semantic/app_color_semantics.dart';

enum AppSurfaceVariant {
  primary,
  dim,
  bright,
  containerLowest,
  containerLow,
  container,
  containerHigh,
  containerHighest,
  inverse,
}

enum AppSurfaceBorder { none, subtle, defaultBorder }

enum AppSurfaceElevation { none, card, sheet, floating, overlay }

enum AppSurfaceRadius { chip, button, card, sheet }

class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.variant = AppSurfaceVariant.primary,
    this.border = AppSurfaceBorder.none,
    this.elevation = AppSurfaceElevation.none,
    this.radius = AppSurfaceRadius.card,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final AppSurfaceVariant variant;
  final AppSurfaceBorder border;
  final AppSurfaceElevation elevation;
  final AppSurfaceRadius radius;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    assert(() {
      debugPrint(
        'AppSurface: variant=${variant.name} elevation=${elevation.name} border=${border.name}',
      );
      return true;
    }());

    return Material(
      color: _resolveColor(variant),
      elevation: _resolveElevation(elevation),
      shadowColor: AppElevation.shadow,
      surfaceTintColor: AppElevation.surfaceTint,
      shape: RoundedRectangleBorder(
        borderRadius: _resolveRadius(radius),
        side: border == AppSurfaceBorder.none
            ? BorderSide.none
            : BorderSide(color: _resolveBorderColor(border)),
      ),
      clipBehavior: clipBehavior,
      child: child,
    );
  }

  Color _resolveColor(AppSurfaceVariant variant) {
    switch (variant) {
      case AppSurfaceVariant.primary:
        return AppColorSemantics.surface.primary;
      case AppSurfaceVariant.dim:
        return AppColorSemantics.surface.dim;
      case AppSurfaceVariant.bright:
        return AppColorSemantics.surface.bright;
      case AppSurfaceVariant.containerLowest:
        return AppColorSemantics.surface.containerLowest;
      case AppSurfaceVariant.containerLow:
        return AppColorSemantics.surface.containerLow;
      case AppSurfaceVariant.container:
        return AppColorSemantics.surface.container;
      case AppSurfaceVariant.containerHigh:
        return AppColorSemantics.surface.containerHigh;
      case AppSurfaceVariant.containerHighest:
        return AppColorSemantics.surface.containerHighest;
      case AppSurfaceVariant.inverse:
        return AppColorSemantics.surface.inverse;
    }
  }

  Color _resolveBorderColor(AppSurfaceBorder border) {
    switch (border) {
      case AppSurfaceBorder.subtle:
        return AppColorSemantics.border.subtle;
      case AppSurfaceBorder.defaultBorder:
        return AppColorSemantics.border.defaultBorder;
      case AppSurfaceBorder.none:
        return AppColorSemantics.border.subtle;
    }
  }

  double _resolveElevation(AppSurfaceElevation elevation) {
    switch (elevation) {
      case AppSurfaceElevation.none:
        return AppElevation.none;
      case AppSurfaceElevation.card:
        return AppElevation.card;
      case AppSurfaceElevation.sheet:
        return AppElevation.sheet;
      case AppSurfaceElevation.floating:
        return AppElevation.floating;
      case AppSurfaceElevation.overlay:
        return AppElevation.overlay;
    }
  }

  BorderRadius _resolveRadius(AppSurfaceRadius radius) {
    switch (radius) {
      case AppSurfaceRadius.chip:
        return AppRadius.chip;
      case AppSurfaceRadius.button:
        return AppRadius.button;
      case AppSurfaceRadius.card:
        return AppRadius.card;
      case AppSurfaceRadius.sheet:
        return AppRadius.sheet;
    }
  }
}
