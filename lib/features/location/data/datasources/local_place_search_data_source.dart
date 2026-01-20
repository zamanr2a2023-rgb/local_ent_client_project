import 'dart:developer';

import '../../domain/entities/place_search_result.dart';

class LocalPlaceSearchDataSource {
  List<PlaceSearchResult> searchPlaces({
    required String query,
    required String locale,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return [];
    }

    final results = _placesForLocale(locale)
        .where(
          (place) => place.label.toLowerCase().contains(normalizedQuery),
        )
        .toList(growable: false);

    log(
      'Local place search found ${results.length} results for "$query".',
      name: 'LocalPlaceSearchDataSource',
    );
    return results;
  }

  List<PlaceSearchResult> _placesForLocale(String locale) {
    final languageCode = locale.split('-').first;
    if (languageCode == 'en') {
      return _englishPlaces;
    }
    return _portuguesePlaces;
  }

  static const List<PlaceSearchResult> _portuguesePlaces = [
    PlaceSearchResult(
      id: 'local-praia-center',
      label: 'Centro da Praia',
      primaryText: 'Centro da Praia',
      latitude: 14.9177,
      longitude: -23.5092,
    ),
    PlaceSearchResult(
      id: 'local-praia-airport',
      label: 'Aeroporto Internacional Nelson Mandela',
      primaryText: 'Aeroporto Internacional Nelson Mandela',
      latitude: 14.9245,
      longitude: -23.4935,
    ),
    PlaceSearchResult(
      id: 'local-mindelo-center',
      label: 'Centro do Mindelo',
      primaryText: 'Centro do Mindelo',
      latitude: 16.8838,
      longitude: -24.9800,
    ),
    PlaceSearchResult(
      id: 'local-praia-port',
      label: 'Porto da Praia',
      primaryText: 'Porto da Praia',
      latitude: 14.9170,
      longitude: -23.5097,
    ),
  ];

  static const List<PlaceSearchResult> _englishPlaces = [
    PlaceSearchResult(
      id: 'local-praia-center-en',
      label: 'Praia City Center',
      primaryText: 'Praia City Center',
      latitude: 14.9177,
      longitude: -23.5092,
    ),
    PlaceSearchResult(
      id: 'local-praia-airport-en',
      label: 'Nelson Mandela International Airport',
      primaryText: 'Nelson Mandela International Airport',
      latitude: 14.9245,
      longitude: -23.4935,
    ),
    PlaceSearchResult(
      id: 'local-mindelo-center-en',
      label: 'Mindelo City Center',
      primaryText: 'Mindelo City Center',
      latitude: 16.8838,
      longitude: -24.9800,
    ),
    PlaceSearchResult(
      id: 'local-praia-port-en',
      label: 'Port of Praia',
      primaryText: 'Port of Praia',
      latitude: 14.9170,
      longitude: -23.5097,
    ),
  ];
}
