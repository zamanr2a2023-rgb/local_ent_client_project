import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../app/config/environment_config.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../pricing/domain/entities/tariff_multiplier_rule.dart';
import '../../../trips/domain/entities/geo_bounds.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../domain/entities/trip_draft.dart';
import '../providers/trip_draft_provider.dart';
import '../providers/trip_preview_provider.dart';
import '../widgets/client_trip_preview_summary_sheet.dart';
import '../widgets/trip_preview_price_details_panel.dart';

class ClientTripPreviewScreen extends ConsumerStatefulWidget {
  const ClientTripPreviewScreen({super.key});

  @override
  ConsumerState<ClientTripPreviewScreen> createState() {
    return _ClientTripPreviewScreenState();
  }
}

class _ClientTripPreviewScreenState
    extends ConsumerState<ClientTripPreviewScreen> {
  static const double _sheetHeightFactor = 0.60;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(tripDraftProvider);
    final previewState = ref.watch(tripPreviewProvider);
    final screenHeight = MediaQuery.of(context).size.height;
    final sheetHeight = screenHeight * _sheetHeightFactor;
    final transportTypeName =
        draft?.transportType?.name ?? l10n.clientTripPreviewTransportTypeUnset;
    final locale = Localizations.localeOf(context).toString();
    final distanceFormat = NumberFormat('#0.0', locale);
    final minuteFormat = NumberFormat.decimalPattern(locale);
    final distanceText = previewState.route == null
        ? l10n.clientTripPreviewCalculating
        : l10n.clientTripPreviewDistanceValue(
            distanceFormat.format(previewState.route!.distanceKm),
          );
    final etaText = previewState.route == null
        ? l10n.clientTripPreviewCalculating
        : l10n.clientTripPreviewEtaValue(
            minuteFormat.format(previewState.route!.durationMinutes),
          );
    final priceText = previewState.estimatedTotalMinor == null
        ? l10n.clientTripPreviewCalculating
        : euroCurrencyFormatter.formatMinor(
            previewState.estimatedTotalMinor!,
            locale: locale,
            sourceCurrency: CurrencyCode.eur,
          );
    final requestTimeText = _requestTimeText(
      referenceAt: previewState.pricingReferenceAt,
      locale: locale,
      l10n: l10n,
    );
    final updatedAgoText = _updatedAgoText(
      isStale: previewState.isStale,
      referenceAt: previewState.pricingReferenceAt,
      l10n: l10n,
    );
    final multiplierBadgeText = _multiplierBadgeText(
      state: previewState,
      l10n: l10n,
      locale: locale,
    );
    final multiplierDetailLabel = _multiplierDetailLabel(
      state: previewState,
      l10n: l10n,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.clientTripPreviewTitle)),
      body: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: sheetHeight,
            child: _MapView(
              draft: draft,
              route: previewState.route,
              routeBounds: previewState.routeBounds,
              isLoading: previewState.isLoading,
              errorMessage: previewState.errorMessage,
              bottomPadding: AppSpacing.s12,
              loadingMessage: l10n.clientTripPreviewMapLoading,
              missingLocationMessage: l10n.clientTripPreviewMapMissingData,
              missingKeyMessage: l10n.clientTripPreviewMapNoKey,
              pickupLabel: l10n.clientTripsPickupLabel,
              destinationLabel: l10n.clientTripsDestinationLabel,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: sheetHeight,
            child: ClientTripPreviewSummarySheet(
              pickupAddress:
                  draft?.pickupAddress ?? l10n.clientTripPreviewPickupUnset,
              destinationAddress:
                  draft?.destinationAddress ??
                  l10n.clientTripPreviewDestinationUnset,
              transportType: transportTypeName,
              distanceText: distanceText,
              etaText: etaText,
              priceText: priceText,
              priceLabel: l10n.clientTripPreviewPriceLabel,
              summaryTitle: l10n.clientTripPreviewSummaryTitle,
              pickupLabel: l10n.clientTripsPickupLabel,
              destinationLabel: l10n.clientTripsDestinationLabel,
              transportTypeLabel: l10n.clientTripPreviewTransportTypeLabel,
              distanceLabel: l10n.clientTripPreviewDistanceLabel,
              etaLabel: l10n.clientTripPreviewEtaLabel,
              contextText: l10n.clientTripPreviewEstimationContext,
              requestTimeLabel: l10n.clientTripPreviewRequestTimeLabel,
              requestTimeText: requestTimeText,
              multiplierBadgeText: multiplierBadgeText,
              updatedAgoText: updatedAgoText,
              recalculateLabel: l10n.clientTripPreviewRecalculate,
              onRecalculate: previewState.isStale && !previewState.isLoading
                  ? () => ref
                        .read(tripPreviewProvider.notifier)
                        .recalculate(draft)
                  : null,
              priceDetails:
                  previewState.priceBreakdown != null &&
                      previewState.tariff != null
                  ? TripPreviewPriceDetailsPanel(
                      breakdown: previewState.priceBreakdown!,
                      tariff: previewState.tariff!,
                      multiplierLabel: multiplierDetailLabel,
                      locale: locale,
                      moneyFormatter: euroCurrencyFormatter,
                      l10n: l10n,
                    )
                  : null,
              errorMessage: previewState.errorMessage,
              confirmLabel: l10n.clientTripPreviewConfirm,
              onConfirm:
                  previewState.errorMessage == null &&
                      previewState.route != null
                  ? _handleConfirm
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  void _handleConfirm() {
    developer.log(
      'Pedido de viagem confirmado.',
      name: 'ClientTripPreviewScreen',
    );
    Navigator.of(context).pushNamed(AppRoutes.clientTripConfirm);
  }

  String _requestTimeText({
    required DateTime? referenceAt,
    required String locale,
    required AppLocalizations l10n,
  }) {
    if (referenceAt == null) {
      return l10n.clientTripPreviewCalculating;
    }
    final now = DateTime.now();
    final formatted = _isSameLocalDay(now, referenceAt)
        ? DateFormat('HH:mm', locale).format(referenceAt)
        : DateFormat('dd/MM, HH:mm', locale).format(referenceAt);
    if (_isSameLocalDay(now, referenceAt)) {
      return l10n.clientTripPreviewRequestTimeToday(formatted);
    }
    return l10n.clientTripPreviewRequestTimeDate(formatted);
  }

  String? _updatedAgoText({
    required bool isStale,
    required DateTime? referenceAt,
    required AppLocalizations l10n,
  }) {
    if (!isStale || referenceAt == null) {
      return null;
    }
    final elapsed = DateTime.now().difference(referenceAt);
    final minutes = elapsed.inMinutes < 1 ? 1 : elapsed.inMinutes;
    return l10n.clientTripPreviewUpdatedAgo(minutes);
  }

  String? _multiplierBadgeText({
    required TripPreviewState state,
    required AppLocalizations l10n,
    required String locale,
  }) {
    final selection = state.multiplierSelection;
    if (selection == null || selection.id == null) {
      return null;
    }
    final label = _multiplierDetailLabel(state: state, l10n: l10n);
    final multiplier = NumberFormat(
      '0.00',
      locale,
    ).format(selection.multiplier);
    return '$label ×$multiplier';
  }

  String _multiplierDetailLabel({
    required TripPreviewState state,
    required AppLocalizations l10n,
  }) {
    final selection = state.multiplierSelection;
    final selectedId = selection?.id;
    if (selectedId == null) {
      return l10n.clientTripPreviewMultiplierFallback;
    }
    for (final rule
        in state.tariff?.multiplierRules ?? const <TariffMultiplierRule>[]) {
      if (rule.id != selectedId) {
        continue;
      }
      switch (rule.type) {
        case TariffMultiplierType.holiday:
          return l10n.clientTripPreviewMultiplierHoliday;
        case TariffMultiplierType.timeRange:
          return l10n.clientTripPreviewMultiplierTimeRange;
        case TariffMultiplierType.dayOfWeek:
          return l10n.clientTripPreviewMultiplierDayOfWeek;
      }
    }
    return l10n.clientTripPreviewMultiplierFallback;
  }

  bool _isSameLocalDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}

class _MapView extends StatefulWidget {
  const _MapView({
    required this.draft,
    required this.route,
    required this.routeBounds,
    required this.isLoading,
    required this.errorMessage,
    required this.bottomPadding,
    required this.loadingMessage,
    required this.missingLocationMessage,
    required this.missingKeyMessage,
    required this.pickupLabel,
    required this.destinationLabel,
  });

  final TripDraft? draft;
  final TripRouteEstimate? route;
  final GeoBounds? routeBounds;
  final bool isLoading;
  final String? errorMessage;
  final double bottomPadding;
  final String loadingMessage;
  final String missingLocationMessage;
  final String missingKeyMessage;
  final String pickupLabel;
  final String destinationLabel;

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = const {};
  Set<Polyline> _polylines = const {};
  TripRouteEstimate? _route;
  TripRouteEstimate? _lastFittedRoute;
  int? _polylinePointCount;
  LatLng? _pickup;
  LatLng? _destination;

  @override
  void didUpdateWidget(_MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _fitRouteIfNeeded();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pickupLat = widget.draft?.pickupLatitude;
    final pickupLng = widget.draft?.pickupLongitude;
    final destinationLat = widget.draft?.destinationLatitude;
    final destinationLng = widget.draft?.destinationLongitude;
    if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
      return _MapPlaceholder(message: widget.missingKeyMessage);
    }
    if (pickupLat == null ||
        pickupLng == null ||
        destinationLat == null ||
        destinationLng == null) {
      return _MapPlaceholder(message: widget.missingLocationMessage);
    }
    if (widget.errorMessage != null) {
      return _MapPlaceholder(message: widget.errorMessage!);
    }
    if (widget.isLoading || widget.route == null) {
      return _MapPlaceholder(
        message: widget.loadingMessage,
        showLoader: true,
      );
    }
    final pickup = LatLng(pickupLat, pickupLng);
    final destination = LatLng(destinationLat, destinationLng);
    _updateOverlaysIfNeeded(
      pickup: pickup,
      destination: destination,
      route: widget.route!,
    );
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
      myLocationButtonEnabled: false,
      compassEnabled: false,
      mapToolbarEnabled: false,
      rotateGesturesEnabled: false,
      scrollGesturesEnabled: false,
      tiltGesturesEnabled: false,
      zoomGesturesEnabled: false,
      zoomControlsEnabled: false,
      padding: EdgeInsets.only(
        bottom: widget.bottomPadding,
        top: AppSpacing.s12,
      ),
      markers: _markers,
      polylines: _polylines,
      onMapCreated: _handleMapCreated,
    );
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController = controller;
    developer.log(
      'Mapa criado para pré-visualização da viagem.',
      name: '_MapView',
    );
    _fitRouteIfNeeded();
  }

  void _fitRouteIfNeeded() {
    final routeBounds = widget.routeBounds;
    if (_mapController == null ||
        widget.route == null ||
        routeBounds == null ||
        widget.route == _lastFittedRoute) {
      return;
    }
    _lastFittedRoute = widget.route;
    final bounds = LatLngBounds(
      southwest: LatLng(routeBounds.minLat, routeBounds.minLng),
      northeast: LatLng(routeBounds.maxLat, routeBounds.maxLng),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController?.moveCamera(
        CameraUpdate.newLatLngBounds(bounds, AppSpacing.s48),
      );
    });
  }

  void _updateOverlaysIfNeeded({
    required LatLng pickup,
    required LatLng destination,
    required TripRouteEstimate route,
  }) {
    final shouldUpdate =
        _route != route ||
        _polylinePointCount != route.polylinePoints.length ||
        !_samePosition(_pickup, pickup) ||
        !_samePosition(_destination, destination);
    if (!shouldUpdate) {
      return;
    }
    _route = route;
    _polylinePointCount = route.polylinePoints.length;
    _pickup = pickup;
    _destination = destination;
    _markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: pickup,
        infoWindow: InfoWindow(title: widget.pickupLabel),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: destination,
        infoWindow: InfoWindow(title: widget.destinationLabel),
      ),
    };
    _polylines = <Polyline>{
      Polyline(
        polylineId: const PolylineId('route'),
        points: route.polylinePoints
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList(),
        color: AppColors.brand,
        width: 4,
      ),
    };
    developer.log(
      'Overlays recomputed for route ${_routeLabel(pickup, destination)} (points: ${route.polylinePoints.length}).',
      name: '_MapView',
    );
  }

  String _routeLabel(LatLng pickup, LatLng destination) {
    return '${pickup.latitude},${pickup.longitude}'
        '→${destination.latitude},${destination.longitude}';
  }

  bool _samePosition(LatLng? first, LatLng? second) {
    if (first == null && second == null) {
      return true;
    }
    if (first == null || second == null) {
      return false;
    }
    return first.latitude == second.latitude &&
        first.longitude == second.longitude;
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.message, this.showLoader = false});

  final String message;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showLoader) ...<Widget>[
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.s16),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
