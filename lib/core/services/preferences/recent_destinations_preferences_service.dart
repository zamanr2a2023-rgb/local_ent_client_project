import 'dart:convert';
import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

import 'destination_preference_entry.dart';

class RecentDestinationsPreferencesService {
  static const String _keyPrefix = 'client_recent_destination_hidden_keys_v1';
  static const String _failedDestinationKeyPrefix =
      'client_failed_destination_v1';
  static const String _favoriteDestinationsKeyPrefix =
      'client_favorite_destinations_v1';
  static const String _selectedDestinationsKeyPrefix =
      'client_selected_destinations_v1';
  static const int _selectedDestinationsLimit = 5;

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

  Future<DestinationPreferenceEntry?> readFailedDestination(
    String clientId,
  ) async {
    final normalizedClientId = clientId.trim();
    if (normalizedClientId.isEmpty) {
      return null;
    }
    final preferences = await SharedPreferences.getInstance();
    final payload = preferences.getString(
      _buildFailedDestinationKey(normalizedClientId),
    );
    final destination = _decodeDestination(payload);
    developer.log(
      'Destino falhado carregado para $normalizedClientId: '
      '${destination == null ? 'indisponível' : 'disponível'}.',
      name: 'RecentDestinationsPreferencesService',
    );
    return destination;
  }

  Future<void> writeFailedDestination({
    required String clientId,
    required DestinationPreferenceEntry destination,
  }) async {
    final normalizedClientId = clientId.trim();
    if (normalizedClientId.isEmpty ||
        destination.formattedAddress.trim().isEmpty) {
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _buildFailedDestinationKey(normalizedClientId),
      jsonEncode(_encodeDestination(destination)),
    );
    developer.log(
      'Destino falhado guardado para $normalizedClientId '
      '(${destinationKey(destination)}).',
      name: 'RecentDestinationsPreferencesService',
      level: 1000,
    );
  }

  Future<List<DestinationPreferenceEntry>> readFavoriteDestinations(
    String clientId,
  ) async {
    final normalizedClientId = clientId.trim();
    if (normalizedClientId.isEmpty) {
      return const <DestinationPreferenceEntry>[];
    }
    final preferences = await SharedPreferences.getInstance();
    final values =
        preferences.getStringList(
          _buildFavoriteDestinationsKey(normalizedClientId),
        ) ??
        const <String>[];
    final destinations = _decodeDestinationList(values);
    developer.log(
      'Favoritos carregados para $normalizedClientId: ${destinations.length}.',
      name: 'RecentDestinationsPreferencesService',
    );
    return destinations;
  }

  Future<List<DestinationPreferenceEntry>> readSelectedDestinations(
    String clientId,
  ) async {
    final normalizedClientId = clientId.trim();
    if (normalizedClientId.isEmpty) {
      return const <DestinationPreferenceEntry>[];
    }
    final preferences = await SharedPreferences.getInstance();
    final values =
        preferences.getStringList(
          _buildSelectedDestinationsKey(normalizedClientId),
        ) ??
        const <String>[];
    final destinations = _decodeDestinationList(values);
    developer.log(
      'Destinos confirmados localmente carregados para $normalizedClientId: '
      '${destinations.length}.',
      name: 'RecentDestinationsPreferencesService',
    );
    return destinations;
  }

  Future<void> saveSelectedDestination({
    required String clientId,
    required DestinationPreferenceEntry destination,
  }) async {
    final normalizedClientId = clientId.trim();
    if (normalizedClientId.isEmpty ||
        destination.formattedAddress.trim().isEmpty) {
      return;
    }
    final selectedDestinations = await readSelectedDestinations(
      normalizedClientId,
    );
    final selectedKey = destinationKey(destination);
    final updated = <DestinationPreferenceEntry>[
      destination,
      ...selectedDestinations.where(
        (item) => destinationKey(item) != selectedKey,
      ),
    ].take(_selectedDestinationsLimit).toList(growable: false);
    await _writeDestinations(
      key: _buildSelectedDestinationsKey(normalizedClientId),
      destinations: updated,
    );
    developer.log(
      'Destino confirmado guardado para $normalizedClientId ($selectedKey).',
      name: 'RecentDestinationsPreferencesService',
      level: 1000,
    );
  }

