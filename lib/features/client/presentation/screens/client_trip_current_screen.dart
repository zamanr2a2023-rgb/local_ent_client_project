import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import '../../../../app/config/environment_config.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/app_bottom_sheet.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../driver/domain/entities/driver_location.dart';
import '../../../driver/application/providers/driver_domain_providers.dart';
import '../../../driver/domain/services/driver_marker_motion_interpolator.dart';
import '../../../driver/domain/services/driver_marker_heading_calculator.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_cancellation_quote.dart';
import '../../../trips/domain/entities/trip_driver_contact.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_segment_type.dart';
import '../../../trips/domain/entities/trip_route_segment.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/entities/trip_surcharge_status.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/presentation/providers/critical_trip_action_availability_provider.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../../../trips/presentation/models/trip_completion_route_args.dart';
import '../../../trips/presentation/providers/trip_completion_handoff_provider.dart';
import '../../../trips/presentation/providers/trip_driver_contact_provider.dart';
import '../../../trips/presentation/providers/trip_vehicle_provider.dart';
import '../providers/client_active_trip_provider.dart';
import '../formatters/client_trip_eta_presenter.dart';
import '../formatters/current_trip_map_camera_bounds_builder.dart';
import '../formatters/current_trip_map_driver_location_resolver.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../providers/current_trip_action_provider.dart';
import '../providers/current_trip_driver_location_provider.dart';
import '../providers/current_trip_surcharge_response_controller.dart';
import '../providers/current_trip_route_provider.dart';
import '../services/repeat_trip_request_coordinator.dart';
import '../widgets/trip_driver_info_card.dart';
import '../../../chat/domain/services/trip_chat_availability.dart';

class ClientTripCurrentScreen extends ConsumerStatefulWidget {
  const ClientTripCurrentScreen({super.key});

  @override
  ConsumerState<ClientTripCurrentScreen> createState() {
    return _ClientTripCurrentScreenState();
  }
}

class _ClientTripCurrentScreenState
    extends ConsumerState<ClientTripCurrentScreen> {
  static const TripChatAvailability _tripChatAvailability =
      TripChatAvailability();
  DateTime? _lastSurchargePromptAt;
  bool _isSurchargeSheetOpen = false;
  bool _requestQuickRepeatAfterCancel = false;
  bool _skipAutoDashboardRedirectOnce = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.watch(clientActiveTripProvider);
    final trip = ref.watch(currentTripProvider);
    final canOpenTripChat =
        trip != null && _tripChatAvailability.canOpenForState(trip.state);
    final routeState = ref.watch(currentTripRouteProvider);
    ref.listen<CurrentTripActionState>(currentTripActionProvider, (
      previous,
      next,
    ) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _requestQuickRepeatAfterCancel = false;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
        ref.read(currentTripActionProvider.notifier).clearOutcome();
      }
      if (next.didCancel && next.didCancel != previous?.didCancel) {
        final shouldOpenQuickRepeat =
            _requestQuickRepeatAfterCancel && trip != null;
        _requestQuickRepeatAfterCancel = false;
        if (shouldOpenQuickRepeat) {
          _skipAutoDashboardRedirectOnce = true;
          _startQuickRepeatRequest(
            trip,
            source: 'cancelled_by_client_current_trip',
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.clientTripCurrentCancelSuccess)),
          );
        }
        ref.read(currentTripActionProvider.notifier).clearOutcome();
      }
    });
    ref.listen<TripSurchargeResponseState>(tripSurchargeResponseProvider, (
      previous,
      next,
    ) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.clientTripSurchargeResponseError)),
        );
        ref.read(tripSurchargeResponseProvider.notifier).clearOutcome();
      }
      if (next.didRespond && next.didRespond != previous?.didRespond) {
        final message = next.isApproved ?? false
            ? l10n.clientTripSurchargeApprovedSuccess
            : l10n.clientTripSurchargeRejectedSuccess;
        if (_isSurchargeSheetOpen && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        ref.read(tripSurchargeResponseProvider.notifier).clearOutcome();
      }
    });
    ref.listen<Trip?>(currentTripProvider, (previous, next) {
      if (next == null) {
        if (previous != null && mounted) {
          if (_skipAutoDashboardRedirectOnce) {
            _skipAutoDashboardRedirectOnce = false;
            return;
          }
          final completionSnapshot = ref.read(
            tripCompletionHandoffProvider.select((state) => state[previous.id]),
          );
          if (completionSnapshot != null) {
            developer.log(
              'CRITICAL: Viagem finalizada. A navegar para conclusão do cliente '
              '(trip=${previous.id}).',
              name: 'ClientTripCurrentScreen',
              level: 1000,
            );
            Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.clientTripCompletion,
              (route) => false,
              arguments: TripCompletionRouteArgs(
                tripId: previous.id,
                snapshot: completionSnapshot,
              ),
            );
            return;
          }
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.clientDashboard,
            (route) => false,
          );
        }
        return;
      }
      final surcharge = next.surchargeRequest;
      if (surcharge.status != TripSurchargeStatus.requested ||
          _isSurchargeSheetOpen) {
        return;
      }
      if (surcharge.requestedAt != null &&
          surcharge.requestedAt == _lastSurchargePromptAt) {
        return;
      }
      _lastSurchargePromptAt = surcharge.requestedAt;
      _showSurchargeSheet(context, next);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.clientTripCurrentTitle),
        actions: [
          if (canOpenTripChat)
            IconButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.clientTripChat),
              tooltip: 'Contactar motorista',
              padding: const EdgeInsets.all(AppSpacing.s8),
              icon: const Icon(
                Icons.chat_bubble_outline,
                color: AppColors.textSecondary,
              ),
            ),
          if (canOpenTripChat)
            IconButton(
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.clientTripSupportChat,
              ),
              tooltip: 'Contactar suporte',
              padding: const EdgeInsets.all(AppSpacing.s8),
              icon: const Icon(
                Icons.support_agent_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          IconButton(
            onPressed: () => _handleNavigateToDashboard(context),
            padding: const EdgeInsets.all(AppSpacing.s8),
            icon: const Icon(
              Icons.dashboard_outlined,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      body: trip == null
          ? _EmptyState(
              title: l10n.clientTripCurrentEmptyTitle,
              description: l10n.clientTripCurrentEmptyDescription,
              actionLabel: l10n.clientTripCurrentBackHomeAction,
              onAction: () => _handleNavigateToDashboard(context),
            )
          : _TripBody(
              trip: trip,
              routeState: routeState,
              onCancelIntentChanged: (value) {
                _requestQuickRepeatAfterCancel = value;
              },
            ),
    );
  }

  void _handleNavigateToDashboard(BuildContext context) {
    developer.log(
      'Utilizador navegou da viagem atual para o dashboard do cliente.',
      name: 'ClientTripCurrentScreen',
      level: 1000,
    );
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.clientDashboard, (route) => false);
  }

  void _startQuickRepeatRequest(Trip trip, {required String source}) {
    final prepared = RepeatTripRequestCoordinator(
      ref,
    ).prepareDraftFromTripRoute(trip: trip, source: source);
    if (!prepared) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).clientTripReuseRouteError,
          ),
        ),
      );
      return;
    }
    developer.log(
      'A abrir fluxo rápido de pedido com percurso reaproveitado '
      '(trip=${trip.id}, source=$source).',
      name: 'ClientTripCurrentScreen',
      level: 1000,
    );
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.clientTripTransport, (route) => false);
  }

  Future<void> _showSurchargeSheet(BuildContext context, Trip trip) async {
    if (_isSurchargeSheetOpen) {
      return;
    }
    _isSurchargeSheetOpen = true;
    final l10n = AppLocalizations.of(context);
    final surcharge = trip.surchargeRequest;
    final locale = Localizations.localeOf(context).toString();
    final amountLabel = euroCurrencyFormatter.formatMoney(
      surcharge.amount,
      locale: locale,
    );
    final reason = surcharge.reason?.trim().isNotEmpty ?? false
        ? surcharge.reason!.trim()
        : l10n.clientTripSurchargeReasonUnavailable;
    developer.log(
      'A mostrar aprovação de sobretaxa para a viagem ${trip.id}.',
      name: 'ClientTripCurrentScreen',
    );
    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.s24),
        ),
      ),
      builder: (context) {
        return _SurchargeApprovalSheet(
          title: l10n.clientTripSurchargeApprovalTitle,
          description: l10n.clientTripSurchargeApprovalDescription(
            amountLabel,
            reason,
          ),
          approveLabel: l10n.clientTripSurchargeApprove,
          rejectLabel: l10n.clientTripSurchargeReject,
          trip: trip,
        );
      },
    );
    _isSurchargeSheetOpen = false;
  }
}

