class OperationalIncidentTripReferencePresenter {
  const OperationalIncidentTripReferencePresenter();

  String present({
    required String? tripId,
    required String noTripLabel,
  }) {
    final normalizedTripId = tripId?.trim() ?? '';
    if (normalizedTripId.isEmpty) {
      return noTripLabel;
    }

    final predefinedLabel = _knownTripLabels[normalizedTripId];
    if (predefinedLabel != null) {
      return predefinedLabel;
    }

    if (_looksReadable(normalizedTripId)) {
      return normalizedTripId;
    }

    return _humanizeTechnicalTripId(normalizedTripId);
  }

  static const Map<String, String> _knownTripLabels = <String, String>{
    'trip_ops_route_deviation': 'Viagem ativa',
    'trip_ops_post_dropoff': 'Pós-drop-off',
    'trip_ops_false_positive': 'Falso positivo',
    'trip_ops_confirmed': 'Viagem confirmada',
  };

  bool _looksReadable(String value) {
    if (value.contains('-') || !value.contains('_')) {
      return true;
    }

    return RegExp(r'^[A-Za-z0-9]+_[A-Za-z0-9]+$').hasMatch(value);
  }

  String _humanizeTechnicalTripId(String tripId) {
    final words = tripId
        .split('_')
        .where((part) => part.isNotEmpty)
        .where((part) => !_ignoredTokens.contains(part))
        .map((part) => _translatedTokens[part] ?? part.toUpperCase())
        .toList(growable: false);

    if (words.isEmpty) {
      return tripId;
    }

    final humanized = words.join(' ');
    return humanized[0].toUpperCase() + humanized.substring(1);
  }

  static const Set<String> _ignoredTokens = <String>{'trip', 'ops'};

  static const Map<String, String> _translatedTokens = <String, String>{
    'active': 'ativa',
    'confirmed': 'confirmada',
    'deviation': 'desvio',
    'dropoff': 'drop-off',
    'false': 'falso',
    'positive': 'positivo',
    'post': 'pós',
    'route': 'rota',
  };
}
