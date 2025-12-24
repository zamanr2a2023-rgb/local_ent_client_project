import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/map_availability_messages.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../drivers/domain/entities/driver.dart';
import '../../../drivers/domain/entities/driver_live_location.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/styles/map_style.dart';
import '../../../map/presentation/styles/map_visual_style.dart';
import '../../../map/presentation/widgets/map_overlay.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../domain/entities/lat_lng.dart';
import '../../domain/usecases/estimate_fare.dart';
import '../../domain/usecases/fetch_route_polyline.dart';
import '../../domain/usecases/request_trip.dart';
import '../../domain/usecases/update_trip_status.dart';
import '../../domain/usecases/watch_trip.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_event.dart';
import '../bloc/trip_failure_reason.dart';
import '../bloc/trip_state.dart';
import 'trip_tracking_page.dart';

class TripRequestPage extends StatelessWidget {
  const TripRequestPage({
    super.key,
    required this.clientId,
    required this.clientName,
    required this.driver,
    this.driverLocation,
    this.destinationLabel,
  });

  final String clientId;
  final String clientName;
  final Driver driver;
  final DriverLiveLocation? driverLocation;
  final String? destinationLabel;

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
        destinationLabel: destinationLabel,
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
    this.destinationLabel,
  });

  final String clientId;
  final String clientName;
  final Driver driver;
  final DriverLiveLocation? driverLocation;
  final String? destinationLabel;

  @override
  State<_TripRequestView> createState() => _TripRequestViewState();
}

class _TripRequestViewState extends State<_TripRequestView> {
  LatLng? _pickup;
  LatLng? _destination;
  bool _hasNavigated = false;
  LatLng _mapCenter = _fallbackCamera.target;
  _TripSelectionStep _selectionStep = _TripSelectionStep.selectPickup;
  late final TextEditingController _destinationController;