class _TripBody extends ConsumerWidget {
  const _TripBody({
    required this.trip,
    required this.routeState,
    required this.onCancelIntentChanged,
  });

  final Trip trip;
  final CurrentTripRouteState routeState;
  final ValueChanged<bool> onCancelIntentChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final statusLabel = _tripStatusLabel(l10n, trip.state);
    final headingCalculator = ref.watch(driverMarkerHeadingCalculatorProvider);
    final canCancelTrip = ref.watch(canCancelTripProvider)(trip.state);
    final isCriticalActionEnabled = ref.watch(
      criticalTripActionAvailabilityProvider,
    );
    final locationAsync = ref.watch(currentTripDriverLocationProvider);
    final actionState = ref.watch(currentTripActionProvider);
    final showExtensionWindowCard =
        _isLegacyExtensionWindowUiEnabled() &&
        trip.state == TripState.extensionWindow;
    final driverContactState = _watchDriverContact(ref, trip);
    final driverContact = driverContactState.maybeWhen(
      data: (contact) => contact,
      orElse: () => null,
    );
    final vehicleState = _watchVehicle(ref, trip);
    final vehicle = vehicleState.maybeWhen(
      data: (value) => value,
      orElse: () => null,
    );
    final driverPhone = driverContact?.phone;
    final isPrePickup = _isPrePickupState(trip.state);
    final routeTitle = isPrePickup
        ? l10n.clientTripCurrentPickupRouteTitle
        : l10n.clientTripCurrentDestinationRouteTitle;
    final route = _resolveRoute(
      routeState,
      isPrePickup
          ? TripRouteSegmentType.driverToPickup
          : TripRouteSegmentType.driverToDestination,
    );
    final locale = Localizations.localeOf(context).toString();
    final distanceFormat = NumberFormat('#0.0', locale);
    final minuteFormat = NumberFormat.decimalPattern(locale);
    final isRouteLoading = routeState.isLoading && route == null;
    final distanceLabel = route == null
        ? (isRouteLoading
              ? l10n.clientTripCurrentRouteLoading
              : l10n.clientTripCurrentRouteUnavailable)
        : '${distanceFormat.format(route.distanceKm)} km';
    final etaLabel = route == null
        ? (isRouteLoading
              ? l10n.clientTripCurrentRouteLoading
              : l10n.clientTripCurrentRouteUnavailable)
        : '${minuteFormat.format(route.durationMinutes)} min';
    final driverName = driverContact?.name.isNotEmpty ?? false
        ? driverContact?.name
        : trip.participants.driverSummary?.displayName;
    final vehicleName = vehicle?.model ?? trip.transportType.name;
    final plateNumber =
        trip.participants.vehicleSummary?.plate ?? vehicle?.plate;
    final driverPhotoUrl =
        driverContact?.photoUrl ?? trip.participants.driverSummary?.photoUrl;
    final vehiclePhotoUrl = vehicle?.photoUrl;
    final showFullMap = _shouldShowFullMap(trip.state);
    final canShowDriverInfo = trip.participants.driverId?.isNotEmpty ?? false;

