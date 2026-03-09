import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/screen_awake_service.dart';
import '../wakelock_plus_screen_awake_service.dart';

final screenAwakeServiceImplementationProvider = Provider<ScreenAwakeService>((
  ref,
) {
  return WakelockPlusScreenAwakeService();
});
