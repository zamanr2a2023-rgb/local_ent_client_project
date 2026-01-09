import 'package:flutter/material.dart';

import 'primitives/app_elevation_primitives.dart';

class AppElevation {
  const AppElevation._();

  static const double none = AppElevationPrimitives.level0;
  static const double card = AppElevationPrimitives.level1;
  static const double sheet = AppElevationPrimitives.level2;
  static const double floating = AppElevationPrimitives.level3;
  static const double overlay = AppElevationPrimitives.level4;

  static const Color shadow = AppElevationPrimitives.shadow;
  static const Color surfaceTint = AppElevationPrimitives.surfaceTint;
}
