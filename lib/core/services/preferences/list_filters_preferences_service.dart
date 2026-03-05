import 'dart:convert';
import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

class ListFiltersPreferencesService {
  static const String _keyPrefix = 'listFilters.';

  Future<Map<String, dynamic>?> read(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(scope));
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.cast<String, dynamic>();
      }
      return null;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao ler filtros persistidos para $scope.',
        name: 'ListFiltersPreferencesService',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> write(String scope, Map<String, dynamic> value) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(value);
    await prefs.setString(_key(scope), payload);
    developer.log(
      'Filtros persistidos para $scope.',
      name: 'ListFiltersPreferencesService',
    );
  }

  Future<void> clear(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(scope));
    developer.log(
      'Filtros removidos para $scope.',
      name: 'ListFiltersPreferencesService',
    );
  }

  String _key(String scope) => '$_keyPrefix$scope';
}
