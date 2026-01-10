import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../map/domain/entities/driver_location.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../bloc/trip_ui_state.dart';
import '../models/map_state.dart';

class TripMapStateMapper {
  const TripMapStateMapper();

  MapState fromTripUiState({
    required TripUiState tripUiState,
    required List<DriverLocation> drivers,
    required Trip? activeTrip,
    required CameraPosition defaultCamera,
    required GeoPoint fallbackPickup,
    required GeoPoint fallbackDestination,
    required Color routeColor,
    required String pickupLabel,
    required String destinationLabel,
  }) {
    final pickup = activeTrip?.pickup ?? fallbackPickup;
    final destination = activeTrip?.dropoff ?? fallbackDestination;
    final showDrivers = _showDriversForState(tripUiState);
    final markers = <Marker>{
      if (showDrivers) ..._buildDriverMarkers(drivers),
      if (_showPickupPin(tripUiState))
        _buildPin(
          id: 'pickup',
          position: pickup,
          label: pickupLabel,
        ),
      if (_showDestinationPin(tripUiState))
        _buildPin(
          id: 'destination',
          position: destination,
          label: destinationLabel,
        ),
    };
    final polylines = _buildRoutePolylines(tripUiState, activeTrip, routeColor);
    final cameraIntent = _cameraIntentForState(tripUiState);
    final cameraPosition =
        _cameraForIntent(cameraIntent, defaultCamera, pickup, destination);

    final mapState = MapState(
      pins: markers,
      routes: polylines,
      cameraPosition: cameraPosition,
      cameraIntent: cameraIntent,
      showDrivers: showDrivers,
    );

    log(
      'TripMapStateMapper: uiState=${tripUiState.name} '
      'drivers=${drivers.length} '
      'tripId=${activeTrip?.id ?? 'none'} '
      'status=${activeTrip?.status.name ?? 'none'} '
      'mapState=(${mapState.summary()}).',
      name: 'TripMapStateMapper',
    );

    return mapState;
  }

  bool _showDriversForState(TripUiState state) {
    switch (state) {
      case TripUiState.noActiveTrip:
      case TripUiState.pickupSelection:
      case TripUiState.destinationSelection:
      case TripUiState.tripPreview:
      case TripUiState.requestSubmitting:
      case TripUiState.matchingSearching:
        return true;
      case TripUiState.assignedPending:
      case TripUiState.driverEnRoute:
      case TripUiState.arrivedAtPickup:
      case TripUiState.inTrip:
      case TripUiState.arrivedDestination:
      case TripUiState.finalizationWindow:
      case TripUiState.completedReceipt:
      case TripUiState.canceled:
      case TripUiState.driverCanceled:
      case TripUiState.matchFailed:
      case TripUiState.recoveryRequired:
        return false;
    }
  }

  bool _showPickupPin(TripUiState state) {
    switch (state) {
      case TripUiState.noActiveTrip:
      case TripUiState.pickupSelection:
      case TripUiState.destinationSelection:
      case TripUiState.tripPreview:
      case TripUiState.requestSubmitting:
      case TripUiState.matchingSearching:
      case TripUiState.assignedPending:
      case TripUiState.driverEnRoute:
      case TripUiState.arrivedAtPickup:
      case TripUiState.inTrip:
      case TripUiState.arrivedDestination:
      case TripUiState.finalizationWindow:
      case TripUiState.completedReceipt:
      case TripUiState.canceled:
      case TripUiState.driverCanceled:
      case TripUiState.matchFailed:
      case TripUiState.recoveryRequired:
        return true;
    }
  }

