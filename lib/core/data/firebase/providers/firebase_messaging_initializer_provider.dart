import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/notifications/domain/providers/notification_domain_providers.dart';
import '../firebase_messaging_initializer.dart';
import 'messaging_service_provider.dart';

final firebaseMessagingInitializerProvider =
    Provider<FirebaseMessagingInitializer>((ref) {
  return FirebaseMessagingInitializer(
    ref.watch(messagingServiceProvider),
    ref.watch(registerNotificationTokenProvider),
  );
});
