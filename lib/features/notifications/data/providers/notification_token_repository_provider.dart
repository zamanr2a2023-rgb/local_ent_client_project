import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/messaging_service_provider.dart';
import '../../domain/repositories/notification_token_repository.dart';
import '../repositories/notification_token_repository_impl.dart';

final notificationTokenRepositoryImplementationProvider =
    Provider<NotificationTokenRepository>((ref) {
      return NotificationTokenRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        ref.watch(messagingServiceProvider),
      );
    });