    return Column(
      children: [
        _StatusBanner(
          statusLabel: statusLabel,
          trip: trip,
          routeState: routeState,
        ),
        Expanded(
          child: Stack(
            children: [
              locationAsync.when(
                data: (location) => _TripMapView(
                  trip: trip,
                  driverLocation: location,
                  routeState: routeState,
                  onRetryRoute: () => ref.invalidate(currentTripRouteProvider),
                  headingCalculator: headingCalculator,
                ),
                loading: () => _TripMapView(
                  trip: trip,
                  driverLocation: null,
                  routeState: routeState,
                  onRetryRoute: () => ref.invalidate(currentTripRouteProvider),
                  headingCalculator: headingCalculator,
                ),
                error: (error, _) => _MapPlaceholder(
                  message: l10n.clientTripCurrentMapError,
                  actionLabel: l10n.retryAction,
                  onAction: () =>
                      ref.invalidate(currentTripDriverLocationProvider),
                ),
              ),
              if (showFullMap)
                Positioned(
                  right: AppSpacing.s16,
                  bottom: AppSpacing.s16,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: AppSpacing.s8,
                    ),
                    child: FloatingActionButton.extended(
                      onPressed: () => _showTripInfoSheet(
                        context: context,
                        l10n: l10n,
                        routeTitle: routeTitle,
                        etaLabel: etaLabel,
                        distanceLabel: distanceLabel,
                        driverName: driverName,
                        vehicleName: vehicleName,
                        plateNumber: plateNumber,
                        canShowDriverInfo: canShowDriverInfo,
                        onViewDriverInfo: () => _showDriverInfoSheet(
                          context,
                          driverName: driverName,
                          driverPhone: driverPhone,
                          vehicleName: vehicleName,
                          plateNumber: plateNumber,
                          driverPhotoUrl: driverPhotoUrl,
                          vehiclePhotoUrl: vehiclePhotoUrl,
                        ),
                        onContactDriver: () =>
                            _handleContactDriver(context, l10n, driverPhone),
                        isCancelling: actionState.isCancelling,
                        canCancelTrip: canCancelTrip && isCriticalActionEnabled,
                        onCancelTrip: () =>
                            _handleCancelTrip(context, ref, trip, l10n),
                      ),
                      icon: const Icon(Icons.info_outline),
                      label: Text(l10n.clientTripCurrentDetailsAction),
                      backgroundColor: AppColors.brand,
                      foregroundColor: AppColors.surface,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (!showFullMap)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TripInfoPanel(
                    routeTitle: routeTitle,
                    etaLabel: etaLabel,
                    distanceLabel: distanceLabel,
                    driverName: driverName,
                    vehicleName: vehicleName,
                    plateNumber: plateNumber,
                    canShowDriverInfo: canShowDriverInfo,
                    onViewDriverInfo: () => _showDriverInfoSheet(
                      context,
                      driverName: driverName,
                      driverPhone: driverPhone,
                      vehicleName: vehicleName,
                      plateNumber: plateNumber,
                      driverPhotoUrl: driverPhotoUrl,
                      vehiclePhotoUrl: vehiclePhotoUrl,
                    ),
                    onContactDriver: () =>
                        _handleContactDriver(context, l10n, driverPhone),
                    isCancelling: actionState.isCancelling,
                    canCancelTrip: canCancelTrip && isCriticalActionEnabled,
                    onCancelTrip: () =>
                        _handleCancelTrip(context, ref, trip, l10n),
                  ),
                  if (showExtensionWindowCard) ...[
                    const SizedBox(height: AppSpacing.s16),
                    _LegacyExtensionWindowDisabledCard(),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _showTripInfoSheet({
    required BuildContext context,
    required AppLocalizations l10n,
    required String routeTitle,
    required String etaLabel,
    required String distanceLabel,
    required String? driverName,
    required String? vehicleName,
    required String? plateNumber,
    required bool canShowDriverInfo,
    required VoidCallback onViewDriverInfo,
    required VoidCallback onContactDriver,
    required bool isCancelling,
    required bool canCancelTrip,
    required VoidCallback onCancelTrip,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.s24),
        ),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: AppSpacing.s24,
            right: AppSpacing.s24,
            top: AppSpacing.s24,
            bottom: AppSpacing.s24 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: _TripInfoPanel(
            routeTitle: routeTitle,
            etaLabel: etaLabel,
            distanceLabel: distanceLabel,
            driverName: driverName,
            vehicleName: vehicleName,
            plateNumber: plateNumber,
            canShowDriverInfo: canShowDriverInfo,
            onViewDriverInfo: onViewDriverInfo,
            onContactDriver: onContactDriver,
            isCancelling: isCancelling,
            canCancelTrip: canCancelTrip,
            onCancelTrip: onCancelTrip,
          ),
        ),
      ),
    );
  }

  TripRouteEstimate? _resolveRoute(
    CurrentTripRouteState routeState,
    TripRouteSegmentType segmentType,
  ) {
    for (var index = 0; index < routeState.segments.length; index += 1) {
      final segment = routeState.segments[index];
      if (segment.type == segmentType) {
        if (routeState.routes.length > index) {
          return routeState.routes[index];
        }
      }
    }
    return null;
  }

  bool _isPrePickupState(TripState state) {
    switch (state) {
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverDeclined:
        return true;
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return false;
    }
  }

  bool _shouldShowFullMap(TripState state) {
    switch (state) {
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return true;
      case TripState.driverAccepted:
      case TripState.driverDeclined:
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return false;
    }
  }

  AsyncValue<Vehicle?> _watchVehicle(WidgetRef ref, Trip trip) {
    return ref.watch(tripVehicleProvider(trip.participants.vehicleId));
  }

  void _showDriverInfoSheet(
    BuildContext context, {
    required String? driverName,
    required String? driverPhone,
    required String? vehicleName,
    required String? plateNumber,
    required String? driverPhotoUrl,
    required String? vehiclePhotoUrl,
  }) {
    developer.log(
      'A abrir detalhes do motorista para a viagem em curso.',
      name: 'ClientTripCurrentScreen',
      level: 1000,
    );
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.s24),
        ),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: TripDriverInfoCard(
            driverName: driverName,
            vehicleName: vehicleName,
            plateNumber: plateNumber,
            driverPhone: driverPhone,
            driverPhotoUrl: driverPhotoUrl,
            vehiclePhotoUrl: vehiclePhotoUrl,
          ),
        ),
      ),
    );
  }

  AsyncValue<TripDriverContact?> _watchDriverContact(WidgetRef ref, Trip trip) {
    final driverId = trip.participants.driverId;
    if (driverId == null || driverId.isEmpty) {
      return const AsyncValue<TripDriverContact?>.data(null);
    }
    return ref.watch(
      tripDriverContactProvider(
        TripDriverContactRequest(tripId: trip.id, driverId: driverId),
      ),
    );
  }

  void _handleContactDriver(
    BuildContext context,
    AppLocalizations l10n,
    String? driverPhone,
  ) {
    if (driverPhone == null || driverPhone.isEmpty) {
      developer.log(
        'Telefone do motorista indisponível.',
        name: 'ClientTripCurrentScreen',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.clientTripCurrentContactDriverUnavailable)),
      );
      return;
    }
    developer.log(
      'A mostrar contacto do motorista.',
      name: 'ClientTripCurrentScreen',
    );
    AppBottomSheet.show(
      context: context,
      title: l10n.clientTripCurrentContactDriverTitle,
      description: l10n.clientTripCurrentContactDriverPhone(driverPhone),
      primaryActionLabel: l10n.clientTripCurrentContactDriverClose,
      onPrimaryAction: () => Navigator.of(context).pop(),
    );
  }

  void _handleCancelTrip(
    BuildContext context,
    WidgetRef ref,
    Trip trip,
    AppLocalizations l10n,
  ) {
    developer.log(
      'A confirmar cancelamento da viagem ${trip.id}.',
      name: 'ClientTripCurrentScreen',
    );
    final isCriticalActionEnabled = ref.read(
      criticalTripActionAvailabilityProvider,
    );
    if (!isCriticalActionEnabled) {
      developer.log(
        'Cancelamento crítico bloqueado por falta de internet para ${trip.id}.',
        name: 'ClientTripCurrentScreen',
        level: 1000,
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.connectivityOfflineTitle)));
      return;
    }
    final quoteFuture = ref.read(getTripCancellationQuoteProvider)(trip);
    showDialog<void>(
      context: context,
      builder: (context) {
        return FutureBuilder<TripCancellationQuote>(
          future: quoteFuture,
          builder: (context, snapshot) {
            final isReady =
                snapshot.connectionState == ConnectionState.done &&
                snapshot.hasData;
            final quote = snapshot.data;
            return AlertDialog(
              title: Text(l10n.clientTripCurrentCancelConfirmTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.clientTripCurrentCancelConfirmDescription),
                  const SizedBox(height: AppSpacing.s12),
                  if (isReady)
                    Text(
                      _formatCancellationFee(context, l10n, quote!),
                      style: AppTypography.bodySmall,
                    )
                  else ...[
                    Row(
                      children: [
                        const SizedBox(
                          width: AppSpacing.s16,
                          height: AppSpacing.s16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            l10n.clientTripCurrentCancelFeeLoading,
                            style: AppTypography.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.clientTripCurrentCancelConfirmDismiss),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: isReady
                          ? () {
                              developer.log(
                                'Cliente cancelou viagem ${trip.id} '
                                'e pediu repetição rápida.',
                                name: 'ClientTripCurrentScreen',
                                level: 1000,
                              );
                              onCancelIntentChanged(true);
                              Navigator.of(context).pop();
                              ref
                                  .read(currentTripActionProvider.notifier)
                                  .cancelTrip(
                                    tripId: trip.id,
                                    quote: quote!,
                                    tripState: trip.state,
                                  );
                            }
                          : null,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.clientTripCancelAndRepeatAction),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isReady
                          ? () {
                              onCancelIntentChanged(false);
                              Navigator.of(context).pop();
                              ref
                                  .read(currentTripActionProvider.notifier)
                                  .cancelTrip(
                                    tripId: trip.id,
                                    quote: quote!,
                                    tripState: trip.state,
                                  );
                            }
                          : null,
                      icon: const Icon(Icons.close_rounded),
                      label: Text(l10n.clientTripCurrentCancelConfirmAction),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: AppColors.surface,
                        disabledBackgroundColor: AppColors.border,
                        disabledForegroundColor: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatCancellationFee(
    BuildContext context,
    AppLocalizations l10n,
    TripCancellationQuote quote,
  ) {
    if (quote.isFree) {
      return l10n.clientTripCurrentCancelFeeFree;
    }
    final locale = Localizations.localeOf(context).toString();
    final formatted = euroCurrencyFormatter.formatMoney(
      quote.fee,
      locale: locale,
    );
    if (quote.isNoShow) {
      return l10n.clientTripCurrentCancelNoShowFeeLabel(formatted);
    }
    return l10n.clientTripCurrentCancelFeeLabel(formatted);
  }
}

bool _isLegacyExtensionWindowUiEnabled() {
  return false;
}

class _LegacyExtensionWindowDisabledCard extends StatelessWidget {
  const _LegacyExtensionWindowDisabledCard();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class _TripMapView extends StatefulWidget {
  const _TripMapView({
    required this.trip,
    required this.driverLocation,
    required this.routeState,
    required this.onRetryRoute,
    required this.headingCalculator,
  });

  final Trip trip;
  final DriverLocation? driverLocation;
  final CurrentTripRouteState routeState;
  final VoidCallback onRetryRoute;
  final DriverMarkerHeadingCalculator headingCalculator;

  @override
  State<_TripMapView> createState() => _TripMapViewState();
}

class _TripMapViewState extends State<_TripMapView> {
  static const _driverMarkerInterpolationTick = Duration(milliseconds: 90);
  static const _driverMarkerMotionInterpolator =
      DriverMarkerMotionInterpolator();
  static const _cameraBoundsBuilder = CurrentTripMapCameraBoundsBuilder();
  static const _driverLocationResolver = CurrentTripMapDriverLocationResolver();

  GoogleMapController? _mapController;
  Marker? _driverMarker;
  DriverLocation? _lastObservedDriverLocation;
  DriverLocation? _displayDriverLocation;
  Set<Polyline> _polylines = const <Polyline>{};
  String? _lastPolylineSignature;
  String? _lastFittedCameraContextSignature;
  bool _hasPendingCameraFit = false;
  BitmapDescriptor? _driverMarkerIcon;
  bool _isLoadingDriverIcon = false;
  BitmapDescriptor? _destinationMarkerIcon;
  bool _isLoadingDestinationIcon = false;
  Timer? _driverMarkerAnimationTimer;

  @override
  void initState() {
    super.initState();
    _lastObservedDriverLocation = widget.driverLocation;
    _displayDriverLocation = _resolveDisplayDriverLocation(
      widget.driverLocation,
    );
    _refreshDriverMarker(_displayDriverLocation);
    _recomputePolylinesIfNeeded();
    _fitRouteBoundsIfNeeded();
  }

  @override
  void dispose() {
    _driverMarkerAnimationTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDriverMarkerIconIfNeeded();
    _loadDestinationMarkerIconIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _TripMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final didTripContextChange =
        oldWidget.trip.id != widget.trip.id ||
        oldWidget.trip.state != widget.trip.state;
    if (didTripContextChange ||
        !_sameDriverLocation(
          _lastObservedDriverLocation,
          widget.driverLocation,
        )) {
      _lastObservedDriverLocation = widget.driverLocation;
      _updateDriverMarkerMotion(
        _resolveDisplayDriverLocation(widget.driverLocation),
      );
    }
    _recomputePolylinesIfNeeded();
    _fitRouteBoundsIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
      return _MapPlaceholder(message: l10n.clientTripCurrentMapMissingKey);
    }
    final pickup = LatLng(
      widget.trip.pickup.latitude,
      widget.trip.pickup.longitude,
    );
    final destination = LatLng(
      widget.trip.destination.latitude,
      widget.trip.destination.longitude,
    );
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: pickup,
        infoWindow: InfoWindow(
          title: l10n.clientDashboardCurrentTripPickupLabel,
        ),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: destination,
        icon: _destinationMarkerIcon ?? BitmapDescriptor.defaultMarker,
        infoWindow: InfoWindow(
          title: l10n.clientDashboardCurrentTripDestinationLabel,
        ),
      ),
    };
    if (_driverMarker != null) {
      markers.add(_driverMarker!);
    }
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          markers: markers,
          polylines: _polylines,
          onMapCreated: _handleMapCreated,
        ),
        if (widget.routeState.isLoading && widget.routeState.routes.isEmpty)
          _MapOverlayMessage(message: l10n.clientTripCurrentMapLoadingMessage),
        if (widget.routeState.errorMessage != null &&
            widget.routeState.routes.isEmpty)
          _MapOverlayMessage(
            message: widget.routeState.errorMessage!,
            actionLabel: AppLocalizations.of(context).retryAction,
            onAction: widget.onRetryRoute,
          ),
      ],
    );
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController?.dispose();
    _mapController = controller;
    _fitRouteBoundsIfNeeded();
  }

  void _refreshDriverMarker(DriverLocation? driverLocation) {
    if (driverLocation == null) {
      _driverMarker = null;
      return;
    }
    final l10n = AppLocalizations.of(context);
    _driverMarker = Marker(
      markerId: const MarkerId('driver'),
      position: LatLng(driverLocation.latitude, driverLocation.longitude),
      icon: _driverMarkerIcon ?? BitmapDescriptor.defaultMarker,
      flat: true,
      anchor: const Offset(0.5, 0.5),
      rotation: widget.headingCalculator.toMapRotation(driverLocation),
      infoWindow: InfoWindow(title: l10n.clientTripCurrentDriverLabel),
    );
    developer.log(
      'Driver marker updated (heading: ${driverLocation.heading}, rotation: ${widget.headingCalculator.toMapRotation(driverLocation)}).',
      name: '_TripMapView',
    );
  }

  void _updateDriverMarkerMotion(DriverLocation? nextLocation) {
    final currentLocation = _displayDriverLocation;
    _driverMarkerAnimationTimer?.cancel();
    _driverMarkerAnimationTimer = null;
    if (nextLocation == null) {
      if (currentLocation != null) {
        developer.log(
          'Localização do motorista indisponível. A manter último marker conhecido para a viagem ${widget.trip.id}.',
          name: '_TripMapView',
        );
        _refreshDriverMarker(currentLocation);
        return;
      }
      _refreshDriverMarker(null);
      return;
    }
    if (currentLocation == null ||
        !_driverMarkerMotionInterpolator.shouldAnimate(
          from: currentLocation,
          to: nextLocation,
        )) {
      _displayDriverLocation = nextLocation;
      _refreshDriverMarker(nextLocation);
      return;
    }
    final animationDuration = _driverMarkerMotionInterpolator.recommendDuration(
      from: currentLocation,
      to: nextLocation,
    );
    final startedAt = DateTime.now();
    _driverMarkerAnimationTimer = Timer.periodic(
      _driverMarkerInterpolationTick,
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        final elapsed = DateTime.now().difference(startedAt);
        final progress =
            elapsed.inMilliseconds / animationDuration.inMilliseconds;
        if (progress >= 1) {
          timer.cancel();
          setState(() {
            _displayDriverLocation = nextLocation;
            _refreshDriverMarker(nextLocation);
          });
          return;
        }
        final interpolatedLocation = _driverMarkerMotionInterpolator
            .interpolate(
              from: currentLocation,
              to: nextLocation,
              progress: progress,
            );
        setState(() {
          _displayDriverLocation = interpolatedLocation;
          _refreshDriverMarker(interpolatedLocation);
        });
      },
    );
  }

  bool _sameDriverLocation(DriverLocation? first, DriverLocation? second) {
    if (first == null && second == null) {
      return true;
    }
    if (first == null || second == null) {
      return false;
    }
    return first.latitude == second.latitude &&
        first.longitude == second.longitude &&
        first.heading == second.heading;
  }

  Future<void> _loadDriverMarkerIconIfNeeded() async {
    if (_driverMarkerIcon != null || _isLoadingDriverIcon) {
      return;
    }
    _isLoadingDriverIcon = true;
    try {
      final configuration = createLocalImageConfiguration(context);
      final icon = await BitmapDescriptor.asset(
        configuration,
        'assets/icons/car_top.png',
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _driverMarkerIcon = icon;
        _isLoadingDriverIcon = false;
        _refreshDriverMarker(_displayDriverLocation ?? widget.driverLocation);
      });
      developer.log('Driver marker icon loaded.', name: '_TripMapView');
    } catch (error, stackTrace) {
      _isLoadingDriverIcon = false;
      developer.log(
        'Failed to load driver marker icon.',
        name: '_TripMapView',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _loadDestinationMarkerIconIfNeeded() async {
    if (_destinationMarkerIcon != null || _isLoadingDestinationIcon) {
      return;
    }
    _isLoadingDestinationIcon = true;
    try {
      final configuration = createLocalImageConfiguration(context);
      final icon = await _loadResizedMarker(
        configuration,
        assetPath: 'assets/icons/race-flag-100.png',
        targetWidth: 48,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _destinationMarkerIcon = icon;
        _isLoadingDestinationIcon = false;
      });
    } catch (error, stackTrace) {
      _isLoadingDestinationIcon = false;
      developer.log(
        'Failed to load destination marker icon.',
        name: '_TripMapView',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<BitmapDescriptor> _loadResizedMarker(
    ImageConfiguration configuration, {
    required String assetPath,
    required int targetWidth,
  }) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: targetWidth,
    );
    final frame = await codec.getNextFrame();
    final bytes = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) {
      return BitmapDescriptor.defaultMarker;
    }
    return BitmapDescriptor.bytes(bytes.buffer.asUint8List());
  }

  Set<Polyline> _buildPolylines(
    List<TripRouteEstimate> routes,
    List<TripRouteSegment> segments,
  ) {
    if (routes.isEmpty) {
      return const {};
    }
    final polylines = <Polyline>{};
    for (var index = 0; index < routes.length; index += 1) {
      final route = routes[index];
      final segmentType = index < segments.length ? segments[index].type : null;
      final color = segmentType == TripRouteSegmentType.pickupToDestination
          ? AppColors.textSecondary
          : AppColors.brand;
      polylines.add(
        Polyline(
          polylineId: PolylineId('route_$index'),
          points: route.polylinePoints
              .map((point) => LatLng(point.latitude, point.longitude))
              .toList(),
          color: color,
          width: 4,
        ),
      );
    }
    return polylines;
  }

  void _recomputePolylinesIfNeeded() {
    final signature = _buildRouteSignature(
      widget.routeState.routes,
      widget.routeState.segments,
    );
    if (signature == _lastPolylineSignature) {
      return;
    }
    _lastPolylineSignature = signature;
    _polylines = _buildPolylines(
      widget.routeState.routes,
      widget.routeState.segments,
    );
    if (_polylines.isEmpty) {
      _lastFittedCameraContextSignature = null;
      _hasPendingCameraFit = false;
    }
    developer.log(
      'Polylines recalculadas para viagem ${widget.trip.id} (assinatura: $signature).',
      name: '_TripMapView',
    );
  }

  void _fitRouteBoundsIfNeeded() {
    if (_polylines.isEmpty) {
      return;
    }
    final routeSignature = _lastPolylineSignature;
    if (routeSignature == null) {
      return;
    }
    final cameraContextSignature = _buildCameraContextSignature();
    if (cameraContextSignature == _lastFittedCameraContextSignature &&
        !_hasPendingCameraFit) {
      return;
    }
    if (_mapController == null) {
      _hasPendingCameraFit = true;
      developer.log(
        'Fit da câmara adiado até o mapa estar pronto '
        '(contexto: $cameraContextSignature, rota: $routeSignature).',
        name: '_TripMapView',
      );
      return;
    }
    final bounds = _cameraBoundsBuilder(
      trip: widget.trip,
      driverLocation: _displayDriverLocation,
      routes: widget.routeState.routes,
      segments: widget.routeState.segments,
    );
    _lastFittedCameraContextSignature = cameraContextSignature;
    _hasPendingCameraFit = false;
    developer.log(
      'Ajustar câmara para contexto ativo da viagem ${widget.trip.id} '
      '(contexto: $cameraContextSignature, rota: $routeSignature).',
      name: '_TripMapView',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, AppSpacing.s48),
      );
    });
  }

  DriverLocation? _resolveDisplayDriverLocation(DriverLocation? location) {
    final resolvedLocation = _driverLocationResolver(
      trip: widget.trip,
      location: location,
    );
    if (_driverLocationResolver.shouldLogSnap(
      rawLocation: location,
      resolvedLocation: resolvedLocation,
    )) {
      developer.log(
        'Localização parada do motorista ajustada visualmente para a recolha '
        '(trip=${widget.trip.id}, raw=${location!.latitude},${location.longitude}, '
        'pickup=${widget.trip.pickup.latitude},${widget.trip.pickup.longitude}).',
        name: '_TripMapView',
      );
    }
    return resolvedLocation;
  }

  String _buildCameraContextSignature() {
    final routeTarget = _isMapPrePickupState(widget.trip.state)
        ? TripRouteSegmentType.driverToPickup
        : TripRouteSegmentType.driverToDestination;
    return '${widget.trip.id}:${widget.trip.state.name}:${routeTarget.name}';
  }

  bool _isMapPrePickupState(TripState state) {
    switch (state) {
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverDeclined:
        return true;
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return false;
    }
  }

  String _buildRouteSignature(
    List<TripRouteEstimate> routes,
    List<TripRouteSegment> segments,
  ) {
    if (routes.isEmpty) {
      return 'empty';
    }
    final signature = StringBuffer();
    for (var index = 0; index < routes.length; index += 1) {
      final route = routes[index];
      final segmentType = index < segments.length
          ? segments[index].type.name
          : 'none';
      final points = route.polylinePoints;
      signature
        ..write('|')
        ..write(segmentType)
        ..write(':')
        ..write(points.length);
      if (points.isNotEmpty) {
        final first = points.first;
        final last = points.last;
        signature
          ..write(':')
          ..write(first.latitude)
          ..write(',')
          ..write(first.longitude)
          ..write('>')
          ..write(last.latitude)
          ..write(',')
          ..write(last.longitude);
      }
    }
    return signature.toString();
  }
}

