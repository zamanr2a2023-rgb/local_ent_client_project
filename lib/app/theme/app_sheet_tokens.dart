import 'package:flutter/material.dart';

import 'sheet_sizes.dart';

class AppSheetTokens {
  const AppSheetTokens._();

  static const double collapsed = AppSheetSizes.collapsed;
  static const double peek = AppSheetSizes.peek;
  static const double half = AppSheetSizes.half;
  static const double full = AppSheetSizes.full;

  static const Duration snapAnimationDuration = Duration(milliseconds: 240);
  static const Curve snapAnimationCurve = Curves.easeOutCubic;
  static const double snapTolerance = 0.02;

  static List<double> get snapPoints {
    final points = <double>[collapsed, peek, half, full];
    points.sort();
    // Debug: Validate monotonic token ordering
    assert(
      collapsed < peek && peek < half && half < full,
      'Sheet tokens must be monotonically ordered: '
      'collapsed($collapsed) < peek($peek) < half($half) < full($full)',
    );
    return List<double>.unmodifiable(points);
  }
}
