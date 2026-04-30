import 'dart:async';
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/providers/local_notification_service_provider.dart';
import '../../../../app/presentation/navigation/app_navigator_key.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/notification_event.dart';
import '../../domain/entities/notification_event_type.dart';
import '../../application/providers/notification_domain_providers.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../../../chat/presentation/providers/active_chat_thread_provider.dart';

class NotificationBannerListener extends ConsumerStatefulWidget {
  const NotificationBannerListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NotificationBannerListener> createState() {
    return _NotificationBannerListenerState();
  }
}

class _NotificationBannerListenerState
    extends ConsumerState<NotificationBannerListener> {
  StreamSubscription<NotificationEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = ref
        .read(listenNotificationEventsProvider)()
        .listen(_handleEvent, onError: _handleError);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _handleEvent(NotificationEvent event) {
    if (!mounted) {
      return;
    }
    if (_isActiveChatEvent(event)) {
      debugPrint(
        'NotificationBannerListener: notificação de chat suprimida '
        'porque a thread já está aberta.',
      );
      return;
    }

    final unfulfilledReason = event.data['unfulfilledReason']?.toString();
    final isNoDriverAvailabilityReason = _isNoDriverAvailabilityReason(
      unfulfilledReason,
    );
    if (event.type == NotificationEventType.clientTripUnfulfilled &&
        isNoDriverAvailabilityReason) {
      debugPrint(
        'CRITICAL NotificationBannerListener: evento de viagem não '
        'concluída. type=${event.type.name} reason=$unfulfilledReason',
      );
      ref.read(currentTripProvider.notifier).clear();
      final navigator = AppNavigatorKey.root.currentState;
      if (navigator == null) {
        debugPrint(
          'NotificationBannerListener: Navigator indisponível; '
          'redirecionamento ignorado.',
        );
      } else {
        navigator.pushNamedAndRemoveUntil(
          AppRoutes.clientDashboard,
          (route) => false,
        );
      }
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      debugPrint('NotificationBannerListener: ScaffoldMessenger indisponível.');
      return;
    }

    final banner = _resolveBanner(context, event);
    if (banner == null) {
      debugPrint(
        'NotificationBannerListener: notificação ignorada (sem conteúdo).',
      );
      return;
    }

    debugPrint('NotificationBannerListener: a mostrar banner de notificação.');
    unawaited(
      ref
          .read(localNotificationServiceProvider)
          .show(
            title: banner.title,
            body: banner.message,
          ),
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(AppSpacing.s16),
          content: _NotificationBannerContent(
            title: banner.title,
            message: banner.message,
          ),
        ),
      );
  }

  void _handleError(Object error, StackTrace stackTrace) {
    debugPrint('NotificationBannerListener: erro ao escutar notificações.');
    debugPrint('$error');
    debugPrintStack(stackTrace: stackTrace);
  }

  bool _isActiveChatEvent(NotificationEvent event) {
    switch (event.type) {
      case NotificationEventType.clientSupportChatMessage:
      case NotificationEventType.clientTripChatMessage:
      case NotificationEventType.driverTripChatMessage:
      case NotificationEventType.opsChatMessage:
      case NotificationEventType.opsSupportTicket:
        final threadId = event.data['threadId']?.trim();
        final activeThreadId = ref.read(activeChatThreadProvider)?.trim();
        return threadId != null &&
            threadId.isNotEmpty &&
            activeThreadId != null &&
            activeThreadId == threadId;
      case NotificationEventType.driverNewTripAssigned:
      case NotificationEventType.driverClientExtensionRequested:
      case NotificationEventType.clientDriverAssigned:
      case NotificationEventType.clientDriverArrived:
      case NotificationEventType.clientTripUnfulfilled:
      case NotificationEventType.clientTripCompletedCharged:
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
        return false;
    }
  }

  NotificationBannerContent? _resolveBanner(
    BuildContext context,
    NotificationEvent event,
  ) {
    final l10n = AppLocalizations.of(context);
    switch (event.type) {
      case NotificationEventType.driverNewTripAssigned:
        return NotificationBannerContent(
          title: l10n.notificationDriverNewTripTitle,
          message: l10n.notificationDriverNewTripBody,
        );
      case NotificationEventType.driverClientExtensionRequested:
        return NotificationBannerContent(
          title: l10n.notificationDriverExtensionTitle,
          message: l10n.notificationDriverExtensionBody,
        );
      case NotificationEventType.clientDriverAssigned:
        return NotificationBannerContent(
          title: l10n.notificationClientDriverAssignedTitle,
          message: l10n.notificationClientDriverAssignedBody,
        );
      case NotificationEventType.clientDriverArrived:
        return NotificationBannerContent(
          title: l10n.notificationClientDriverArrivedTitle,
          message: l10n.notificationClientDriverArrivedBody,
        );
      case NotificationEventType.clientTripUnfulfilled:
        if (_isNoDriverAvailabilityReason(
          event.data['unfulfilledReason']?.toString(),
        )) {
          return NotificationBannerContent(
            title: l10n.notificationClientTripUnfulfilledNoDriversTitle,
            message: l10n.notificationClientTripUnfulfilledNoDriversBody,
          );
        }
        return NotificationBannerContent(
          title: l10n.notificationClientTripUnfulfilledTitle,
          message: l10n.notificationClientTripUnfulfilledBody,
        );
      case NotificationEventType.clientTripCompletedCharged:
        return NotificationBannerContent(
          title: l10n.notificationClientTripCompletedTitle,
          message: l10n.notificationClientTripCompletedBody,
        );
      case NotificationEventType.clientSupportChatMessage:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Nova mensagem de suporte',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage: 'Recebeu uma nova mensagem no chat de suporte.',
          ),
        );
      case NotificationEventType.clientTripChatMessage:
      case NotificationEventType.driverTripChatMessage:
      case NotificationEventType.opsChatMessage:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Nova mensagem no chat',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage: 'Recebeu uma nova mensagem numa conversa ativa.',
          ),
        );
      case NotificationEventType.opsSupportTicket:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Novo ticket de suporte',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage: 'Existe um novo pedido de suporte para acompanhar.',
          ),
        );
      case NotificationEventType.clientPackageBookingPendingApproval:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Booking em aprovação',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage:
                'A sua compra foi registada e aguarda validação da equipa.',
          ),
        );
      case NotificationEventType.clientPackageBookingApproved:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Booking aprovado',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage:
                'O seu package foi aprovado e seguirá para preparação operacional.',
          ),
        );
      case NotificationEventType.clientPackageBookingCancelled:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Booking cancelado',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage:
                'O booking do package foi cancelado. Consulte os detalhes para ver o motivo.',
          ),
        );
      case NotificationEventType
          .clientPackageBookingRefundedPreExecutionFailure:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Reembolso processado',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage:
                'O package não pôde avançar operacionalmente e foi reembolsado.',
          ),
        );
      case NotificationEventType.clientPackageOperationalUpdate:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Atualização do package',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage:
                'Existe uma nova atualização operacional no seu package.',
          ),
        );
      case NotificationEventType.driverPackageBookingAcceptanceRequested:
      case NotificationEventType.driverPackageBookingAssigned:
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Novo pedido de package',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage:
                'Existe uma nova ação operacional de package para rever.',
          ),
        );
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
        return NotificationBannerContent(
          title: _fallbackTitle(
            event,
            defaultTitle: 'Atualização operacional de package',
          ),
          message: _fallbackMessage(
            event,
            defaultMessage:
                'Existe uma nova atualização operacional numa compra de package.',
          ),
        );
      case NotificationEventType.unknown:
        if (event.hasFallbackContent) {
          return NotificationBannerContent(
            title: event.title ?? l10n.notificationGenericTitle,
            message: event.body ?? l10n.notificationGenericBody,
          );
        }
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  bool _isNoDriverAvailabilityReason(String? reason) {
    if (reason == null || reason.isEmpty) {
      return false;
    }
    return reason == 'no_drivers' ||
        reason == 'no_available_drivers_status' ||
        reason.startsWith('no_locations_within_') ||
        reason.startsWith('no_available_drivers_near_pickup_within_') ||
        reason == 'no_vehicle_assignment_for_nearby_drivers' ||
        reason == 'nearby_drivers_busy' ||
        reason == 'nearby_drivers_with_reservation_conflict' ||
        reason == 'nearby_drivers_reserved_in_batch' ||
        reason == 'no_assignable_driver_vehicle_candidate' ||
        reason == 'no_remaining_available_drivers';
  }

  String _fallbackTitle(
    NotificationEvent event, {
    required String defaultTitle,
  }) {
    final title = event.title?.trim();
    if (title == null || title.isEmpty) {
      return defaultTitle;
    }
    return title;
  }

  String _fallbackMessage(
    NotificationEvent event, {
    required String defaultMessage,
  }) {
    final body = event.body?.trim();
    if (body == null || body.isEmpty) {
      return defaultMessage;
    }
    return body;
  }
}

class NotificationBannerContent {
  const NotificationBannerContent({required this.title, required this.message});

  final String title;
  final String message;
}

class _NotificationBannerContent extends StatelessWidget {
  const _NotificationBannerContent({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(message, style: textTheme.bodySmall),
      ],
    );
  }
}
