import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/notifications/application/providers/notification_domain_providers.dart';
import '../../../../features/auth/application/providers/auth_domain_providers.dart';
import '../firebase_messaging_initializer.dart';
import 'messaging_service_provider.dart';

final firebaseMessagingInitializerProvider =
    Provider<FirebaseMessagingInitializer>((ref) {
      final initializer = FirebaseMessagingInitializer(
        ref.watch(messagingServiceProvider),
        ref.watch(registerNotificationTokenProvider),
        ref.watch(getCurrentUserIdProvider),
        ref.watch(watchAuthStatusProvider),
      );
      ref.onDispose(initializer.dispose);
      return initializer;
    });
