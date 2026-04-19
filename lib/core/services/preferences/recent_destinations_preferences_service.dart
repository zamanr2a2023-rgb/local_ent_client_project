import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

class RecentDestinationsPreferencesService {
  static const String _keyPrefix = 'client_recent_destination_hidden_keys_v1';

  Future<Set<String>> readHiddenKeys(String clientId) async {
    final normalizedClientId = clientId.trim();
    if (normalizedClientId.isEmpty) {
      return <String>{};
    }
    final preferences = await SharedPreferences.getInstance();
    final values = preferences.getStringList(_buildKey(normalizedClientId));
    final hiddenKeys =
        values?.map((value) => value.trim()).where((value) {
          return value.isNotEmpty;
        }).toSet() ??
        <String>{};
    developer.log(
      'Destinos recentes ocultos carregados para $normalizedClientId: ${hiddenKeys.length}.',
      name: 'RecentDestinationsPreferencesService',
    );
    return hiddenKeys;
  }

  Future<void> hideDestination({
    required String clientId,
    required String destinationKey,
  }) async {
    final normalizedClientId = clientId.trim();
    final normalizedKey = destinationKey.trim();
    if (normalizedClientId.isEmpty || normalizedKey.isEmpty) {
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    final values = preferences.getStringList(
      _buildKey(normalizedClientId),
    );
    final hiddenKeys =
        values?.map((value) => value.trim()).where((value) {
          return value.isNotEmpty;
        }).toSet() ??
        <String>{};
    hiddenKeys.add(normalizedKey);
    await preferences.setStringList(
      _buildKey(normalizedClientId),
      hiddenKeys.toList(growable: false),
    );
    developer.log(
      'Destino recente ocultado para $normalizedClientId.',
      name: 'RecentDestinationsPreferencesService',
    );
  }

  String _buildKey(String clientId) => '$_keyPrefix::$clientId';
}
