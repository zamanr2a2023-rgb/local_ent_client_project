import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/config/build_config.dart';
import '../../../../app/di/injection.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../drivers/domain/entities/driver.dart';
import '../../../drivers/domain/entities/driver_live_location.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../domain/entities/lat_lng.dart';
import '../../domain/usecases/estimate_fare.dart';
import '../../domain/usecases/fetch_route_polyline.dart';
import '../../domain/usecases/request_trip.dart';
import '../../domain/usecases/update_trip_status.dart';
import '../../domain/usecases/watch_trip.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_event.dart';
import '../bloc/trip_state.dart';
import 'trip_tracking_page.dart';

class TripRequestPage extends StatelessWidget {
  const TripRequestPage({
    super.key,
    required this.clientId,
    required this.clientName,
    required this.driver,
    this.driverLocation,
  });

  final String clientId;
  final String clientName;
  final Driver driver;
  final DriverLiveLocation? driverLocation;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TripBloc(
            estimateFareUseCase: serviceLocator<EstimateFareUseCase>(),
            requestTripUseCase: serviceLocator<RequestTripUseCase>(),
            watchTripUseCase: serviceLocator<WatchTripUseCase>(),
            updateTripStatusUseCase: serviceLocator<UpdateTripStatusUseCase>(),
            fetchRoutePolylineUseCase:
                serviceLocator<FetchRoutePolylineUseCase>(),
          ),
        ),
        BlocProvider(
          create: (_) => MapAvailabilityCubit(
            useCase: serviceLocator<GetMapAvailabilityUseCase>(),
          )..loadAvailability(),
        ),
      ],
      child: _TripRequestView(
        clientId: clientId,
        clientName: clientName,
        driver: driver,
        driverLocation: driverLocation,
      ),
    );
  }
}

class _TripRequestView extends StatefulWidget {
  const _TripRequestView({
    required this.clientId,
    required this.clientName,
    required this.driver,
    this.driverLocation,
  });

  final String clientId;
  final String clientName;
  final Driver driver;
  final DriverLiveLocation? driverLocation;

  @override
  State<_TripRequestView> createState() => _TripRequestViewState();
}

class _TripRequestViewState extends State<_TripRequestView> {
  LatLng? _pickup;
  LatLng? _destination;
  bool _hasNavigated = false;
  LatLng _mapCenter = _fallbackCamera.target;
  _TripSelectionStep _selectionStep = _TripSelectionStep.selectPickup;