  bool _showDestinationPin(TripUiState state) {
    switch (state) {
      case TripUiState.destinationSelection:
      case TripUiState.tripPreview:
      case TripUiState.requestSubmitting:
      case TripUiState.matchingSearching:
      case TripUiState.assignedPending:
      case TripUiState.driverEnRoute:
      case TripUiState.arrivedAtPickup:
      case TripUiState.inTrip:
      case TripUiState.arrivedDestination:
      case TripUiState.finalizationWindow:
      case TripUiState.completedReceipt:
      case TripUiState.canceled:
      case TripUiState.driverCanceled:
      case TripUiState.matchFailed:
      case TripUiState.recoveryRequired:
        return true;
      case TripUiState.noActiveTrip:
      case TripUiState.pickupSelection:
        return false;
    }
  }

  Set<Marker> _buildDriverMarkers(List<DriverLocation> drivers) {
    return drivers
        .map(
          (driver) => Marker(
            markerId: MarkerId('driver-${driver.id}'),
            position: LatLng(driver.latitude, driver.longitude),
            infoWindow: InfoWindow(title: driver.name),
          ),
        )
        .toSet();
  }

  Marker _buildPin({
    required String id,
    required GeoPoint position,
    required String label,
  }) {
    return Marker(
      markerId: MarkerId(id),
      position: LatLng(position.latitude, position.longitude),
      infoWindow: InfoWindow(title: label),
    );
  }

  Set<Polyline> _buildRoutePolylines(
    TripUiState state,
    Trip? activeTrip,
    Color routeColor,
  ) {
    if (!_showRouteForState(state)) {
      return const {};
    }
    if (activeTrip == null || activeTrip.routePoints.length < 2) {
      return const {};
    }
    final points = activeTrip.routePoints
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList(growable: false);
    return {
      Polyline(
        polylineId: const PolylineId('trip-route'),
        color: routeColor,
        width: 4,
        points: points,
      ),
    };
  }

  bool _showRouteForState(TripUiState state) {
    switch (state) {
      case TripUiState.tripPreview:
      case TripUiState.requestSubmitting:
      case TripUiState.matchingSearching:
      case TripUiState.assignedPending:
      case TripUiState.driverEnRoute:
      case TripUiState.arrivedAtPickup:
      case TripUiState.inTrip:
      case TripUiState.arrivedDestination:
      case TripUiState.finalizationWindow:
      case TripUiState.completedReceipt:
        return true;
      case TripUiState.noActiveTrip:
      case TripUiState.pickupSelection:
      case TripUiState.destinationSelection:
      case TripUiState.canceled:
      case TripUiState.driverCanceled:
      case TripUiState.matchFailed:
      case TripUiState.recoveryRequired:
        return false;
    }
  }

  MapCameraIntent _cameraIntentForState(TripUiState state) {
    switch (state) {
      case TripUiState.noActiveTrip:
        return MapCameraIntent.overview;
      case TripUiState.pickupSelection:
      case TripUiState.destinationSelection:
      case TripUiState.tripPreview:
      case TripUiState.requestSubmitting:
      case TripUiState.matchingSearching:
      case TripUiState.assignedPending:
      case TripUiState.driverEnRoute:
      case TripUiState.arrivedAtPickup:
        return MapCameraIntent.pickupFocus;
      case TripUiState.inTrip:
      case TripUiState.arrivedDestination:
      case TripUiState.finalizationWindow:
      case TripUiState.completedReceipt:
        return MapCameraIntent.destinationFocus;
      case TripUiState.canceled:
      case TripUiState.driverCanceled:
      case TripUiState.matchFailed:
      case TripUiState.recoveryRequired:
        return MapCameraIntent.overview;
    }
  }

  CameraPosition _cameraForIntent(
    MapCameraIntent intent,
    CameraPosition defaultCamera,
    GeoPoint pickup,
    GeoPoint destination,
  ) {
    switch (intent) {
      case MapCameraIntent.pickupFocus:
        return CameraPosition(
          target: LatLng(pickup.latitude, pickup.longitude),
          zoom: defaultCamera.zoom,
        );
      case MapCameraIntent.destinationFocus:
        return CameraPosition(
          target: LatLng(destination.latitude, destination.longitude),
          zoom: defaultCamera.zoom,
        );
      case MapCameraIntent.overview:
        return defaultCamera;
    }
  }
}
