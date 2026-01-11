import 'dart:developer';

import '../../app/home/controller/home_trip_controller.dart';
import '../../features/location/domain/entities/place_search_result.dart';

/// Wraps a [PlacesService] with in-memory caching for offline support.
///
/// Caches search results by query; when offline, returns cached results instead
/// of failing. Gracefully degrades search experience: new queries show "offline" message,
/// but previously-searched locations can be recalled from cache.
final class CachedPlacesService implements PlacesService {
  CachedPlacesService({required PlacesService inner}) : _inner = inner;

  final PlacesService _inner;
  final Map<String, List<PlaceSearchResult>> _cache = {};

  static const int _maxCacheSize = 50;

  @override
  Future<List<PlaceSearchResult>> searchPlaces({
    required String query,
    required String locale,
  }) async {
    final cacheKey = _buildCacheKey(query, locale);

    try {
      // Online: fetch fresh results and cache them
      final results = await _inner.searchPlaces(query: query, locale: locale);
      _cache[cacheKey] = results;
      _evictOldestIfNeeded();
      return results;
    } catch (error, stackTrace) {
      // Offline or failed: try cache first
      log(
        'CachedPlacesService: search failed, checking cache for "$query".',
        name: 'CachedPlacesService',
        error: error,
        stackTrace: stackTrace,
      );
      final cached = _cache[cacheKey];
      if (cached != null) {
        log(
          'CachedPlacesService: returning ${cached.length} cached results for "$query".',
          name: 'CachedPlacesService',
        );
        return cached;
      }
      // No cache available, rethrow to trigger offline message
      rethrow;
    }
  }

  @override
  List<PlaceSearchResult>? getCachedResults(String query) {
    return _cache[query];
  }

  String _buildCacheKey(String query, String locale) {
    return '$query|$locale';
  }

  void _evictOldestIfNeeded() {
    if (_cache.length <= _maxCacheSize) {
      return;
    }
    // Remove oldest entry (first key, FIFO eviction for simplicity)
    final firstKey = _cache.keys.first;
    _cache.remove(firstKey);
    log(
      'CachedPlacesService: evicted oldest cache entry (cache size=${_cache.length}).',
      name: 'CachedPlacesService',
    );
  }

  void clearCache() {
    _cache.clear();
    log('CachedPlacesService: cache cleared.', name: 'CachedPlacesService');
  }
}
