import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/app/presentation/navigation/app_routes.dart';
import 'package:local_transport/features/notifications/domain/entities/notification_event.dart';
import 'package:local_transport/features/notifications/domain/entities/notification_event_type.dart';
import 'package:local_transport/features/notifications/presentation/notification_open_route_resolver.dart';

void main() {
  group('NotificationOpenRouteResolver', () {
    const resolver = NotificationOpenRouteResolver();

    test('abre dashboard do motorista para nova viagem atribuída', () {
      const event = NotificationEvent(
        type: NotificationEventType.driverNewTripAssigned,
        data: <String, String>{'tripId': 'trip-1'},
      );

      expect(resolver.resolve(event), AppRoutes.driverHome);
    });

    test('ignora eventos sem política de navegação automática', () {
      const event = NotificationEvent(
        type: NotificationEventType.clientTripChatMessage,
        data: <String, String>{'tripId': 'trip-1'},
      );

      expect(resolver.resolve(event), isNull);
    });

    test('abre suporte do cliente para mensagem de suporte', () {
      const event = NotificationEvent(
        type: NotificationEventType.clientSupportChatMessage,
        data: <String, String>{'threadId': 'support_client_client-1'},
      );

      expect(resolver.resolve(event), AppRoutes.clientSupportChat);
    });

    test('abre conversa operacional quando push inclui thread', () {
      const event = NotificationEvent(
        type: NotificationEventType.opsChatMessage,
        data: <String, String>{'threadId': 'support_client_client-1'},
      );

      expect(
        resolver.resolve(event),
        AppRoutes.opsChatDetail('support_client_client-1'),
      );
    });
  });
}
