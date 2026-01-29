import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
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
import '../../../trips/domain/entities/geo_bounds.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_cancellation_quote.dart';
import '../../../trips/domain/entities/trip_extension_status.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/entities/trip_surcharge_status.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../../../trips/presentation/providers/extension_window_countdown_provider.dart';
import '../providers/current_trip_action_provider.dart';
import '../providers/current_trip_driver_location_provider.dart';
import '../providers/current_trip_extension_request_controller.dart';
import '../providers/current_trip_surcharge_response_controller.dart';
import '../providers/current_trip_route_provider.dart';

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
    final trip = ref.watch(currentTripProvider);
    final routeState = ref.watch(currentTripRouteProvider);
    _fitRouteIfNeeded(routeState.routeBounds);
    ref.listen<CurrentTripActionState>(currentTripActionProvider, (
      previous,
      next,
    ) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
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
        final message = next.isApproved == true
            ? l10n.clientTripSurchargeApprovedSuccess
            : l10n.clientTripSurchargeRejectedSuccess;
        if (_isSurchargeSheetOpen && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        ref.read(tripSurchargeResponseProvider.notifier).clearOutcome();
      }
    });
    ref.listen<Trip?>(currentTripProvider, (previous, next) {
      if (next == null) {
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
              onMapCreated: _handleMapCreated,
            ),
    );
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _handleNavigateToDashboard(BuildContext context) {
    developer.log(
      'Utilizador navegou da viagem atual para o dashboard do cliente.',
      name: 'ClientTripCurrentScreen',
      level: 1000,
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/client/dashboard',
      (route) => false,
    );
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
    final amountLabel = formatter.format(surcharge.amountCents / 100);
    final reason = surcharge.reason?.trim().isNotEmpty == true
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
          description:
              l10n.clientTripSurchargeApprovalDescription(amountLabel, reason),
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
    final canCancelTrip = ref.watch(canCancelTripProvider)(trip.state);
    final locationAsync = ref.watch(currentTripDriverLocationProvider);
    final actionState = ref.watch(currentTripActionProvider);
    final extensionRequestState = ref.watch(tripExtensionRequestProvider);
    final canRequestExtension = ref.watch(canRequestTripExtensionProvider)(
      trip: trip,
      now: DateTime.now(),
    );
    final driverPhone = trip.participants.driverPhone;

    return Column(
      children: [
        _StatusBanner(statusLabel: statusLabel),
        Expanded(
          child: locationAsync.when(
            data: (location) => _TripMapView(
              trip: trip,
              driverLocation: location,
              routeState: routeState,
              onMapCreated: onMapCreated,
            ),
            loading: () => _TripMapView(
              trip: trip,
              driverLocation: null,
              routeState: routeState,
              onMapCreated: onMapCreated,
            ),
            error: (error, _) => _MapPlaceholder(
              message: l10n.clientTripCurrentMapError,
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppPrimaryButton(
                  label: l10n.clientTripCurrentContactDriverButton,
                  onPressed: () => _handleContactDriver(
                    context,
                    l10n,
                    driverPhone,
                  ),
                ),
                if (trip.state == TripState.extensionWindow) ...[
                  const SizedBox(height: AppSpacing.s16),
                  _ExtensionWindowCard(
                    trip: trip,
                    canRequestExtension: canRequestExtension,
                    isRequesting: extensionRequestState.isSubmitting,
                    onRequestExtension: () => ref
                        .read(tripExtensionRequestProvider.notifier)
                        .requestExtension(trip: trip),
                  ),
                ],
                const SizedBox(height: AppSpacing.s12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: canCancelTrip && !actionState.isCancelling
                        ? () => _handleCancelTrip(
                              context,
                              ref,
                              trip,
                              l10n,
                            )
                        : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s16,
                      ),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.s8),
                      ),
                    ),
                    child: actionState.isCancelling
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
          ),
        ),
      ],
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
                      _formatCancellationFee(
                        context,
                        l10n,
                        quote!,
                      ),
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
    final formatted = formatter.format(quote.feeCents / 100);
    if (quote.isNoShow) {
      return l10n.clientTripCurrentCancelNoShowFeeLabel(formatted);
    }
    return l10n.clientTripCurrentCancelFeeLabel(formatted);
  }
}

class _TripMapView extends StatelessWidget {
  const _TripMapView({
    required this.trip,
    required this.driverLocation,
    required this.routeState,
    required this.onMapCreated,
  });

  final Trip trip;
  final DriverLocation? driverLocation;
  final CurrentTripRouteState routeState;
  final ValueChanged<GoogleMapController> onMapCreated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
      return _MapPlaceholder(
        message: l10n.clientTripCurrentMapMissingKey,
      );
    }
    final pickup = LatLng(trip.pickup.latitude, trip.pickup.longitude);
    final destination =
        LatLng(trip.destination.latitude, trip.destination.longitude);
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
        infoWindow: InfoWindow(
          title: l10n.clientDashboardCurrentTripDestinationLabel,
        ),
      ),
    };
    final driver = driverLocation;
    if (driver != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: LatLng(driver.latitude, driver.longitude),
          infoWindow: InfoWindow(
            title: l10n.clientTripCurrentDriverLabel,
          ),
        ),
      );
    }
    final polylines = _buildPolylines(routeState.routes);
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          markers: markers,
          polylines: polylines,
          onMapCreated: onMapCreated,
        ),
        if (routeState.isLoading && routeState.routes.isEmpty)
          const _MapOverlayMessage(message: 'A carregar rota…'),
        if (routeState.errorMessage != null &&
            routeState.routes.isEmpty)
          _MapOverlayMessage(message: routeState.errorMessage!),
      ],
    );
  }

  Set<Polyline> _buildPolylines(List<TripRouteEstimate> routes) {
    if (routes.isEmpty) {
      return const {};
    }
    return routes.asMap().entries.map((entry) {
      final index = entry.key;
      final route = entry.value;
      final color = routes.length > 1 && index == 0
          ? AppColors.textSecondary
          : AppColors.brand;
      return Polyline(
        polylineId: PolylineId('route_$index'),
        points: route.polylinePoints
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList(),
        color: color,
        width: 4,
      );
    }).toSet();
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
            onPressed: isLoading
                ? null
                : () {
                    controller.respond(trip: trip, isApproved: true);
                  },
          ),
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: isLoading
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
                  AppLocalizations.of(context)
                      .clientTripSurchargeSubmitting,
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
    case TripState.completed:
      return l10n.clientDashboardCurrentTripStatusCompleted;
    case TripState.chargeApplied:
      return l10n.clientDashboardCurrentTripStatusChargeApplied;
    case TripState.noDriversAvailable:
      return l10n.clientDashboardCurrentTripStatusNoDriversAvailable;
  }
}