class _TripInfoPanel extends StatelessWidget {
  const _TripInfoPanel({
    required this.routeTitle,
    required this.etaLabel,
    required this.distanceLabel,
    required this.driverName,
    required this.vehicleName,
    required this.plateNumber,
    required this.canShowDriverInfo,
    required this.onViewDriverInfo,
    required this.onContactDriver,
    required this.isCancelling,
    required this.canCancelTrip,
    required this.onCancelTrip,
  });

  final String routeTitle;
  final String etaLabel;
  final String distanceLabel;
  final String? driverName;
  final String? vehicleName;
  final String? plateNumber;
  final bool canShowDriverInfo;
  final VoidCallback onViewDriverInfo;
  final VoidCallback onContactDriver;
  final bool isCancelling;
  final bool canCancelTrip;
  final VoidCallback onCancelTrip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resolvedDriverName = _resolveField(
      driverName,
      l10n.clientTripCurrentDriverInfoUnavailable,
    );
    final resolvedVehicleName = _resolveField(
      vehicleName,
      l10n.clientTripCurrentDriverInfoUnavailable,
    );
    final resolvedPlate = _resolveField(
      plateNumber,
      l10n.clientTripCurrentDriverInfoUnavailable,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(routeTitle, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: _InfoMetric(
                  label: l10n.clientTripCurrentPickupEtaLabel,
                  value: etaLabel,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _InfoMetric(
                  label: l10n.clientTripCurrentPickupDistanceLabel,
                  value: distanceLabel,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            l10n.clientTripCurrentDriverInfoTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.clientTripCurrentDriverName(resolvedDriverName),
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.clientTripCurrentVehicleName(resolvedVehicleName),
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.clientTripCurrentVehiclePlate(resolvedPlate),
            style: AppTypography.bodySmall,
          ),
          if (canShowDriverInfo) ...[
            const SizedBox(height: AppSpacing.s12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onViewDriverInfo,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.s8),
                  ),
                ),
                child: Text(
                  l10n.clientTripCurrentDriverInfoAction,
                  style: AppTypography.bodySmall,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          AppPrimaryButton(
            label: l10n.clientTripCurrentContactDriverButton,
            onPressed: onContactDriver,
          ),
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: canCancelTrip && !isCancelling ? onCancelTrip : null,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.s8),
                ),
              ),
              child: isCancelling
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      l10n.clientTripCurrentCancelButton,
                      style: AppTypography.title,
                    ),
            ),
          ),
          if (!canCancelTrip) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.clientTripCurrentCancelUnavailable,
              style: AppTypography.caption,
            ),
          ],
        ],
      ),
    );
  }

  String _resolveField(String? value, String fallback) {
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }
    return value.trim();
  }
}

