import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../map/domain/entities/driver_location.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../../app/home/models/map_overlay_model.dart';
import '../../../../app/home/models/map_state.dart';

class TripMapStateMapper {
  const TripMapStateMapper();

  MapState fromOverlay({
    required MapOverlayModel overlay,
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
    final markers = <Marker>{
      if (overlay.showDrivers) ..._buildDriverMarkers(drivers),
      if (overlay.showPickupPin)
        _buildPin(
          id: 'pickup',
          position: pickup,
          label: pickupLabel,
        ),
      if (overlay.showDestinationPin)
        _buildPin(
          id: 'destination',
          position: destination,
          label: destinationLabel,
        ),
    };
    final polylines = overlay.showRoute
        ? _buildRoutePolylines(activeTrip, routeColor)
        : const {};
    final cameraIntent = overlay.cameraIntent;
    final cameraPosition =
        _cameraForIntent(cameraIntent, defaultCamera, pickup, destination);
    final routeIdentity = _routeIdentityFor(activeTrip, polylines);

    final mapState = MapState(
      pins: markers,
      routes: polylines,
      cameraPosition: cameraPosition,
      cameraIntent: cameraIntent,
      showDrivers: overlay.showDrivers,
      pinEditingMode: overlay.pinEditingMode,
      isFollowModeEnabled: overlay.isFollowModeEnabled,
      fitBoundsRouteId: routeIdentity,
    );

    log(
      'TripMapStateMapper: intent=${overlay.cameraIntent.name} '
      'drivers=${drivers.length} '
      'tripId=${activeTrip?.id ?? 'none'} '
      'status=${activeTrip?.status.name ?? 'none'} '
      'mapState=(${mapState.summary()}).',
      name: 'TripMapStateMapper',
    );

    return mapState;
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
    Trip? activeTrip,
    Color routeColor,
  ) {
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

  String? _routeIdentityFor(
    Trip? activeTrip,
    Set<Polyline> polylines,
  ) {
    if (activeTrip == null || polylines.isEmpty) {
      return null;
    }
    return activeTrip.id;
  }
}
