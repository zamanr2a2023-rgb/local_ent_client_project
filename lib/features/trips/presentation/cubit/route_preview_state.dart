import 'package:google_maps_flutter/google_maps_flutter.dart';

enum RoutePreviewStatus { initial, loading, success, failure }

class RoutePreviewState {
  const RoutePreviewState({
    required this.status,
    required this.polyline,
  });

  final RoutePreviewStatus status;
  final List<LatLng> polyline;

  factory RoutePreviewState.initial() {
    return const RoutePreviewState(
      status: RoutePreviewStatus.initial,
      polyline: [],
    );
  }

  RoutePreviewState copyWith({
    RoutePreviewStatus? status,
    List<LatLng>? polyline,
  }) {
    return RoutePreviewState(
      status: status ?? this.status,
      polyline: polyline ?? this.polyline,
    );
  }
}
