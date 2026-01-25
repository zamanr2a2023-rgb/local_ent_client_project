import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../app/config/environment_config.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../domain/entities/trip_draft.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../providers/trip_draft_provider.dart';
import '../providers/trip_preview_provider.dart';

class ClientTripPreviewScreen extends ConsumerStatefulWidget {
  const ClientTripPreviewScreen({super.key});

  @override
  ConsumerState<ClientTripPreviewScreen> createState() {
    return _ClientTripPreviewScreenState();
  }
}

class _ClientTripPreviewScreenState
    extends ConsumerState<ClientTripPreviewScreen> {
  GoogleMapController? _mapController;
  TripRouteEstimate? _lastRoute;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(tripDraftProvider);
    final previewState = ref.watch(tripPreviewProvider);
    _fitRouteIfNeeded(previewState.route);
    final transportTypeName =
        draft?.transportType?.name ?? 'Tipo por definir';
    final distanceFormat = NumberFormat('#0.0', 'pt_PT');
    final minuteFormat = NumberFormat.decimalPattern('pt_PT');
    final currencyFormat =
        NumberFormat.currency(locale: 'pt_PT', symbol: '€');
    final distanceText = previewState.route == null
        ? 'A calcular'
        : '${distanceFormat.format(previewState.route!.distanceKm)} km';
    final etaText = previewState.route == null
        ? 'A calcular'
        : '${minuteFormat.format(previewState.route!.durationMinutes)} min';
    final priceText = previewState.estimatedTotalCents == null
        ? 'A calcular'
        : currencyFormat
            .format(previewState.estimatedTotalCents! / 100);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pré-visualização da viagem'),
      ),
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: _MapView(
              draft: draft,
              route: previewState.route,
              isLoading: previewState.isLoading,
              errorMessage: previewState.errorMessage,
              onMapCreated: _handleMapCreated,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _PreviewBottomSheet(
              pickupAddress: draft?.pickupAddress ?? 'Recolha por definir',
              destinationAddress: draft?.destinationAddress ??
                  'Destino por definir',
              transportType: transportTypeName,
              distanceText: distanceText,
              etaText: etaText,
              priceText: priceText,
              errorMessage: previewState.errorMessage,
              onConfirm: previewState.errorMessage == null &&
                      previewState.route != null
                  ? _handleConfirm
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _fitRouteIfNeeded(TripRouteEstimate? route) {
    if (route == null || _mapController == null || route == _lastRoute) {
      return;
    }
    _lastRoute = route;
    final bounds = _calculateBounds(route);
    if (bounds == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, AppSpacing.s48),
      );
    });
  }

  LatLngBounds? _calculateBounds(TripRouteEstimate route) {
    final points = route.polylinePoints;
    if (points.isEmpty) {
      return null;
    }
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;
    for (final point in points.skip(1)) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  void _handleConfirm() {
    developer.log(
      'Pedido de viagem confirmado.',
      name: 'ClientTripPreviewScreen',
    );
    Navigator.of(context).pushNamed('/client/trip/confirm');
  }
}

class _MapView extends StatefulWidget {
  const _MapView({
    required this.draft,
    required this.route,
    required this.isLoading,
    required this.errorMessage,
    required this.onMapCreated,
  });

  final TripDraft? draft;
  final TripRouteEstimate? route;
  final bool isLoading;
  final String? errorMessage;
  final ValueChanged<GoogleMapController> onMapCreated;

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  Set<Marker> _markers = const {};
  Set<Polyline> _polylines = const {};
  TripRouteEstimate? _route;
  int? _polylinePointCount;
  LatLng? _pickup;
  LatLng? _destination;

  @override
  Widget build(BuildContext context) {
    final pickupLat = widget.draft?.pickupLatitude;
    final pickupLng = widget.draft?.pickupLongitude;
    final destinationLat = widget.draft?.destinationLatitude;
    final destinationLng = widget.draft?.destinationLongitude;
    if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
      return const _MapPlaceholder(
        message: 'Mapa indisponível sem chave Google Maps.',
      );
    }
    if (pickupLat == null ||
        pickupLng == null ||
        destinationLat == null ||
        destinationLng == null) {
      return const _MapPlaceholder(
        message: 'Confirma a recolha e o destino para ver o mapa.',
      );
    }
    if (widget.errorMessage != null) {
      return _MapPlaceholder(
        message: widget.errorMessage!,
      );
    }
    if (widget.isLoading || widget.route == null) {
      return const _MapPlaceholder(
        message: 'A carregar rota…',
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
      initialCameraPosition: CameraPosition(
        target: pickup,
        zoom: 13,
      ),
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      markers: _markers,
      polylines: _polylines,
      onMapCreated: widget.onMapCreated,
    );
  }

  void _updateOverlaysIfNeeded({
    required LatLng pickup,
    required LatLng destination,
    required TripRouteEstimate route,
  }) {
    final shouldUpdate = _route != route ||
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
        infoWindow: const InfoWindow(title: 'Recolha'),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: destination,
        infoWindow: const InfoWindow(title: 'Destino'),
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
  const _MapPlaceholder({
    required this.message,
    this.showLoader = false,
  });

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

class _PreviewBottomSheet extends StatelessWidget {
  const _PreviewBottomSheet({
    required this.pickupAddress,
    required this.destinationAddress,
    required this.transportType,
    required this.distanceText,
    required this.etaText,
    required this.priceText,
    required this.errorMessage,
    required this.onConfirm,
  });

  final String pickupAddress;
  final String destinationAddress;
  final String transportType;
  final String distanceText;
  final String etaText;
  final String priceText;
  final String? errorMessage;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.s24),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.overlay,
              blurRadius: 12,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Resumo da viagem',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.s16),
            _RouteLineItem(
              icon: Icons.radio_button_checked,
              label: 'Recolha',
              value: pickupAddress,
            ),
            const SizedBox(height: AppSpacing.s12),
            _RouteLineItem(
              icon: Icons.location_on,
              label: 'Destino',
              value: destinationAddress,
            ),
            const SizedBox(height: AppSpacing.s16),
            _InfoRow(
              label: 'Tipo de transporte',
              value: transportType,
            ),
            const SizedBox(height: AppSpacing.s8),
            _InfoRow(
              label: 'Distância estimada',
              value: distanceText,
            ),
            const SizedBox(height: AppSpacing.s8),
            _InfoRow(
              label: 'Tempo estimado',
              value: etaText,
            ),
            const SizedBox(height: AppSpacing.s8),
            _InfoRow(
              label: 'Preço estimado',
              value: priceText,
              valueStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.brand,
                  ),
            ),
            if (errorMessage != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s12),
              Text(
                errorMessage!,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            AppPrimaryButton(
              label: 'Confirmar pedido de viagem',
              onPressed: onConfirm,
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteLineItem extends StatelessWidget {
  const _RouteLineItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: AppColors.brand, size: 20),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Text(
          value,
          style: valueStyle ?? Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
