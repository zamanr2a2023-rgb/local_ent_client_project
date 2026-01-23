import '../repositories/notification_token_repository.dart';

class RegisterNotificationToken {
  final NotificationTokenRepository repository;

  const RegisterNotificationToken(this.repository);

  Future<void> call(String token) {
    return repository.registerToken(token);
  }
}
