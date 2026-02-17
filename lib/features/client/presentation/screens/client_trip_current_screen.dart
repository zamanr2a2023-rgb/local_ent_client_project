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
import '../../../driver/domain/services/driver_marker_heading_calculator.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../trips/domain/entities/geo_bounds.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_cancellation_quote.dart';
import '../../../trips/domain/entities/trip_driver_contact.dart';
import '../../../trips/domain/entities/trip_extension_status.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_segment_type.dart';
import '../../../trips/domain/entities/trip_route_segment.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/entities/trip_surcharge_status.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/presentation/providers/critical_trip_action_availability_provider.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../../../trips/presentation/providers/extension_window_countdown_provider.dart';
import '../../../trips/presentation/providers/trip_driver_contact_provider.dart';
import '../../../trips/presentation/providers/trip_vehicle_provider.dart';
import '../providers/client_active_trip_provider.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../providers/current_trip_action_provider.dart';
import '../providers/current_trip_driver_location_provider.dart';
import '../providers/current_trip_extension_request_controller.dart';
import '../providers/current_trip_surcharge_response_controller.dart';
import '../providers/current_trip_route_provider.dart';
import '../widgets/trip_driver_info_card.dart';

const bool _enableExtensionWindowPhase = false;

class ClientTripCurrentScreen extends ConsumerStatefulWidget {
  const ClientTripCurrentScreen({super.key});

  @override
  ConsumerState<ClientTripCurrentScreen> createState() {
    return _ClientTripCurrentScreenState();
  }
}

class _ClientTripCurrentScreenState
    extends ConsumerState<ClientTripCurrentScreen> {
  GoogleMapController? _mapController;
  DateTime? _lastSurchargePromptAt;
  bool _isSurchargeSheetOpen = false;
  GeoBounds? _lastRouteBounds;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.watch(clientActiveTripProvider);
    final trip = ref.watch(currentTripProvider);
    final routeState = ref.watch(currentTripRouteProvider);
    _fitRouteIfNeeded(routeState.routeBounds);
    ref.listen<CurrentTripActionState>(currentTripActionProvider, (
      previous,
      next,
    ) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
        ref.read(currentTripActionProvider.notifier).clearOutcome();
      }
      if (next.didCancel && next.didCancel != previous?.didCancel) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.clientTripCurrentCancelSuccess)),
        );
        ref.read(currentTripProvider.notifier).clear();
        ref.read(currentTripActionProvider.notifier).clearOutcome();
      }
    });
    ref.listen<TripExtensionRequestState>(tripExtensionRequestProvider, (
      previous,
      next,
    ) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.clientTripExtensionRequestError)),
        );
        ref.read(tripExtensionRequestProvider.notifier).clearOutcome();
      }
      if (next.didRequest && next.didRequest != previous?.didRequest) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.clientTripExtensionRequestSuccess)),
        );
        ref.read(tripExtensionRequestProvider.notifier).clearOutcome();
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
            )
          : _TripBody(
              trip: trip,
              routeState: routeState,
              onMapCreated: (controller) => _mapController = controller,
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

  void _fitRouteIfNeeded(GeoBounds? routeBounds) {
    if (routeBounds == null || _mapController == null) {
      return;
    }
    if (_lastRouteBounds != null &&
        _lastRouteBounds!.minLat == routeBounds.minLat &&
        _lastRouteBounds!.maxLat == routeBounds.maxLat &&
        _lastRouteBounds!.minLng == routeBounds.minLng &&
        _lastRouteBounds!.maxLng == routeBounds.maxLng) {
      return;
    }
    _lastRouteBounds = routeBounds;
    final bounds = LatLngBounds(
      southwest: LatLng(routeBounds.minLat, routeBounds.minLng),
      northeast: LatLng(routeBounds.maxLat, routeBounds.maxLng),
    );
    developer.log(
      'Ajustar câmara para rota da viagem atual.',
      name: 'ClientTripCurrentScreen',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, AppSpacing.s48),
      );
    });
  }

  Future<void> _showSurchargeSheet(BuildContext context, Trip trip) async {
    if (_isSurchargeSheetOpen) {
      return;
    }
    _isSurchargeSheetOpen = true;
    final l10n = AppLocalizations.of(context);
    final surcharge = trip.surchargeRequest;
    final locale = Localizations.localeOf(context).toString();
    final formatter = euroCurrencyFormatter.forLocale(locale);
    final amountLabel = formatter.format(surcharge.amountMinor / 100);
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
    required this.onMapCreated,
  });

  final Trip trip;
  final CurrentTripRouteState routeState;
  final ValueChanged<GoogleMapController> onMapCreated;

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
    final extensionRequestState = ref.watch(tripExtensionRequestProvider);
    final canRequestExtension = ref.watch(canRequestTripExtensionProvider)(
      trip: trip,
      now: DateTime.now(),
    );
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
        _StatusBanner(statusLabel: statusLabel),
        Expanded(
          child: Stack(
            children: [
              locationAsync.when(
                data: (location) => _TripMapView(
                  trip: trip,
                  driverLocation: location,
                  routeState: routeState,
                  onMapCreated: onMapCreated,
                  headingCalculator: headingCalculator,
                ),
                loading: () => _TripMapView(
                  trip: trip,
                  driverLocation: null,
                  routeState: routeState,
                  onMapCreated: onMapCreated,
                  headingCalculator: headingCalculator,
                ),
                error: (error, _) =>
                    _MapPlaceholder(message: l10n.clientTripCurrentMapError),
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
                  if (_enableExtensionWindowPhase &&
                      trip.state == TripState.extensionWindow) ...[
                    const SizedBox(height: AppSpacing.s16),
                    _ExtensionWindowCard(
                      trip: trip,
                      canRequestExtension:
                          canRequestExtension && isCriticalActionEnabled,
                      isRequesting: extensionRequestState.isSubmitting,
                      onRequestExtension: () => ref
                          .read(tripExtensionRequestProvider.notifier)
                          .requestExtension(trip: trip),
                    ),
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
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.clientTripCurrentCancelConfirmDismiss),
                ),
                TextButton(
                  onPressed: isReady
                      ? () {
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
                  child: Text(l10n.clientTripCurrentCancelConfirmAction),
                ),
              ],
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
    final formatter = euroCurrencyFormatter.forLocale(locale);
    final formatted = formatter.format(quote.feeMinor / 100);
    if (quote.isNoShow) {
      return l10n.clientTripCurrentCancelNoShowFeeLabel(formatted);
    }
    return l10n.clientTripCurrentCancelFeeLabel(formatted);
  }
}

class _TripMapView extends StatefulWidget {
  const _TripMapView({
    required this.trip,
    required this.driverLocation,
    required this.routeState,
    required this.onMapCreated,
    required this.headingCalculator,
  });

  final Trip trip;
  final DriverLocation? driverLocation;
  final CurrentTripRouteState routeState;
  final ValueChanged<GoogleMapController> onMapCreated;
  final DriverMarkerHeadingCalculator headingCalculator;

  @override
  State<_TripMapView> createState() => _TripMapViewState();
}

class _TripMapViewState extends State<_TripMapView> {
  Marker? _driverMarker;
  DriverLocation? _lastDriverLocation;
  BitmapDescriptor? _driverMarkerIcon;
  bool _isLoadingDriverIcon = false;
  BitmapDescriptor? _destinationMarkerIcon;
  bool _isLoadingDestinationIcon = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDriverMarkerIconIfNeeded();
    _loadDestinationMarkerIconIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _TripMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameDriverLocation(_lastDriverLocation, widget.driverLocation)) {
      _refreshDriverMarker(widget.driverLocation);
    }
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
    } else if (widget.driverLocation != null) {
      _refreshDriverMarker(widget.driverLocation);
      if (_driverMarker != null) {
        markers.add(_driverMarker!);
      }
    }
    final polylines = _buildPolylines(
      widget.routeState.routes,
      widget.routeState.segments,
    );
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          markers: markers,
          polylines: polylines,
          onMapCreated: widget.onMapCreated,
        ),
        if (widget.routeState.isLoading && widget.routeState.routes.isEmpty)
          _MapOverlayMessage(message: l10n.clientTripCurrentMapLoadingMessage),
        if (widget.routeState.errorMessage != null &&
            widget.routeState.routes.isEmpty)
          _MapOverlayMessage(message: widget.routeState.errorMessage!),
      ],
    );
  }

  void _refreshDriverMarker(DriverLocation? driverLocation) {
    _lastDriverLocation = driverLocation;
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
        _refreshDriverMarker(widget.driverLocation);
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
  const _StatusBanner({required this.statusLabel});

  final String statusLabel;

  @override
  Widget build(BuildContext context) {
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
  const _MapPlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.body,
          ),
        ),
      ),
    );
  }
}

