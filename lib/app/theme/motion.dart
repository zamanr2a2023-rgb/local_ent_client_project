import 'package:flutter/animation.dart';

import 'primitives/app_motion_primitives.dart';

class AppMotion {
  const AppMotion._();

  static const Duration fast = AppMotionPrimitives.fast;
  static const Duration base = AppMotionPrimitives.base;
  static const Duration slow = AppMotionPrimitives.slow;

  static const Curve standard = AppMotionPrimitives.standard;
  static const Curve emphasized = AppMotionPrimitives.emphasized;
  static const Curve decelerate = AppMotionPrimitives.decelerate;
}
