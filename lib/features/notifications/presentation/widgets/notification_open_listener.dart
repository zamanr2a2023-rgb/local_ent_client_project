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

  final _mapper = NotificationEventMapper();
  final _handledMessagesCache = NotificationHandledMessageCache(maxSize: 200);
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
    if (!_handledMessagesCache.register(messageKey)) {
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
    final requestId = event.data['requestId']?.toString();
    final threadId = event.data['threadId']?.toString();
    return message.messageId ??
        '${event.type.name}|${threadId ?? 'sem-thread'}|'
            '${requestId ?? 'sem-ticket'}|${tripId ?? 'sem-trip'}|'
            '${message.sentTime?.millisecondsSinceEpoch ?? 0}';
  }

  void _handleError(Object error, StackTrace stackTrace) {
    debugPrint('NotificationOpenListener: erro ao processar abertura push.');
    debugPrint('$error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

class NotificationHandledMessageCache {
  NotificationHandledMessageCache({required this.maxSize});

  final int maxSize;
  // _keys garante lookup O(1) para deduplicação e _order permite
  // evicção FIFO determinística quando o limite é excedido.
  final Set<String> _keys = <String>{};
  final Queue<String> _order = ListQueue<String>();

  bool register(String key) {
    if (!_keys.add(key)) {
      return false;
    }
    _order.addLast(key);
    while (_order.length > maxSize) {
      final evicted = _order.removeFirst();
      _keys.remove(evicted);
    }
    return true;
  }
}
