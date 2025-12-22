import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/di/injection.dart';

void main() {
  debugPrint('Local Transport app starting');
  configureDependencies();
  runApp(const LocalTransportApp());
}
