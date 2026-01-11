import '../../../trips/domain/entities/geo_point.dart';
import '../../domain/entities/saved_location.dart';
import '../../domain/repositories/saved_locations_repository.dart';

class InMemorySavedLocationsRepository implements SavedLocationsRepository {
  InMemorySavedLocationsRepository() {
    _initStubData();
  }

  final Map<String, List<SavedLocation>> _recentsByUser = {};
  final Map<String, List<SavedLocation>> _favoritesByUser = {};

  void _initStubData() {
    // Seed some stub recent locations for demo
    _recentsByUser['client-001'] = [
      SavedLocation(
        id: 'recent-1',
        label: 'Centro Comercial Colombo',
        address: 'Av. Lusíada, 1500-392 Lisboa',
        point: const GeoPoint(latitude: 38.7571, longitude: -9.2015),
        type: SavedLocationType.recent,
        lastUsedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      SavedLocation(
        id: 'recent-2',
        label: 'Aeroporto de Lisboa',
        address: 'Alameda das Comunidades Portuguesas, 1700-111 Lisboa',
        point: const GeoPoint(latitude: 38.7813, longitude: -9.1357),
        type: SavedLocationType.recent,
        lastUsedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      SavedLocation(
        id: 'recent-3',
        label: 'Estação do Oriente',
        address: 'Av. Dom João II, 1990-233 Lisboa',
        point: const GeoPoint(latitude: 38.7682, longitude: -9.0989),
        type: SavedLocationType.recent,
        lastUsedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];

    // Seed stub favorite locations
    _favoritesByUser['client-001'] = [
      SavedLocation(
        id: 'fav-1',
        label: 'Casa',
        address: 'Rua das Flores, 1200-100 Lisboa',
        point: const GeoPoint(latitude: 38.7223, longitude: -9.1390),
        type: SavedLocationType.favorite,
      ),
      SavedLocation(
        id: 'fav-2',
        label: 'Trabalho',
        address: 'Av. da Liberdade, 1250-096 Lisboa',
        point: const GeoPoint(latitude: 38.7252, longitude: -9.1474),
        type: SavedLocationType.favorite,
      ),
    ];
  }

  @override
  Future<List<SavedLocation>> fetchRecents({
    required String userId,
    int limit = 10,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final userRecents = _recentsByUser[userId] ?? [];
    userRecents.sort((a, b) {
      if (a.lastUsedAt == null && b.lastUsedAt == null) {
        return 0;
      }
      if (a.lastUsedAt == null) {
        return 1;
      }
      if (b.lastUsedAt == null) {
        return -1;
      }
      return b.lastUsedAt!.compareTo(a.lastUsedAt!);
    });
    return userRecents.take(limit).toList();
  }

  @override
  Future<List<SavedLocation>> fetchFavorites({required String userId}) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _favoritesByUser[userId] ?? [];
  }

  @override
  Future<void> saveRecent({
    required String userId,
    required SavedLocation location,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final userRecents = _recentsByUser.putIfAbsent(userId, () => []);
    // Dedupe by label
    userRecents.removeWhere((loc) => loc.label == location.label);
    // Insert at front
    userRecents.insert(
      0,
      location.copyWith(
        type: SavedLocationType.recent,
        lastUsedAt: DateTime.now(),
      ),
    );
    // Keep only last 10
    if (userRecents.length > 10) {
      _recentsByUser[userId] = userRecents.take(10).toList();
    }
  }

  @override
  Future<void> saveFavorite({
    required String userId,
    required SavedLocation location,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final userFavorites = _favoritesByUser.putIfAbsent(userId, () => []);
    // Dedupe by label
    userFavorites.removeWhere((loc) => loc.label == location.label);
    userFavorites.add(location.copyWith(type: SavedLocationType.favorite));
  }

  @override
  Future<void> removeFavorite({
    required String userId,
    required String locationId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final userFavorites = _favoritesByUser[userId];
    if (userFavorites != null) {
      userFavorites.removeWhere((loc) => loc.id == locationId);
    }
  }
}
