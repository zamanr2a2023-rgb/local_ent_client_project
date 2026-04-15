import '../../../app/presentation/navigation/app_routes.dart';
import '../domain/entities/notification_event.dart';
import '../domain/entities/notification_event_type.dart';

class NotificationOpenRouteResolver {
  const NotificationOpenRouteResolver();

  String? resolve(NotificationEvent event) {
    switch (event.type) {
      case NotificationEventType.driverNewTripAssigned:
        return AppRoutes.driverHome;
      case NotificationEventType.driverClientExtensionRequested:
      case NotificationEventType.clientDriverAssigned:
      case NotificationEventType.clientDriverArrived:
      case NotificationEventType.clientTripUnfulfilled:
      case NotificationEventType.clientTripCompletedCharged:
      case NotificationEventType.clientSupportChatMessage:
      case NotificationEventType.clientTripChatMessage:
      case NotificationEventType.driverTripChatMessage:
      case NotificationEventType.opsChatMessage:
      case NotificationEventType.clientPackageBookingPendingApproval:
      case NotificationEventType.clientPackageBookingApproved:
      case NotificationEventType.clientPackageBookingCancelled:
      case NotificationEventType
          .clientPackageBookingRefundedPreExecutionFailure:
      case NotificationEventType.clientPackageOperationalUpdate:
      case NotificationEventType.driverPackageBookingAcceptanceRequested:
      case NotificationEventType.driverPackageBookingAssigned:
      case NotificationEventType.opsPackageBookingPendingApproval:
      case NotificationEventType.opsPackageBookingApproved:
      case NotificationEventType.opsPackageBookingRejected:
      case NotificationEventType.opsPackageBookingAwaitingDriverAcceptance:
      case NotificationEventType.opsPackageBookingDriverAssigned:
      case NotificationEventType.opsPackageBookingDriverAccepted:
      case NotificationEventType.opsPackageBookingDriverAcceptanceFailed:
      case NotificationEventType.opsPackageBookingActivationStarted:
      case NotificationEventType.opsPackageBookingActivationFailed:
      case NotificationEventType.opsPackageBookingCancelled:
      case NotificationEventType.opsPackageBookingRefundedPreExecutionFailure:
      case NotificationEventType.opsPackageBookingCompleted:
      case NotificationEventType.unknown:
        return null;
    }
  }
}
