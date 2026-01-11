import '../entities/saved_location.dart';

abstract class SavedLocationsRepository {
  /// Fetch recent locations for the given user, limited and sorted by most recent.
  Future<List<SavedLocation>> fetchRecents({
    required String userId,
    int limit = 10,
  });

  /// Fetch favorite locations for the given user.
  Future<List<SavedLocation>> fetchFavorites({required String userId});

  /// Save a location as a recent entry (auto-dedupes if exists).
  Future<void> saveRecent({
    required String userId,
    required SavedLocation location,
  });

  /// Save a location as a favorite.
  Future<void> saveFavorite({
    required String userId,
    required SavedLocation location,
  });

  /// Remove a favorite location.
  Future<void> removeFavorite({
    required String userId,
    required String locationId,
  });
}
