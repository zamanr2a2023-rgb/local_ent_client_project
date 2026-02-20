import 'dart:async';
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/notification_event.dart';
import '../../domain/entities/notification_event_type.dart';
import '../../application/providers/notification_domain_providers.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';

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
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.clientDashboard, (route) => false);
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
      case NotificationEventType.clientReservationReminder:
        return NotificationBannerContent(
          title: event.title ?? l10n.notificationClientReservationReminderTitle,
          message: event.body ?? _resolveReservationReminderBody(l10n, event),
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

  String _resolveReservationReminderBody(
    AppLocalizations l10n,
    NotificationEvent event,
  ) {
    final seriesName = event.data['seriesName']?.trim();
    final safeSeriesName = (seriesName == null || seriesName.isEmpty)
        ? 'agendada'
        : seriesName;
    final stage = event.data['stage']?.trim().toLowerCase();
    if (stage == 'start') {
      return l10n.notificationClientReservationReminderStartBody(
        safeSeriesName,
      );
    }
    final offsetRaw = event.data['offsetMinutes'];
    final offset = int.tryParse(offsetRaw ?? '');
    if (offset != null && offset > 0) {
      return l10n.notificationClientReservationReminderBeforeBody(
        safeSeriesName,
        offset,
      );
    }
    return l10n.notificationClientReservationReminderGenericBody(
      safeSeriesName,
    );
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