  static const CameraPosition _fallbackCamera = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 13,
  );

  @override
  Widget build(BuildContext context) {
    final strings = TripRequestStrings.of(context);
    return Scaffold(
      body: BlocConsumer<TripBloc, TripState>(
        listener: (context, state) {
          final activeTrip = state.activeTrip;
          if (activeTrip != null && !_hasNavigated) {
            _hasNavigated = true;
            debugPrint(
              'TripRequestPage: navigating to tracking for tripId=${activeTrip.id}.',
            );
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<TripBloc>(),
                  child: TripTrackingPage(
                    driver: widget.driver,
                    clientName: widget.clientName,
                  ),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              _buildMapLayer(state),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            strings.requestTripTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TripInstructionCard(
                        title: _instructionTitle(strings),
                        description: _instructionDescription(strings),
                        isReview: _selectionStep == _TripSelectionStep.review,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TripLocationCard(
                        title: strings.pickupLabel,
                        status: _pickup == null
                            ? strings.locationPending
                            : strings.locationConfirmed,
                        onClear: _pickup == null ? null : _clearPickup,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TripLocationCard(
                        title: strings.destinationLabel,
                        status: _destination == null
                            ? strings.locationPending
                            : strings.locationConfirmed,
                        onClear: _destination == null ? null : _clearDestination,
                      ),
                      if (state.status == TripStateStatus.failure &&
                          state.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        AppBanner(
                          title: strings.tripUpdateFailedTitle,
                          message: state.errorMessage!,
                          variant: AppBannerVariant.error,
                        ),
                      ],
                      if (_shouldShowEstimate(state) &&
                          _selectionStep == _TripSelectionStep.review) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _TripEstimateCard(
                          state: state,
                          strings: strings,
                        ),
                      ],
                      const Spacer(),
                      _buildFooter(context, state, strings),
                    ],
                  ),
                ),
              ),
              if (_selectionStep != _TripSelectionStep.review)
                const Center(
                  child: _CenteredPin(),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMapLayer(TripState state) {
    return BlocBuilder<MapAvailabilityCubit, MapAvailabilityState>(
      builder: (context, availabilityState) {
        final strings = TripRequestStrings.of(context);
        if (!BuildConfig.enableGoogleMaps) {
          return _MapUnavailable(
            message: strings.mapDisabledMessage,
          );
        }

        if (availabilityState.status == MapAvailabilityStatus.loading) {
          return const Center(child: AppLoadingIndicator());
        }

        if (availabilityState.status == MapAvailabilityStatus.unavailable) {
          return _MapUnavailable(
            message: availabilityState.message ??
                strings.mapUnavailableMessage,
          );
        }

        return GoogleMap(
          initialCameraPosition: _initialCameraPosition(),
          markers: _buildMarkers(),
          polylines: _buildPolylines(state),
          onCameraMove: (position) => _mapCenter = position.target,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          onMapCreated: (_) {
            log('TripRequestPage: map ready.', name: 'TripRequestPage');
          },
        );
      },
    );
  }

  CameraPosition _initialCameraPosition() {
    final driverLocation = widget.driverLocation;
    if (driverLocation != null) {
      _mapCenter = LatLng(driverLocation.latitude, driverLocation.longitude);
      return CameraPosition(
        target: _mapCenter,
        zoom: 14,
      );
    }
    _mapCenter = _fallbackCamera.target;
    return _fallbackCamera;
  }

  void _confirmPickup() {
    setState(() {
      _pickup = _mapCenter;
      _selectionStep = _TripSelectionStep.selectDestination;
    });
    log(
      'TripRequestPage: pickup confirmed.',
      name: 'TripRequestPage',
    );
  }

  void _confirmDestination() {
    setState(() {
      _destination = _mapCenter;
      _selectionStep = _TripSelectionStep.review;
    });
    log(
      'TripRequestPage: destination confirmed.',
      name: 'TripRequestPage',
    );
    _requestFareEstimate();
  }

  Set<Marker> _buildMarkers() {
    final strings = TripRequestStrings.of(context);
    final markers = <Marker>{};
    final driverLocation = widget.driverLocation;
    if (driverLocation != null) {
      markers.add(
        Marker(
          markerId: MarkerId('driver-${widget.driver.id}'),
          position: LatLng(driverLocation.latitude, driverLocation.longitude),
          infoWindow: InfoWindow(
            title: widget.driver.name,
            snippet: '${widget.driver.vehicleModel} • ${widget.driver.vehiclePlate}',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      );
    }
    if (_pickup != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position: _pickup!,
          infoWindow: InfoWindow(title: strings.pickupLabel),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      );
    }
    if (_destination != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: _destination!,
          infoWindow: InfoWindow(title: strings.destinationLabel),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
        ),
      );
    }
    return markers;
  }

  Set<Polyline> _buildPolylines(TripState state) {
    if (!_shouldShowEstimate(state) || state.polyline == null) {
      return {};
    }

    return {
      Polyline(
        polylineId: const PolylineId('route'),
        points: state.polyline!,
        color: Theme.of(context).colorScheme.primary,
        width: 5,
      ),
    };
  }

  bool _shouldShowEstimate(TripState state) {
    return _pickup != null &&
        _destination != null &&
        state.fareEstimate != null;
  }

  bool _canConfirmTrip(TripState state) {
    return _pickup != null &&
        _destination != null &&
        state.fareEstimate != null &&
        state.status != TripStateStatus.loading;
  }

  bool _canConfirmPickup(TripState state) {
    return state.status != TripStateStatus.loading;
  }

  bool _canConfirmDestination(TripState state) {
    return _pickup != null && state.status != TripStateStatus.loading;
  }

  void _confirmTrip(BuildContext context) {
    final pickup = _pickup;
    final destination = _destination;
    if (pickup == null || destination == null) {
      return;
    }
    debugPrint(
      'TripRequestPage: confirming trip for driverId=${widget.driver.id}.',
    );
    context.read<TripBloc>().add(
          TripRequested(
            clientId: widget.clientId,
            driverId: widget.driver.id,
            pickup: _toEntity(pickup),
            destination: _toEntity(destination),
          ),
    );
  }

  void _clearPickup() {
    setState(() {
      _pickup = null;
      _destination = null;
      _selectionStep = _TripSelectionStep.selectPickup;
    });
    log('TripRequestPage: pickup cleared.', name: 'TripRequestPage');
  }

  void _clearDestination() {
    setState(() {
      _destination = null;
      _selectionStep = _TripSelectionStep.selectDestination;
    });
    log('TripRequestPage: destination cleared.', name: 'TripRequestPage');
  }

  void _requestFareEstimate() {
    final pickup = _pickup;
    final destination = _destination;
    if (pickup == null || destination == null) {
      return;
    }
    log(
      'TripRequestPage: requesting fare estimate.',
      name: 'TripRequestPage',
    );
    context.read<TripBloc>().add(
          TripEstimateRequested(
            pickup: _toEntity(pickup),
            destination: _toEntity(destination),
            driverId: widget.driver.id,
          ),
        );
  }

  String _instructionTitle(TripRequestStrings strings) {
    switch (_selectionStep) {
      case _TripSelectionStep.selectPickup:
        return strings.selectPickupTitle;
      case _TripSelectionStep.selectDestination:
        return strings.selectDestinationTitle;
      case _TripSelectionStep.review:
        return strings.reviewConfirmTitle;
    }
  }

  String _instructionDescription(TripRequestStrings strings) {
    switch (_selectionStep) {
      case _TripSelectionStep.selectPickup:
        return strings.selectPickupDescription;
      case _TripSelectionStep.selectDestination:
        return strings.selectDestinationDescription;
      case _TripSelectionStep.review:
        return strings.reviewConfirmDescription;
    }
  }

  Widget _buildFooter(
    BuildContext context,
    TripState state,
    TripRequestStrings strings,
  ) {
    switch (_selectionStep) {
      case _TripSelectionStep.selectPickup:
        return _TripRequestFooter(
          isLoading: state.status == TripStateStatus.loading,
          canConfirm: _canConfirmPickup(state),
          label: strings.confirmPickupCta,
          onConfirm: _confirmPickup,
        );
      case _TripSelectionStep.selectDestination:
        return _TripRequestFooter(
          isLoading: state.status == TripStateStatus.loading,
          canConfirm: _canConfirmDestination(state),
          label: strings.confirmDestinationCta,
          onConfirm: _confirmDestination,
        );
      case _TripSelectionStep.review:
        return _TripRequestFooter(
          isLoading: state.status == TripStateStatus.loading,
          canConfirm: _canConfirmTrip(state),
          label: strings.confirmRequestCta,
          onConfirm: () => _confirmTrip(context),
        );
    }
  }

  LatLngEntity _toEntity(LatLng latLng) {
    return LatLngEntity(latitude: latLng.latitude, longitude: latLng.longitude);
  }
}

class _TripLocationCard extends StatelessWidget {
  const _TripLocationCard({
    required this.title,
    required this.status,
    this.onClear,
  });

  final String title;
  final String status;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  status,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (onClear != null)
            TextButton(
              onPressed: onClear,
              child: Text(TripRequestStrings.of(context).clearLabel),
            ),
        ],
      ),
    );
  }
}

