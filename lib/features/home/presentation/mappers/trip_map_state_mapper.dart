import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../map/presentation/styles/map_visual_style.dart';
import '../../../map/domain/entities/driver_location.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../domain/entities/trip_preview.dart';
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
    required int fitBoundsRevision,
    HomeTripRoute? previewRoute,
  }) {
    final pickup = activeTrip?.pickup ?? fallbackPickup;
    final destination = activeTrip?.dropoff ?? fallbackDestination;
    final isPickupSelection =
        overlay.pinEditingMode == MapPinEditingMode.pickup;
    final isDestinationSelection =
        overlay.pinEditingMode == MapPinEditingMode.destination;
    final driverMarkers = overlay.showDrivers
        ? _buildDriverMarkers(drivers)
        : <Marker>{};
    final activeDriverMarker = overlay.showDrivers
        ? _buildActiveDriverMarker(
            activeTrip: activeTrip,
            drivers: drivers,
          )
        : null;
    final markers = <Marker>{
      if (overlay.showDrivers) ...driverMarkers,
      if (activeDriverMarker != null) activeDriverMarker,
      if (overlay.showPickupPin)
        _buildPin(
          id: 'pickup',
          position: pickup,
          label: pickupLabel,
          isDeemphasized: isDestinationSelection,
        ),
      if (overlay.showDestinationPin)
        _buildPin(
          id: 'destination',
          position: destination,
          label: destinationLabel,
          isDeemphasized: isPickupSelection,
        ),
    };
    if (isPickupSelection && overlay.showDestinationPin) {
      log(
        'TripMapStateMapper: destination marker de-emphasized during pickup selection.',
        name: 'TripMapStateMapper',
      );
    }
    if (isDestinationSelection && overlay.showPickupPin) {
      log(
        'TripMapStateMapper: pickup marker de-emphasized during destination selection.',
        name: 'TripMapStateMapper',
      );
    }
    final polylines = overlay.showRoute
        ? _buildRoutePolylines(
            activeTrip: activeTrip,
            previewRoute: previewRoute,
            routeColor: routeColor,
          )
        : <Polyline>{};
    final cameraIntent = overlay.cameraIntent;
    final cameraPosition = _cameraForIntent(
      cameraIntent,
      defaultCamera,
      pickup,
      destination,
    );
    final routeIdentity = _routeIdentityFor(
      activeTrip: activeTrip,
      previewRoute: previewRoute,
      polylines: polylines,
      pickupPoint: pickup,
      destinationPoint: destination,
    );

    final fitBoundsRouteId =
        routeIdentity == null ? null : '$routeIdentity-rev$fitBoundsRevision';

    final mapState = MapState(
      pins: markers,
      routes: polylines,
      cameraPosition: cameraPosition,
      cameraIntent: cameraIntent,
      showDrivers: overlay.showDrivers,
      pinEditingMode: overlay.pinEditingMode,
      isFollowModeEnabled: overlay.isFollowModeEnabled,
      followModeRevision: overlay.followModeRevision,
      fitBoundsRouteId: fitBoundsRouteId,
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

  Marker? _buildActiveDriverMarker({
    required Trip? activeTrip,
    required List<DriverLocation> drivers,
  }) {
    final trip = activeTrip;
    final driverId = trip?.driverId;
    if (trip == null || driverId == null) {
      return null;
    }
    if (drivers.any((driver) => driver.id == driverId)) {
      return null;
    }
    final position = _activeDriverPosition(trip);
    log(
      'TripMapStateMapper: active driver $driverId not in available list; '
      'deriving marker from ${position.source}.',
      name: 'TripMapStateMapper',
    );
    return Marker(
      markerId: MarkerId('active-driver-$driverId'),
      position: LatLng(position.point.latitude, position.point.longitude),
    );
  }

  _ActiveDriverPosition _activeDriverPosition(Trip trip) {
    final routePoints = trip.routePoints;
    if (routePoints.isNotEmpty) {
      return _ActiveDriverPosition(routePoints.last, 'route');
    }
    return _ActiveDriverPosition(trip.pickup, 'pickup');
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
    bool isDeemphasized = false,
  }) {
    final markerPosition = LatLng(position.latitude, position.longitude);
    if (id == 'pickup') {
      return isDeemphasized
          ? MapVisualStyle.pickupMarkerDeemphasized(
              position: markerPosition,
              label: label,
            )
          : MapVisualStyle.pickupMarker(
              position: markerPosition,
              label: label,
            );
    }
    if (id == 'destination') {
      return isDeemphasized
          ? MapVisualStyle.destinationMarkerDeemphasized(
              position: markerPosition,
              label: label,
            )
          : MapVisualStyle.destinationMarker(
              position: markerPosition,
              label: label,
            );
    }
    return Marker(
      markerId: MarkerId(id),
      position: markerPosition,
      infoWindow: InfoWindow(title: label),
    );
  }

  Set<Polyline> _buildRoutePolylines({
    required Trip? activeTrip,
    required HomeTripRoute? previewRoute,
    required Color routeColor,
  }) {
    // Active trip takes priority (more authoritative)
    if (activeTrip != null && activeTrip.routePoints.length >= 2) {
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
    // Fallback to preview route for TripPreview state
    if (previewRoute != null && previewRoute.points.length >= 2) {
      final points = previewRoute.points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList(growable: false);
      return {
        Polyline(
          polylineId: const PolylineId('preview-route'),
          color: routeColor,
          width: 4,
          points: points,
        ),
      };
    }
    return <Polyline>{};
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

  String? _routeIdentityFor({
    required Trip? activeTrip,
    required HomeTripRoute? previewRoute,
    required Set<Polyline> polylines,
    required GeoPoint pickupPoint,
    required GeoPoint destinationPoint,
  }) {
    // Active trip has highest priority
    if (activeTrip != null && polylines.isNotEmpty) {
      return 'trip-${activeTrip.id}';
    }
    // Preview route gets stable identity for bounds fitting
    if (previewRoute != null && polylines.isNotEmpty) {
      // Use deterministic ID based on coordinates to allow bounds fitting
      return 'preview-${pickupPoint.latitude.toStringAsFixed(4)}-${pickupPoint.longitude.toStringAsFixed(4)}-${destinationPoint.latitude.toStringAsFixed(4)}-${destinationPoint.longitude.toStringAsFixed(4)}';
    }
    // If we have both pins selected but no route, still trigger bounds to pins
    if (polylines.isNotEmpty ||
        (pickupPoint.latitude != destinationPoint.latitude ||
            pickupPoint.longitude != destinationPoint.longitude)) {
      return 'pins-${pickupPoint.latitude.toStringAsFixed(4)}-${pickupPoint.longitude.toStringAsFixed(4)}-${destinationPoint.latitude.toStringAsFixed(4)}-${destinationPoint.longitude.toStringAsFixed(4)}';
    }
    return null;
  }
}

class _ActiveDriverPosition {
  const _ActiveDriverPosition(this.point, this.source);

  final GeoPoint point;
  final String source;
}