class _InfoMetric extends StatelessWidget {
  const _InfoMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: AppSpacing.s4),
        Text(
          value,
          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.statusLabel,
    required this.trip,
    required this.routeState,
  });

  final String statusLabel;
  final Trip trip;
  final CurrentTripRouteState routeState;
  static const ClientTripEtaPresenter _etaPresenter = ClientTripEtaPresenter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final etaLabel = _etaPresenter.present(
      state: trip.state,
      hasAssignedDriver: trip.participants.driverId?.isNotEmpty ?? false,
      routeState: routeState,
      locale: Localizations.localeOf(context).toString(),
      copy: ClientTripEtaCopy(
        pickupReady: l10n.clientTripEtaPickupReady,
        pickupLoading: l10n.clientTripEtaPickupLoading,
        pickupUnavailable: l10n.clientTripEtaPickupUnavailable,
        destinationReady: l10n.clientTripEtaDestinationReady,
        destinationLoading: l10n.clientTripEtaDestinationLoading,
        destinationUnavailable: l10n.clientTripEtaDestinationUnavailable,
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s24,
        vertical: AppSpacing.s16,
      ),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            statusLabel,
            style: AppTypography.title.copyWith(color: AppColors.brand),
          ),
          if (etaLabel != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(etaLabel, style: AppTypography.caption),
          ],
        ],
      ),
    );
  }
}