class _MapOverlayMessage extends StatelessWidget {
  const _MapOverlayMessage({required this.message});

  final String message;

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
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall,
          ),
        ),
      ),
    );
  }
}

class _ExtensionWindowCard extends ConsumerWidget {
  const _ExtensionWindowCard({
    required this.trip,
    required this.canRequestExtension,
    required this.isRequesting,
    required this.onRequestExtension,
  });

  final Trip trip;
  final bool canRequestExtension;
  final bool isRequesting;
  final VoidCallback onRequestExtension;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final remainingAsync = ref.watch(extensionWindowCountdownProvider);
    final formatter = ref.watch(formatExtensionCountdownProvider);
    final remaining = remainingAsync.maybeWhen(
      data: (value) => value,
      orElse: () => Duration.zero,
    );
    final countdownLabel = formatter(remaining);
    final statusMessage = _statusMessage(l10n, remaining);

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
          Text(l10n.clientTripExtensionTitle, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(
            statusMessage,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.clientTripExtensionCountdown(countdownLabel),
            style: AppTypography.caption.copyWith(color: AppColors.brand),
          ),
          const SizedBox(height: AppSpacing.s16),
          AppPrimaryButton(
            label: l10n.clientTripExtensionRequestButton,
            onPressed: isRequesting || !canRequestExtension
                ? null
                : onRequestExtension,
          ),
          if (isRequesting) ...[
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
                  l10n.clientTripExtensionRequesting,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _statusMessage(AppLocalizations l10n, Duration remaining) {
    switch (trip.extensionRequest.status) {
      case TripExtensionStatus.none:
        if (remaining == Duration.zero) {
          return l10n.clientTripExtensionExpired;
        }
        return l10n.clientTripExtensionAvailable;
      case TripExtensionStatus.requested:
        return l10n.clientTripExtensionRequested;
      case TripExtensionStatus.accepted:
        return l10n.clientTripExtensionAccepted;
      case TripExtensionStatus.declined:
        return l10n.clientTripExtensionDeclined;
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.description});

  final String title;
  final String description;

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
