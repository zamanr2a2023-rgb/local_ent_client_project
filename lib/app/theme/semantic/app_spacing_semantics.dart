import 'package:flutter/material.dart';

import '../primitives/app_size_primitives.dart';
import '../primitives/app_spacing_primitives.dart';

class AppSpacingSemantics {
  const AppSpacingSemantics._();

  static const inset = AppInsetSpacingSemantics();
  static const gap = AppGapSpacingSemantics();
  static const control = AppControlSpacingSemantics();

  static const double insetPage = AppSpacingPrimitives.xl;
  static const double insetCard = AppSpacingPrimitives.lg;
  static const double insetSheet = AppSpacingPrimitives.lg;

  static const double gapCompact = AppSpacingPrimitives.xs;
  static const double gapInline = AppSpacingPrimitives.sm;
  static const double gapStack = AppSpacingPrimitives.md;
  static const double gapSection = AppSpacingPrimitives.lg;

  static const double controlMinHeight = AppSizePrimitives.tapTargetHeight;
  static const double controlInlineGap = AppSpacingPrimitives.sm;
  static const EdgeInsets controlPaddingCompact = EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.sm,
    horizontal: AppSpacingPrimitives.md,
  );
  static const EdgeInsets controlPaddingRegular = EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.md,
    horizontal: AppSpacingPrimitives.lg,
  );
  static const EdgeInsets controlPaddingSpacious = EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.lg,
    horizontal: AppSpacingPrimitives.xl,
  );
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
  final EdgeInsets paddingCompact = const EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.sm,
    horizontal: AppSpacingPrimitives.md,
  );
  final EdgeInsets paddingRegular = const EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.md,
    horizontal: AppSpacingPrimitives.lg,
  );
  final EdgeInsets paddingSpacious = const EdgeInsets.symmetric(
    vertical: AppSpacingPrimitives.lg,
    horizontal: AppSpacingPrimitives.xl,
  );
}
