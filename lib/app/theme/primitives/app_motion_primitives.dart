import 'package:flutter/animation.dart';

class AppMotionPrimitives {
  const AppMotionPrimitives._();

  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 280);

  static const Curve standard = Curves.easeInOut;
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
  static const Curve decelerate = Curves.decelerate;
}
