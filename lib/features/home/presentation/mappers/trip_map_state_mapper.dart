import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../map/domain/entities/driver_location.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../../../../app/home/models/map_state.dart';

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
    return switch (state) {
      NoActiveTrip() ||
      PickupSelectionState() ||
      DestinationSelectionState() ||
      TripPreviewState() ||
      RequestSubmittingState() ||
      MatchingSearchingState() =>
        true,
      AssignedPendingState() ||
      DriverEnRouteState() ||
      ArrivedAtPickupState() ||
      InTripState() ||
      ArrivedDestinationState() ||
      FinalizationWindowState() ||
      CompletedReceiptState() ||
      CanceledState() ||
      DriverCanceledState() ||
      MatchFailedState() ||
      RecoveryRequiredState() =>
        false,
    };
  }

  bool _showPickupPin(TripUiState state) {
    return switch (state) {
      NoActiveTrip() ||
      PickupSelectionState() ||
      DestinationSelectionState() ||
      TripPreviewState() ||
      RequestSubmittingState() ||
      MatchingSearchingState() ||
      AssignedPendingState() ||
      DriverEnRouteState() ||
      ArrivedAtPickupState() ||
      InTripState() ||
      ArrivedDestinationState() ||
      FinalizationWindowState() ||
      CompletedReceiptState() ||
      CanceledState() ||
      DriverCanceledState() ||
      MatchFailedState() ||
      RecoveryRequiredState() =>
        true,
    };
  }

  bool _showDestinationPin(TripUiState state) {
    return switch (state) {
      DestinationSelectionState() ||
      TripPreviewState() ||
      RequestSubmittingState() ||
      MatchingSearchingState() ||
      AssignedPendingState() ||
      DriverEnRouteState() ||
      ArrivedAtPickupState() ||
      InTripState() ||
      ArrivedDestinationState() ||
      FinalizationWindowState() ||
      CompletedReceiptState() ||
      CanceledState() ||
      DriverCanceledState() ||
      MatchFailedState() ||
      RecoveryRequiredState() =>
        true,
      NoActiveTrip() || PickupSelectionState() => false,
    };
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
    return switch (state) {
      TripPreviewState() ||
      RequestSubmittingState() ||
      MatchingSearchingState() ||
      AssignedPendingState() ||
      DriverEnRouteState() ||
      ArrivedAtPickupState() ||
      InTripState() ||
      ArrivedDestinationState() ||
      FinalizationWindowState() ||
      CompletedReceiptState() =>
        true,
      NoActiveTrip() ||
      PickupSelectionState() ||
      DestinationSelectionState() ||
      CanceledState() ||
      DriverCanceledState() ||
      MatchFailedState() ||
      RecoveryRequiredState() =>
        false,
    };
  }

  MapCameraIntent _cameraIntentForState(TripUiState state) {
    return switch (state) {
      NoActiveTrip() => MapCameraIntent.overview,
      PickupSelectionState() ||
      DestinationSelectionState() ||
      TripPreviewState() ||
      RequestSubmittingState() ||
      MatchingSearchingState() ||
      AssignedPendingState() ||
      DriverEnRouteState() ||
      ArrivedAtPickupState() =>
        MapCameraIntent.pickupFocus,
      InTripState() ||
      ArrivedDestinationState() ||
      FinalizationWindowState() ||
      CompletedReceiptState() =>
        MapCameraIntent.destinationFocus,
      CanceledState() ||
      DriverCanceledState() ||
      MatchFailedState() ||
      RecoveryRequiredState() =>
        MapCameraIntent.overview,
    };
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
