import 'package:flutter/widgets.dart';

import 'primitives/app_radius_primitives.dart';

class AppRadius {
  const AppRadius._();

  static const double sm = AppRadiusPrimitives.sm;
  static const double md = AppRadiusPrimitives.md;

  static const BorderRadius card = BorderRadius.all(Radius.circular(md));
  static const BorderRadius sheet = BorderRadius.all(Radius.circular(md));
  static const BorderRadius button = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(sm));
}