class _SurchargeApprovalSheet extends ConsumerWidget {
  const _SurchargeApprovalSheet({
    required this.title,
    required this.description,
    required this.approveLabel,
    required this.rejectLabel,
    required this.trip,
  });

  final String title;
  final String description;
  final String approveLabel;
  final String rejectLabel;
  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final responseState = ref.watch(tripSurchargeResponseProvider);
    final controller = ref.read(tripSurchargeResponseProvider.notifier);
    final isCriticalActionEnabled = ref.watch(
      criticalTripActionAvailabilityProvider,
    );
    final isLoading = responseState.isSubmitting;

    return AnimatedPadding(
      duration: AppMotion.regular,
      curve: AppMotion.standardCurve,
      padding: EdgeInsets.only(
        left: AppSpacing.s24,
        right: AppSpacing.s24,
        top: AppSpacing.s24,
        bottom: AppSpacing.s24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.headline),
          const SizedBox(height: AppSpacing.s8),
          Text(description, style: AppTypography.body),
          const SizedBox(height: AppSpacing.s24),
          AppPrimaryButton(
            label: approveLabel,
            onPressed: isLoading || !isCriticalActionEnabled
                ? null
                : () {
                    controller.respond(trip: trip, isApproved: true);
                  },
          ),
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: isLoading || !isCriticalActionEnabled
                  ? null
                  : () {
                      controller.respond(trip: trip, isApproved: false);
                    },
              child: Text(rejectLabel),
            ),
          ),
          if (isLoading) ...[
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                const SizedBox(
                  width: AppSpacing.s16,
                  height: AppSpacing.s16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  AppLocalizations.of(context).clientTripSurchargeSubmitting,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.body,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.s12),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MapOverlayMessage extends StatelessWidget {
  const _MapOverlayMessage({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: AppSpacing.s16,
      left: AppSpacing.s16,
      right: AppSpacing.s16,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.s12),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.s8),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s12),
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppTypography.body,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.s16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

String _tripStatusLabel(AppLocalizations l10n, TripState state) {
  switch (state) {
    case TripState.requested:
      return l10n.clientDashboardCurrentTripStatusRequested;
    case TripState.driverAssignedWaitingAcceptance:
      return l10n.clientDashboardCurrentTripStatusDriverAssigned;
    case TripState.driverAccepted:
      return l10n.clientDashboardCurrentTripStatusDriverAccepted;
    case TripState.driverDeclined:
      return l10n.clientDashboardCurrentTripStatusDriverDeclined;
    case TripState.driverEnRoute:
      return l10n.clientDashboardCurrentTripStatusDriverEnRoute;
    case TripState.driverArrived:
      return l10n.clientDashboardCurrentTripStatusDriverArrived;
    case TripState.inTrip:
      return l10n.clientDashboardCurrentTripStatusInTrip;
    case TripState.arrivedDestination:
      return l10n.clientDashboardCurrentTripStatusArrivedDestination;
    case TripState.extensionWindow:
      return l10n.clientDashboardCurrentTripStatusExtensionWindow;
    case TripState.cancelledByClient:
      return l10n.clientDashboardCurrentTripStatusCancelledByClient;
    case TripState.cancelledByDriver:
      return l10n.clientDashboardCurrentTripStatusCancelledByDriver;
    case TripState.noShow:
      return l10n.clientDashboardCurrentTripStatusNoShow;
    case TripState.completed:
      return l10n.clientDashboardCurrentTripStatusCompleted;
    case TripState.chargeApplied:
      return l10n.clientDashboardCurrentTripStatusChargeApplied;
    case TripState.noDriversAvailable:
      return l10n.clientDashboardCurrentTripStatusNoDriversAvailable;
  }
}
