import 'package:flutter/widgets.dart';

import 'primitives/app_radius_primitives.dart';

class AppRadius {
  const AppRadius._();

  static const double sm = AppRadiusPrimitives.sm;
  static const double md = AppRadiusPrimitives.md;
  static const double lg = AppRadiusPrimitives.lg;
  static const double xl = AppRadiusPrimitives.xl;

  static BorderRadius circular(double value) => BorderRadius.circular(value);

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius sheet = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(sm));
}
