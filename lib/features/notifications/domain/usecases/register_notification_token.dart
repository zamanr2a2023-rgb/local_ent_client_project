import '../repositories/notification_token_repository.dart';

class RegisterNotificationToken {
  final NotificationTokenRepository repository;

  const RegisterNotificationToken(this.repository);

  Future<void> call({
    required String token,
    required String userId,
  }) {
    return repository.registerToken(token: token, userId: userId);
  }
}
