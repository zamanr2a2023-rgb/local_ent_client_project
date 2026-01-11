import 'package:flutter/widgets.dart';
import 'package:local_transport/app/theme/primitives/app_spacing_primitives.dart';

/// Density modes for UI elements.
///
/// Controls spacing, padding, and sizing to optimize for different contexts:
/// - **Compact**: Maximum information density for desktop productivity
/// - **Comfortable**: Balanced spacing for general use (mobile default)
/// - **Spacious**: Extra breathing room for accessibility/readability
enum DensityMode { compact, comfortable, spacious }

/// Semantic spacing values that adapt based on density mode.
///
/// Provides density-aware spacing for forms, tables, lists, and cards.
/// Use these instead of hard-coded primitives when building admin UI.
///
/// Example:
/// ```dart
/// SizedBox(height: AppDensitySemantics.fieldGap(context.recommendedDensity))
/// ```
class AppDensitySemantics {
  AppDensitySemantics._();

  /// Vertical spacing between form fields.
  ///
  /// - Compact: 4px (tight field stacking for desktop forms)
  /// - Comfortable: 8px (current mobile default)
  /// - Spacious: 12px (extra space for accessibility)
  static double fieldGap(DensityMode mode) => switch (mode) {
    DensityMode.compact => AppSpacingPrimitives.xs,
    DensityMode.comfortable => AppSpacingPrimitives.sm,
    DensityMode.spacious => AppSpacingPrimitives.md,
  };

  /// Vertical spacing between table rows or list items.
  ///
  /// - Compact: 8px (dense tables for data scanning)
  /// - Comfortable: 12px (current mobile default)
  /// - Spacious: 16px (generous spacing for touch targets)
  static double rowGap(DensityMode mode) => switch (mode) {
    DensityMode.compact => AppSpacingPrimitives.sm,
    DensityMode.comfortable => AppSpacingPrimitives.md,
    DensityMode.spacious => AppSpacingPrimitives.lg,
  };

  /// Spacing between list items (when using ListView.separated).
  ///
  /// Same as rowGap but returns a SizedBox for convenience.
  static Widget listSeparator(DensityMode mode) =>
      SizedBox(height: rowGap(mode));

  /// Internal padding for cards and containers.
  ///
  /// - Compact: 12px (tight cards for desktop)
  /// - Comfortable: 16px (current mobile default)
  /// - Spacious: 24px (generous padding for readability)
  static EdgeInsets cardPadding(DensityMode mode) =>
      EdgeInsets.all(switch (mode) {
        DensityMode.compact => AppSpacingPrimitives.md,
        DensityMode.comfortable => AppSpacingPrimitives.lg,
        DensityMode.spacious => AppSpacingPrimitives.xl,
      });

  /// Padding around scrollable content (lists, grids, etc.).
  ///
  /// - Compact: 16px (maintains focus on content)
  /// - Comfortable: 24px (current mobile default)
  /// - Spacious: 32px (maximum breathing room)
  static EdgeInsets contentPadding(DensityMode mode) =>
      EdgeInsets.all(switch (mode) {
        DensityMode.compact => AppSpacingPrimitives.lg,
        DensityMode.comfortable => AppSpacingPrimitives.xl,
        DensityMode.spacious => AppSpacingPrimitives.xxl,
      });

  /// Horizontal padding for inline elements (buttons, chips, tags).
  ///
  /// - Compact: 8px
  /// - Comfortable: 12px
  /// - Spacious: 16px
  static EdgeInsets inlinePadding(DensityMode mode) => EdgeInsets.symmetric(
    horizontal: switch (mode) {
      DensityMode.compact => AppSpacingPrimitives.sm,
      DensityMode.comfortable => AppSpacingPrimitives.md,
      DensityMode.spacious => AppSpacingPrimitives.lg,
    },
    vertical: AppSpacingPrimitives.xs,
  );

  /// Section spacing between major UI groups.
  ///
  /// - Compact: 16px
  /// - Comfortable: 24px (current default)
  /// - Spacious: 32px
  static double sectionGap(DensityMode mode) => switch (mode) {
    DensityMode.compact => AppSpacingPrimitives.lg,
    DensityMode.comfortable => AppSpacingPrimitives.xl,
    DensityMode.spacious => AppSpacingPrimitives.xxl,
  };
}
