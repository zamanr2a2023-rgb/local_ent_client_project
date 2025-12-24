import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/driver_location.dart';
import 'map_failure_reason.dart';

enum MapStatus {
  initial,
  loading,
  ready,
  failure,
}

class MapState {
  const MapState({
    required this.status,
    required this.drivers,
    required this.markers,
    required this.cameraPosition,
    required this.zoom,
    this.failureReason,
  });

  final MapStatus status;
  final List<DriverLocation> drivers;
  final Set<Marker> markers;
  final CameraPosition cameraPosition;
  final double zoom;
  final MapFailureReason? failureReason;

  factory MapState.initial() {
    const initialTarget = LatLng(37.7749, -122.4194);
    return const MapState(
      status: MapStatus.initial,
      drivers: [],
      markers: {},
      cameraPosition: CameraPosition(target: initialTarget, zoom: 12.5),
      zoom: 12.5,
    );
  }

  MapState copyWith({
    MapStatus? status,
    List<DriverLocation>? drivers,
    Set<Marker>? markers,
    CameraPosition? cameraPosition,
    double? zoom,
    MapFailureReason? failureReason,
  }) {
    return MapState(
      status: status ?? this.status,
      drivers: drivers ?? this.drivers,
      markers: markers ?? this.markers,
      cameraPosition: cameraPosition ?? this.cameraPosition,
      zoom: zoom ?? this.zoom,
      failureReason: failureReason,
    );
  }
}
