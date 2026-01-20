import 'package:google_maps_flutter/google_maps_flutter.dart';

enum MapCameraIntent {
  overview,
  pickupFocus,
  destinationFocus,
}

enum MapPinEditingMode {
  none,
  pickup,
  destination,
}

class MapState {
  const MapState({
    required this.pins,
    required this.routes,
    required this.cameraPosition,
    required this.cameraIntent,
    required this.showDrivers,
    required this.pinEditingMode,
    required this.isFollowModeEnabled,
    required this.followModeRevision,
    this.fitBoundsRouteId,
  });

  final Set<Marker> pins;
  final Set<Polyline> routes;
  final CameraPosition cameraPosition;
  final MapCameraIntent cameraIntent;
  final bool showDrivers;
  final MapPinEditingMode pinEditingMode;
  final bool isFollowModeEnabled;
  final int followModeRevision;
  final String? fitBoundsRouteId;

  String summary() {
    return 'intent=${cameraIntent.name} drivers=$showDrivers '
        'edit=${pinEditingMode.name} follow=$isFollowModeEnabled '
        'followRev=$followModeRevision '
        'pins=${pins.length} routes=${routes.length} '
        'camera=${cameraPosition.target.latitude.toStringAsFixed(4)},'
        '${cameraPosition.target.longitude.toStringAsFixed(4)} '
        'zoom=${cameraPosition.zoom.toStringAsFixed(1)}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! MapState) {
      return false;
    }
    return cameraIntent == other.cameraIntent &&
        showDrivers == other.showDrivers &&
        pinEditingMode == other.pinEditingMode &&
        isFollowModeEnabled == other.isFollowModeEnabled &&
        followModeRevision == other.followModeRevision &&
        fitBoundsRouteId == other.fitBoundsRouteId &&
        cameraPosition.target.latitude == other.cameraPosition.target.latitude &&
        cameraPosition.target.longitude == other.cameraPosition.target.longitude &&
        cameraPosition.zoom == other.cameraPosition.zoom &&
        _markerIds(pins).length == _markerIds(other.pins).length &&
        _markerIds(pins).containsAll(_markerIds(other.pins)) &&
        _polylineIds(routes).length == _polylineIds(other.routes).length &&
        _polylineIds(routes).containsAll(_polylineIds(other.routes));
  }

  @override
  int get hashCode {
    return Object.hash(
      cameraIntent,
      showDrivers,
      pinEditingMode,
      isFollowModeEnabled,
      followModeRevision,
      fitBoundsRouteId,
      cameraPosition.target.latitude,
      cameraPosition.target.longitude,
      cameraPosition.zoom,
      Object.hashAll(_markerIds(pins)),
      Object.hashAll(_polylineIds(routes)),
    );
  }

  static Set<String> _markerIds(Set<Marker> markers) {
    return markers.map((marker) => marker.markerId.value).toSet();
  }

  static Set<String> _polylineIds(Set<Polyline> polylines) {
    return polylines.map((polyline) => polyline.polylineId.value).toSet();
  }
}
