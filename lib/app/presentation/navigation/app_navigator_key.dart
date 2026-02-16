import 'package:flutter/material.dart';

class AppNavigatorKey {
  static final GlobalKey<NavigatorState> root = GlobalKey<NavigatorState>(
    debugLabel: 'rootNavigator',
  );
}
