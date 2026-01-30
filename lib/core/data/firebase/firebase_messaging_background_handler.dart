import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'firebase_app_initializer.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FirebaseMessagingBackgroundHandler: mensagem recebida.');
  await const FirebaseAppInitializer().initialize();
  debugPrint(
    'FirebaseMessagingBackgroundHandler: mensagem ${message.messageId ?? "sem ID"} '
    'com ${message.data.length} campos de dados.',
  );
}

void registerFirebaseMessagingBackgroundHandler() {
  debugPrint('FirebaseMessagingBackgroundHandler: a registar handler.');
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
}
