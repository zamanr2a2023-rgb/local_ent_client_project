import 'dart:developer' as developer;

import 'package:wakelock_plus/wakelock_plus.dart';

import '../../services/screen_awake_service.dart';

class WakelockPlusScreenAwakeService implements ScreenAwakeService {
  @override
  Future<void> setEnabled(bool enabled) async {
    try {
      if (enabled) {
        developer.log(
          'A ativar wakelock do ecrã.',
          name: 'WakelockPlusScreenAwakeService',
        );
        await WakelockPlus.enable();
        return;
      }
      developer.log(
        'A desativar wakelock do ecrã.',
        name: 'WakelockPlusScreenAwakeService',
      );
      await WakelockPlus.disable();
    } catch (error, stackTrace) {
      developer.log(
        'CRITICAL: falha ao alterar wakelock do ecrã.',
        name: 'WakelockPlusScreenAwakeService',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
