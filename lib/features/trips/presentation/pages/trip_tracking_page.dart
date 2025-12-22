import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/config/build_config.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../drivers/domain/entities/driver.dart';
import '../../domain/entities/trip.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_event.dart';
import '../bloc/trip_state.dart';

class TripTrackingPage extends StatelessWidget {
  const TripTrackingPage({
    super.key,
    required this.driver,
    required this.clientName,
  });

  final Driver driver;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<TripBloc, TripState>(
        builder: (context, state) {
          return Stack(
            children: [
              _buildMapLayer(context, state),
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
                            'Trip tracking',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TripStatusCard(
                        driver: driver,
                        clientName: clientName,
                        state: state,
                      ),
                      const Spacer(),
                      _TripTrackingActions(state: state),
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

  Widget _buildMapLayer(BuildContext context, TripState state) {
    if (!BuildConfig.enableGoogleMaps) {
      return _MapUnavailable(
        message:
            'Google Maps is disabled for this build. Track trips on mobile instead.',
      );
    }

    if (state.status == TripStateStatus.loading && state.activeTrip == null) {
      return const Center(child: AppLoadingIndicator());
    }

    final trip = state.activeTrip;
    if (trip == null) {
      return _MapUnavailable(
        message: 'Trip data is not available yet.',
      );
    }

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(trip.pickup.latitude, trip.pickup.longitude),
        infoWindow: const InfoWindow(title: 'Pickup'),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueGreen,
        ),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: LatLng(trip.destination.latitude, trip.destination.longitude),
        infoWindow: const InfoWindow(title: 'Destination'),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueRed,
        ),
      ),
    };

    final polylines = state.polyline == null
        ? <Polyline>{}
        : {
            Polyline(
              polylineId: const PolylineId('route'),
              points: state.polyline!,
              color: Theme.of(context).colorScheme.primary,
              width: 5,
            ),
          };

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(trip.pickup.latitude, trip.pickup.longitude),
        zoom: 13,
      ),
      markers: markers,
      polylines: polylines,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      onMapCreated: (_) {
        log('TripTrackingPage: map ready.', name: 'TripTrackingPage');
      },
    );
  }
}

class _TripStatusCard extends StatelessWidget {
  const _TripStatusCard({
    required this.driver,
    required this.clientName,
    required this.state,
  });

  final Driver driver;
  final String clientName;
  final TripState state;

  @override
  Widget build(BuildContext context) {
    final trip = state.activeTrip;
    if (state.status == TripStateStatus.failure && state.errorMessage != null) {
      return AppBanner(
        title: 'Trip update failed',
        message: state.errorMessage!,
        variant: AppBannerVariant.error,
      );
    }

    if (trip == null) {
      return const AppCard(
        margin: EdgeInsets.zero,
        child: Text('Waiting for trip details...'),
      );
    }

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tracking ${driver.name}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Client: $clientName'),
          const SizedBox(height: AppSpacing.xs),
          Text('Vehicle: ${driver.vehicleModel} • ${driver.vehiclePlate}'),
          const SizedBox(height: AppSpacing.xs),
          Text('Status: ${trip.status.name.toUpperCase()}'),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Distance: ${trip.distanceKm.toStringAsFixed(2)} km • '
            '${trip.durationMinutes} min',
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Fare: ${trip.estimatedPrice.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
  }
}

class _TripTrackingActions extends StatelessWidget {
  const _TripTrackingActions({required this.state});

  final TripState state;

  @override
  Widget build(BuildContext context) {
    final trip = state.activeTrip;
    final isCancellable = trip != null &&
        trip.status != TripStatus.cancelled &&
        trip.status != TripStatus.completed;

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: 'Cancel trip',
            variant: AppButtonVariant.danger,
            isFullWidth: true,
            onPressed: isCancellable
                ? () {
                    debugPrint(
                      'TripTrackingPage: cancelling tripId=${trip.id}.',
                    );
                    context.read<TripBloc>().add(TripCancelled(trip.id));
                  }
                : null,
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