class _TripEstimateCard extends StatelessWidget {
  const _TripEstimateCard({
    required this.state,
    required this.strings,
  });

  final TripState state;
  final TripRequestStrings strings;

  @override
  Widget build(BuildContext context) {
    final estimate = state.fareEstimate;
    if (estimate == null) {
      return const SizedBox.shrink();
    }
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.estimatedFareTitle,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _TripEstimateMetric(
                  label: strings.etaLabel,
                  value: strings.etaValue(estimate.durationMinutes),
                  valueStyle: textTheme.etaPrimary,
                ),
              ),
              Expanded(
                child: _TripEstimateMetric(
                  label: strings.priceLabel,
                  value: strings.priceValue(estimate.price),
                  valueStyle: textTheme.priceLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            strings.distanceValue(estimate.distanceKm),
            style: textTheme.distanceSecondary,
          ),
        ],
      ),
    );
  }
}

class _TripRequestFooter extends StatelessWidget {
  const _TripRequestFooter({
    required this.isLoading,
    required this.canConfirm,
    required this.label,
    required this.onConfirm,
  });

  final bool isLoading;
  final bool canConfirm;
  final String label;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: label,
            isFullWidth: true,
            isLoading: isLoading,
            onPressed: canConfirm ? onConfirm : null,
          ),
        ],
      ),
    );
  }
}

