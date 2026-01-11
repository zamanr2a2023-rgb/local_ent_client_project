import 'package:flutter/widgets.dart';
import 'package:local_transport/app/theme/semantic/app_density_semantics.dart';

/// Responsive breakpoint constants following mobile-first approach.
///
/// These values define where the UI should adapt to different screen sizes.
/// Aligned with common device widths and design system best practices.
class AppBreakpoints {
  AppBreakpoints._();

  /// Mobile devices (phones in portrait)
  static const double mobile = 0;

  /// Tablet devices (large phones in landscape, small tablets)
  static const double tablet = 600;

  /// Desktop/laptop screens (tablets in landscape, small desktops)
  static const double desktop = 900;

  /// Wide desktop screens (large monitors)
  static const double wide = 1200;
}

/// Screen size classifications based on viewport width.
enum ScreenSize { mobile, tablet, desktop, wide }

/// Extension on [BuildContext] providing responsive utilities.
///
/// Enables clean, readable responsive logic throughout the app:
/// ```dart
/// if (context.isDesktop) {
///   // Desktop layout
/// } else {
///   // Mobile layout
/// }
/// ```
extension ResponsiveContext on BuildContext {
  /// Current viewport width in logical pixels.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Current viewport height in logical pixels.
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Classified screen size based on viewport width and breakpoints.
  ScreenSize get screenSize {
    final width = screenWidth;
    if (width >= AppBreakpoints.wide) return ScreenSize.wide;
    if (width >= AppBreakpoints.desktop) return ScreenSize.desktop;
    if (width >= AppBreakpoints.tablet) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  /// Whether current viewport is mobile-sized.
  bool get isMobile => screenSize == ScreenSize.mobile;

  /// Whether current viewport is tablet-sized.
  bool get isTablet => screenSize == ScreenSize.tablet;

  /// Whether current viewport is desktop-sized or larger.
  bool get isDesktop =>
      screenSize == ScreenSize.desktop || screenSize == ScreenSize.wide;

  /// Whether current viewport is wide desktop-sized.
  bool get isWide => screenSize == ScreenSize.wide;

  /// Recommended density mode for current screen size.
  ///
  /// - Mobile: comfortable (touch-friendly spacing)
  /// - Tablet: comfortable (transitional size)
  /// - Desktop: compact (information density for productivity)
  /// - Wide: compact (maximize screen real estate)
  DensityMode get recommendedDensity =>
      isDesktop ? DensityMode.compact : DensityMode.comfortable;

  /// Returns different values based on current screen size.
  ///
  /// Example:
  /// ```dart
  /// final columns = context.responsive(
  ///   mobile: 1,
  ///   tablet: 2,
  ///   desktop: 3,
  ///   wide: 4,
  /// );
  /// ```
  T responsive<T>({required T mobile, T? tablet, T? desktop, T? wide}) {
    return switch (screenSize) {
      ScreenSize.wide => wide ?? desktop ?? tablet ?? mobile,
      ScreenSize.desktop => desktop ?? tablet ?? mobile,
      ScreenSize.tablet => tablet ?? mobile,
      ScreenSize.mobile => mobile,
    };
  }
}

/// A responsive grid that adapts column count based on screen size.
///
/// Automatically arranges children into a grid with appropriate column counts
/// for the current viewport. Useful for dashboard metrics, card galleries, etc.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
    this.wideColumns = 4,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    super.key,
  });

  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final int wideColumns;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    final columns = context.responsive(
      mobile: mobileColumns,
      tablet: tabletColumns,
      desktop: desktopColumns,
      wide: wideColumns,
    );

    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: children.map((child) {
        return SizedBox(
          width: _calculateItemWidth(context, columns),
          child: child,
        );
      }).toList(),
    );
  }

  double _calculateItemWidth(BuildContext context, int columns) {
    final totalSpacing = spacing * (columns - 1);
    return (context.screenWidth - totalSpacing) / columns;
  }
}
