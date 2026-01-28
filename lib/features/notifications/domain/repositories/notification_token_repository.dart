abstract interface class NotificationTokenRepository {
  Future<void> registerToken({
    required String token,
    required String userId,
  });
}