  Future<void> saveFavoriteDestination({
    required String clientId,
    required DestinationPreferenceEntry destination,
  }) async {
    final normalizedClientId = clientId.trim();
    if (normalizedClientId.isEmpty ||
        destination.formattedAddress.trim().isEmpty) {
      return;
    }
    final favorites = await readFavoriteDestinations(normalizedClientId);
    final destinationKey = this.destinationKey(destination);
    final updated = <DestinationPreferenceEntry>[
      destination,
      ...favorites.where((item) => this.destinationKey(item) != destinationKey),
    ];
    await _writeFavoriteDestinations(
      clientId: normalizedClientId,
      destinations: updated,
    );
    developer.log(
      'Destino favorito guardado para $normalizedClientId ($destinationKey).',
      name: 'RecentDestinationsPreferencesService',
      level: 1000,
    );
  }

  Future<void> removeFavoriteDestination({
    required String clientId,
    required String destinationKey,
  }) async {
    final normalizedClientId = clientId.trim();
    final normalizedKey = destinationKey.trim();
    if (normalizedClientId.isEmpty || normalizedKey.isEmpty) {
      return;
    }
    final favorites = await readFavoriteDestinations(normalizedClientId);
    final updated = favorites
        .where(
          (destination) => this.destinationKey(destination) != normalizedKey,
        )
        .toList(growable: false);
    await _writeFavoriteDestinations(
      clientId: normalizedClientId,
      destinations: updated,
    );
    developer.log(
      'Destino favorito removido para $normalizedClientId ($normalizedKey).',
      name: 'RecentDestinationsPreferencesService',
      level: 1000,
    );
  }

  String destinationKey(DestinationPreferenceEntry destination) {
    return '${destination.latitude.toStringAsFixed(5)}|'
        '${destination.longitude.toStringAsFixed(5)}|'
        '${_normalizeAddress(destination.formattedAddress)}';
  }

  String _buildKey(String clientId) => '$_keyPrefix::$clientId';

  String _buildFailedDestinationKey(String clientId) {
    return '$_failedDestinationKeyPrefix::$clientId';
  }

  String _buildFavoriteDestinationsKey(String clientId) {
    return '$_favoriteDestinationsKeyPrefix::$clientId';
  }

  String _buildSelectedDestinationsKey(String clientId) {
    return '$_selectedDestinationsKeyPrefix::$clientId';
  }

  Future<void> _writeFavoriteDestinations({
    required String clientId,
    required List<DestinationPreferenceEntry> destinations,
  }) async {
    await _writeDestinations(
      key: _buildFavoriteDestinationsKey(clientId),
      destinations: destinations,
    );
  }

  Future<void> _writeDestinations({
    required String key,
    required List<DestinationPreferenceEntry> destinations,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      key,
      destinations
          .map((destination) => jsonEncode(_encodeDestination(destination)))
          .toList(growable: false),
    );
  }

  List<DestinationPreferenceEntry> _decodeDestinationList(
    List<String> values,
  ) {
    final destinations = <DestinationPreferenceEntry>[];
    final keys = <String>{};
    for (final value in values) {
      final destination = _decodeDestination(value);
      if (destination == null) {
        continue;
      }
      final key = destinationKey(destination);
      if (keys.add(key)) {
        destinations.add(destination);
      }
    }
    return destinations;
  }

  Map<String, Object> _encodeDestination(
    DestinationPreferenceEntry destination,
  ) {
    return <String, Object>{
      'latitude': destination.latitude,
      'longitude': destination.longitude,
      'formattedAddress': destination.formattedAddress,
    };
  }

  DestinationPreferenceEntry? _decodeDestination(String? payload) {
    if (payload == null || payload.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final latitude = decoded['latitude'];
      final longitude = decoded['longitude'];
      final formattedAddress = decoded['formattedAddress']?.toString().trim();
      if (latitude is! num ||
          longitude is! num ||
          formattedAddress == null ||
          formattedAddress.isEmpty) {
        return null;
      }
      return DestinationPreferenceEntry(
        latitude: latitude.toDouble(),
        longitude: longitude.toDouble(),
        formattedAddress: formattedAddress,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Destino local ignorado por payload inválido: $error',
        name: 'RecentDestinationsPreferencesService',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  String _normalizeAddress(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }
}