class _MapUnavailable extends StatelessWidget {
  const _MapUnavailable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: AppBanner(
          title: TripRequestStrings.of(context).mapUnavailableTitle,
          message: message,
          variant: AppBannerVariant.warning,
        ),
      ),
    );
  }
}

class _TripInstructionCard extends StatelessWidget {
  const _TripInstructionCard({
    required this.title,
    required this.description,
    required this.isReview,
  });

  final String title;
  final String description;
  final bool isReview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      margin: EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isReview ? Icons.check_circle_outline : Icons.place_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TripEstimateMetric extends StatelessWidget {
  const _TripEstimateMetric({
    required this.label,
    required this.value,
    required this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class _CenteredPin extends StatelessWidget {
  const _CenteredPin();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Icon(
        Icons.place,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

enum _TripSelectionStep { selectPickup, selectDestination, review }

class TripRequestStrings {
  TripRequestStrings(this.locale);

  final Locale locale;

  static TripRequestStrings of(BuildContext context) {
    return TripRequestStrings(Localizations.localeOf(context));
  }

  bool get _isPt => locale.languageCode.toLowerCase() == 'pt';

  String get requestTripTitle => _isPt ? 'Pedir viagem' : 'Request trip';
  String get pickupLabel => _isPt ? 'Recolha' : 'Pickup';
  String get destinationLabel => _isPt ? 'Destino' : 'Destination';
  String get locationPending =>
      _isPt ? 'Aguardando confirmação' : 'Waiting for confirmation';
  String get locationConfirmed =>
      _isPt ? 'Local confirmado' : 'Location confirmed';
  String get clearLabel => _isPt ? 'Limpar' : 'Clear';
  String get tripUpdateFailedTitle =>
      _isPt ? 'Falha ao atualizar a viagem' : 'Trip update failed';
  String get mapUnavailableTitle =>
      _isPt ? 'Mapa indisponível' : 'Map unavailable';
  String get mapDisabledMessage => _isPt
      ? 'O Google Maps está desativado nesta versão. Use a app móvel para pedir viagens.'
      : 'Google Maps is disabled for this build. Use the mobile app to request rides.';
  String get mapUnavailableMessage => _isPt
      ? 'O Google Maps está indisponível neste momento.'
      : 'Google Maps is unavailable right now.';
  String get selectPickupTitle =>
      _isPt ? 'Selecionar local de recolha' : 'Select pickup';
  String get selectPickupDescription => _isPt
      ? 'Desloque o mapa até ao ponto de recolha e confirme.'
      : 'Move the map to the pickup point and confirm.';
  String get selectDestinationTitle =>
      _isPt ? 'Selecionar destino' : 'Select destination';
  String get selectDestinationDescription => _isPt
      ? 'Ajuste o mapa até ao destino e confirme.'
      : 'Move the map to the destination and confirm.';
  String get reviewConfirmTitle =>
      _isPt ? 'Rever e confirmar' : 'Review & confirm';
  String get reviewConfirmDescription => _isPt
      ? 'Verifique a estimativa e confirme o pedido.'
      : 'Review the estimate and confirm the request.';
  String get confirmPickupCta =>
      _isPt ? 'Confirmar recolha' : 'Confirm pickup';
  String get confirmDestinationCta =>
      _isPt ? 'Confirmar destino' : 'Confirm destination';
  String get confirmRequestCta =>
      _isPt ? 'Confirmar pedido' : 'Confirm request';
  String get estimatedFareTitle =>
      _isPt ? 'Estimativa da viagem' : 'Estimated fare';
  String get etaLabel => _isPt ? 'Tempo estimado' : 'ETA';
  String get priceLabel => _isPt ? 'Preço' : 'Price';
  String distanceValue(double distanceKm) => _isPt
      ? '${distanceKm.toStringAsFixed(2)} km de distância'
      : '${distanceKm.toStringAsFixed(2)} km away';

  String etaValue(int minutes) =>
      _isPt ? '$minutes min' : '$minutes min';

  String priceValue(double price) =>
      _isPt ? '€${price.toStringAsFixed(2)}' : '€${price.toStringAsFixed(2)}';
}
