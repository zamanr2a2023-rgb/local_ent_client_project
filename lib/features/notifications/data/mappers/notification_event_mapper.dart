import 'package:firebase_messaging/firebase_messaging.dart';

import '../../domain/entities/notification_event.dart';
import '../../domain/entities/notification_event_type.dart';

class NotificationEventMapper {
  NotificationEvent fromRemoteMessage(RemoteMessage message) {
    final data = _normalizeData(message.data);
    final type = _resolveType(data);

    return NotificationEvent(
      type: type,
      data: data,
      title: message.notification?.title,
      body: message.notification?.body,
    );
  }

  NotificationEventType _resolveType(Map<String, String> data) {
    final rawType =
        data['type'] ?? data['event'] ?? data['notificationType'] ?? '';
    if (rawType.isEmpty) {
      return NotificationEventType.unknown;
    }

    switch (rawType.toLowerCase()) {
      case 'driver.new_trip_assigned':
      case 'driver_new_trip_assigned':
        return NotificationEventType.driverNewTripAssigned;
      case 'driver.client_extension_requested':
      case 'driver_extension_requested':
      case 'driver_client_extension_requested':
        return NotificationEventType.driverClientExtensionRequested;
      case 'client.driver_assigned':
      case 'client_driver_assigned':
        return NotificationEventType.clientDriverAssigned;
      case 'client.driver_arrived':
      case 'client_driver_arrived':
        return NotificationEventType.clientDriverArrived;
      case 'client.trip_unfulfilled':
      case 'client_trip_unfulfilled':
        return NotificationEventType.clientTripUnfulfilled;
      case 'client.trip_completed_charged':
      case 'client_trip_completed_charged':
        return NotificationEventType.clientTripCompletedCharged;
      case 'client.support_chat_message':
      case 'client_support_chat_message':
        return NotificationEventType.clientSupportChatMessage;
      case 'client.trip_chat_message':
      case 'client_trip_chat_message':
        return NotificationEventType.clientTripChatMessage;
      case 'driver.trip_chat_message':
      case 'driver_trip_chat_message':
        return NotificationEventType.driverTripChatMessage;
      case 'ops.chat_message':
      case 'ops_chat_message':
        return NotificationEventType.opsChatMessage;
      case 'client.package_departure_reminder':
      case 'client_package_departure_reminder':
        return NotificationEventType.clientPackageDepartureReminder;
      case 'client.package_departure_cancelled':
      case 'client_package_departure_cancelled':
        return NotificationEventType.clientPackageDepartureCancelled;
    }

    return NotificationEventType.unknown;
  }

  Map<String, String> _normalizeData(Map<String, dynamic> data) {
    return data.map((key, value) => MapEntry(key, value?.toString() ?? ''));
  }
}
