import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/notification_token_repository.dart';
import '../usecases/register_notification_token.dart';

final notificationTokenRepositoryProvider =
    Provider<NotificationTokenRepository>((ref) {
  throw UnimplementedError('NotificationTokenRepository deve ser fornecido.');
});

final registerNotificationTokenProvider =
    Provider<RegisterNotificationToken>((ref) {
  return RegisterNotificationToken(
    ref.watch(notificationTokenRepositoryProvider),
  );
});
