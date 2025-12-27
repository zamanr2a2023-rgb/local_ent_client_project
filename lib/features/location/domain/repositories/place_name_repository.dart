abstract class PlaceNameRepository {
  Future<String?> resolvePlaceName({
    required double latitude,
    required double longitude,
    required String locale,
  });
}
