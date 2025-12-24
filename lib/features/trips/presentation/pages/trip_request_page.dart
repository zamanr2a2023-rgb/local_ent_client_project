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

  static const CameraPosition _fallbackCamera = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 13,
  );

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
                            'Request trip',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TripLocationCard(
                        title: 'Pickup',
                        value: _pickup,
                        onClear: _pickup == null ? null : _clearPickup,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TripLocationCard(
                        title: 'Destination',
                        value: _destination,
                        onClear: _destination == null ? null : _clearDestination,
                      ),
                      if (state.status == TripStateStatus.failure &&
                          state.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        AppBanner(
                          title: 'Trip update failed',
                          message: state.errorMessage!,
                          variant: AppBannerVariant.error,
                        ),
                      ],
                      if (_shouldShowEstimate(state)) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _TripEstimateCard(state: state),
                      ],
                      const Spacer(),
                      _TripRequestFooter(
                        isLoading: state.status == TripStateStatus.loading,
                        canConfirm: _canConfirm(state),
                        onConfirm: () => _confirmTrip(context),
                      ),
                    ],
                  ),
                ),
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
        if (!BuildConfig.enableGoogleMaps) {
          return _MapUnavailable(
            message:
                'Google Maps is disabled for this build. Use the mobile app to request rides.',
          );
        }

        if (availabilityState.status == MapAvailabilityStatus.loading) {
          return const Center(child: AppLoadingIndicator());
        }

        if (availabilityState.status == MapAvailabilityStatus.unavailable) {
          return _MapUnavailable(
            message: availabilityState.message ??
                'Google Maps is unavailable right now.',
          );
        }

        return GoogleMap(
          initialCameraPosition: _initialCameraPosition(),
          markers: _buildMarkers(),
          polylines: _buildPolylines(state),
          onLongPress: _handleMapLongPress,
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
      return CameraPosition(
        target: LatLng(driverLocation.latitude, driverLocation.longitude),
        zoom: 14,
      );
    }
    return _fallbackCamera;
  }

  void _handleMapLongPress(LatLng latLng) {
    setState(() {
      if (_pickup == null) {
        _pickup = latLng;
        debugPrint('TripRequestPage: pickup selected at $latLng.');
      } else {
        _destination = latLng;
        debugPrint('TripRequestPage: destination selected at $latLng.');
      }
    });

    if (_pickup != null && _destination != null) {
      context.read<TripBloc>().add(
            TripEstimateRequested(
              pickup: _toEntity(_pickup!),
              destination: _toEntity(_destination!),
              driverId: widget.driver.id,
            ),
          );
    }
  }

  Set<Marker> _buildMarkers() {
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
          infoWindow: const InfoWindow(title: 'Pickup'),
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
          infoWindow: const InfoWindow(title: 'Destination'),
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

  bool _canConfirm(TripState state) {
    return _pickup != null &&
        _destination != null &&
        state.fareEstimate != null &&
        state.status != TripStateStatus.loading;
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
    });
  }

  void _clearDestination() {
    setState(() {
      _destination = null;
    });
  }

  LatLngEntity _toEntity(LatLng latLng) {
    return LatLngEntity(latitude: latLng.latitude, longitude: latLng.longitude);
  }
}

class _TripLocationCard extends StatelessWidget {
  const _TripLocationCard({
    required this.title,
    required this.value,
    this.onClear,
  });

  final String title;
  final LatLng? value;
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
                  value == null
                      ? 'Long-press on the map to set.'
                      : '${value!.latitude.toStringAsFixed(5)}, '
                          '${value!.longitude.toStringAsFixed(5)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (onClear != null)
            TextButton(
              onPressed: onClear,
              child: const Text('Clear'),
            ),
        ],
      ),
    );
  }
}

class _TripEstimateCard extends StatelessWidget {
  const _TripEstimateCard({required this.state});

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
            'Estimated fare',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${estimate.distanceKm.toStringAsFixed(2)} km',
                  style: textTheme.distanceSecondary,
                ),
                TextSpan(text: ' • ', style: textTheme.bodyMedium),
                TextSpan(
                  text: '${estimate.durationMinutes} min',
                  style: textTheme.etaPrimary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Price: ${estimate.price.toStringAsFixed(2)}',
            style: textTheme.priceLarge,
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
    required this.onConfirm,
  });

  final bool isLoading;
  final bool canConfirm;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: 'Confirm request',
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
          title: 'Map unavailable',
          message: message,
          variant: AppBannerVariant.warning,
        ),
      ),
    );
  }
}
