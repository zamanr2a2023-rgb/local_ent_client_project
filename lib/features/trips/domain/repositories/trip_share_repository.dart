abstract class TripShareRepository {
  Future<void> shareEta({
    required String message,
    String? subject,
  });
}
