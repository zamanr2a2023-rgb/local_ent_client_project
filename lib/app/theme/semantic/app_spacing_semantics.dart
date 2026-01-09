import 'package:flutter/material.dart';

import '../primitives/app_size_primitives.dart';
import '../primitives/app_spacing_primitives.dart';

class AppSpacingSemantics {
  const AppSpacingSemantics._();

  static const inset = AppInsetSpacingSemantics();
  static const gap = AppGapSpacingSemantics();
  static const control = AppControlSpacingSemantics();
}

class AppInsetSpacingSemantics {
  const AppInsetSpacingSemantics();

  final double page = AppSpacingPrimitives.xl;
  final double card = AppSpacingPrimitives.lg;
  final double sheet = AppSpacingPrimitives.lg;
}

class AppGapSpacingSemantics {
  const AppGapSpacingSemantics();

  final double compact = AppSpacingPrimitives.xs;
  final double inline = AppSpacingPrimitives.sm;
  final double stack = AppSpacingPrimitives.md;
  final double section = AppSpacingPrimitives.lg;
}

class AppControlSpacingSemantics {
  const AppControlSpacingSemantics();

  final double minHeight = AppSizePrimitives.tapTargetHeight;
  final double inlineGap = AppSpacingPrimitives.sm;
  final EdgeInsets paddingCompact = EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.sm,
    horizontal: AppSpacingPrimitives.md,
  );
  final EdgeInsets paddingRegular = EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.md,
    horizontal: AppSpacingPrimitives.lg,
  );
  final EdgeInsets paddingSpacious = EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.lg,
    horizontal: AppSpacingPrimitives.xl,
  );
}
