abstract interface class NotificationTokenRepository {
  Future<void> registerToken(String token);
}