  static const CameraPosition _fallbackCamera = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 13,
  );

  @override
  void initState() {
    super.initState();
    _destinationController = TextEditingController(
      text: widget.destinationLabel,
    );
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              MapOverlay(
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
                          context.l10n.requestTripTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _TripInstructionCard(
                              title: _instructionTitle(context),
                              description: _instructionDescription(context),
                              isReview:
                                  _selectionStep == _TripSelectionStep.review,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _TripDestinationInputCard(
                              controller: _destinationController,
                              onChanged: (value) {
                                setState(() {});
                                if (value.isNotEmpty) {
                                  debugPrint(
                                    'TripRequestPage: destination input updated.',
                                  );
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _TripLocationCard(
                              title: context.l10n.pickupLabel,
                              status: _pickup == null
                                  ? context.l10n.locationPending
                                  : context.l10n.locationConfirmed,
                              onClear: _pickup == null ? null : _clearPickup,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _TripLocationCard(
                              title: context.l10n.destinationLabel,
                              status: _destination == null
                                  ? context.l10n.locationPending
                                  : context.l10n.locationConfirmed,
                              subtitle: _destinationController.text.isEmpty
                                  ? null
                                  : _destinationController.text,
                              onClear: _destination == null
                                  ? null
                                  : _clearDestination,
                            ),
                            if (state.status == TripStateStatus.failure &&
                                state.failureReason != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              AppBanner(
                                title: context.l10n.tripUpdateFailedTitle,
                                message: _tripFailureMessage(
                                  context,
                                  state.failureReason,
                                ),
                                variant: AppBannerVariant.error,
                              ),
                            ],
                            if (_shouldShowEstimate(state) &&
                                _selectionStep == _TripSelectionStep.review) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _TripEstimateCard(
                                state: state,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildFooter(context, state),
                  ],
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
        if (availabilityState.status == MapAvailabilityStatus.loading) {
          return const Center(child: AppLoadingIndicator());
        }

        if (availabilityState.status == MapAvailabilityStatus.unavailable) {
          return _MapUnavailable(
            message: mapAvailabilityMessage(
              context,
              availabilityState.reason,
            ),
          );
        }

        return MapView(
          cameraPosition: _initialCameraPosition(),
          markers: _buildMarkers(context),
          polylines: _buildPolylines(context, state),
          onCameraMove: (position) => _mapCenter = position.target,
          onMapCreated: (_) {
            log('TripRequestPage: map ready.', name: 'TripRequestPage');
          },
          disabledPlaceholder: _MapUnavailable(
            message: context.l10n.mapDisabledMessage,
          ),
          mapStyle: MapStyle.premium,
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

  Set<Marker> _buildMarkers(BuildContext context) {
    final markers = <Marker>{};
    final driverLocation = widget.driverLocation;
    if (driverLocation != null) {
      markers.add(
        MapVisualStyle.driverMarker(
          id: 'driver-${widget.driver.id}',
          position: LatLng(driverLocation.latitude, driverLocation.longitude),
          label: widget.driver.name,
          snippet:
              '${widget.driver.vehicleModel} • ${widget.driver.vehiclePlate}',
          isHighlighted: true,
        ),
      );
    }
    if (_pickup != null) {
      markers.add(
        MapVisualStyle.pickupMarker(
          position: _pickup!,
          label: context.l10n.pickupLabel,
        ),
      );
    }
    if (_destination != null) {
      markers.add(
        MapVisualStyle.destinationMarker(
          position: _destination!,
          label: context.l10n.destinationLabel,
        ),
      );
    }
    return markers;
  }

  Set<Polyline> _buildPolylines(
    BuildContext context,
    TripState state,
  ) {
    if (!_shouldShowEstimate(state) || state.polyline == null) {
      return {};
    }

    return {
      MapVisualStyle.routePolyline(
        context: context,
        points: state.polyline!,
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

  String _instructionTitle(BuildContext context) {
    final l10n = context.l10n;
    switch (_selectionStep) {
      case _TripSelectionStep.selectPickup:
        return l10n.selectPickupTitle;
      case _TripSelectionStep.selectDestination:
        return l10n.selectDestinationTitle;
      case _TripSelectionStep.review:
        return l10n.reviewConfirmTitle;
    }
  }

  String _instructionDescription(BuildContext context) {
    final l10n = context.l10n;
    switch (_selectionStep) {
      case _TripSelectionStep.selectPickup:
        return l10n.selectPickupDescription;
      case _TripSelectionStep.selectDestination:
        return l10n.selectDestinationDescription;
      case _TripSelectionStep.review:
        return l10n.reviewConfirmDescription;
    }
  }

  Widget _buildFooter(
    BuildContext context,
    TripState state,
  ) {
    final l10n = context.l10n;
    switch (_selectionStep) {
      case _TripSelectionStep.selectPickup:
        return _TripRequestFooter(
          isLoading: state.status == TripStateStatus.loading,
          canConfirm: _canConfirmPickup(state),
          label: l10n.confirmPickupCta,
          onConfirm: _confirmPickup,
        );
      case _TripSelectionStep.selectDestination:
        return _TripRequestFooter(
          isLoading: state.status == TripStateStatus.loading,
          canConfirm: _canConfirmDestination(state),
          label: l10n.confirmDestinationCta,
          onConfirm: _confirmDestination,
        );
      case _TripSelectionStep.review:
        return _TripRequestFooter(
          isLoading: state.status == TripStateStatus.loading,
          canConfirm: _canConfirmTrip(state),
          label: l10n.confirmRequestCta,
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
    this.subtitle,
    this.onClear,
  });

  final String title;
  final String status;
  final String? subtitle;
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
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ],
            ),
          ),
          if (onClear != null)
            TextButton(
              onPressed: onClear,
              child: Text(context.l10n.clearAction),
            ),
        ],
      ),
    );
  }
}

class _TripDestinationInputCard extends StatelessWidget {
  const _TripDestinationInputCard({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.destinationInputTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: controller,
            labelText: context.l10n.destinationInputLabel,
            hintText: context.l10n.destinationInputHint,
            prefixIcon: const Icon(Icons.search),
            textInputAction: TextInputAction.search,
            onChanged: onChanged,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.destinationInputHelper,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _TripEstimateCard extends StatelessWidget {
  const _TripEstimateCard({
    required this.state,
  });

  final TripState state;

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
            context.l10n.estimatedFareTitle,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _TripEstimateMetric(
                  label: context.l10n.tripEtaLabel,
                  value: context.l10n.durationMinutesValue(
                    formatDecimal(
                      context,
                      estimate.durationMinutes.toDouble(),
                      0,
                    ),
                  ),
                  valueStyle: textTheme.etaPrimary,
                ),
              ),
              Expanded(
                child: _TripEstimateMetric(
                  label: context.l10n.tripFareLabel,
                  value: context.l10n.priceValue(
                    formatCurrency(context, estimate.price),
                  ),
                  valueStyle: textTheme.priceLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.distanceValue(
              formatDecimal(context, estimate.distanceKm, 2),
            ),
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
          title: context.l10n.mapUnavailableTitle,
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

String _tripFailureMessage(
  BuildContext context,
  TripFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? TripFailureReason.requestFailed) {
    case TripFailureReason.estimateFailed:
      return l10n.tripEstimateFailedMessage;
    case TripFailureReason.requestFailed:
      return l10n.tripRequestFailedMessage;
    case TripFailureReason.watchFailed:
      return l10n.tripWatchFailedMessage;
    case TripFailureReason.updateFailed:
      return l10n.tripUpdateFailedMessage;
  }
}
