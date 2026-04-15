import 'dart:async';
import 'dart:collection';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/navigation/app_navigator_key.dart';
import '../../../../core/data/firebase/messaging_service.dart';
import '../../../../core/data/firebase/providers/messaging_service_provider.dart';
import '../../data/mappers/notification_event_mapper.dart';
import '../../domain/entities/notification_event.dart';
import '../notification_open_route_resolver.dart';

class NotificationOpenListener extends ConsumerStatefulWidget {
  const NotificationOpenListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NotificationOpenListener> createState() {
    return _NotificationOpenListenerState();
  }
}

class _NotificationOpenListenerState
    extends ConsumerState<NotificationOpenListener> {
  static const _routeResolver = NotificationOpenRouteResolver();
  static const _maxHandledMessageKeys = 200;

  final _mapper = NotificationEventMapper();
  final Set<String> _handledMessageKeys = <String>{};
  final Queue<String> _handledMessageOrder = ListQueue<String>();
  StreamSubscription<RemoteMessage>? _openedAppSubscription;

  @override
  void initState() {
    super.initState();
    final messagingService = ref.read(messagingServiceProvider);
    _openedAppSubscription = messagingService.onMessageOpenedApp.listen(
      _handleMessage,
      onError: _handleError,
    );
    unawaited(_consumeInitialMessage(messagingService));
  }

  @override
  void dispose() {
    _openedAppSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  Future<void> _consumeInitialMessage(MessagingService messagingService) async {
    try {
      final message = await messagingService.getInitialMessage();
      if (message == null) {
        return;
      }
      if (!mounted) {
        return;
      }
      _handleMessage(message);
    } catch (error, stackTrace) {
      _handleError(error, stackTrace);
    }
  }

  void _handleMessage(RemoteMessage message) {
    if (!mounted) {
      return;
    }
    final event = _mapper.fromRemoteMessage(message);
    final route = _routeResolver.resolve(event);
    if (route == null) {
      debugPrint(
        'NotificationOpenListener: notificação sem rota de abertura '
        '(${event.type.name}).',
      );
      return;
    }
    final messageKey = _messageKey(message, event);
    if (!_registerMessageKey(messageKey)) {
      debugPrint(
        'NotificationOpenListener: notificação duplicada ignorada '
        '($messageKey).',
      );
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final navigator = AppNavigatorKey.root.currentState;
      if (navigator == null) {
        debugPrint(
          'NotificationOpenListener: Navigator indisponível para $route.',
        );
        return;
      }
      debugPrint(
        'NotificationOpenListener: a abrir rota $route para '
        'notificação ${event.type.name}.',
      );
      navigator.pushNamedAndRemoveUntil(route, (route) => false);
    });
  }

  String _messageKey(RemoteMessage message, NotificationEvent event) {
    final tripId = event.data['tripId']?.toString();
    return message.messageId ??
        '${event.type.name}|${tripId ?? 'sem-trip'}|'
            '${message.sentTime?.millisecondsSinceEpoch ?? 0}';
  }

  bool _registerMessageKey(String messageKey) {
    if (!_handledMessageKeys.add(messageKey)) {
      return false;
    }
    _handledMessageOrder.addLast(messageKey);
    while (_handledMessageOrder.length > _maxHandledMessageKeys) {
      final removedKey = _handledMessageOrder.removeFirst();
      _handledMessageKeys.remove(removedKey);
    }
    return true;
  }

  void _handleError(Object error, StackTrace stackTrace) {
    debugPrint('NotificationOpenListener: erro ao processar abertura push.');
    debugPrint('$error');
    debugPrintStack(stackTrace: stackTrace);
  }
}
