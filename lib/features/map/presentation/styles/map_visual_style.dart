import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapVisualStyle {
  const MapVisualStyle._();

  static const double pickupHue = BitmapDescriptor.hueGreen;
  static const double destinationHue = BitmapDescriptor.hueRed;
  static const double driverHue = BitmapDescriptor.hueBlue;
  static const double driverHighlightHue = BitmapDescriptor.hueAzure;
  static const double pickupDeemphasizedAlpha = 0.5;
  static const double destinationDeemphasizedAlpha = 0.5;

  static Marker pickupMarker({
    required LatLng position,
    required String label,
  }) {
    return _marker(
      id: 'pickup',
      position: position,
      label: label,
      hue: pickupHue,
    );
  }

  static Marker pickupMarkerDeemphasized({
    required LatLng position,
    required String label,
  }) {
    return _marker(
      id: 'pickup',
      position: position,
      label: label,
      hue: pickupHue,
      alpha: pickupDeemphasizedAlpha,
    );
  }

  static Marker destinationMarker({
    required LatLng position,
    required String label,
  }) {
    return _marker(
      id: 'destination',
      position: position,
      label: label,
      hue: destinationHue,
    );
  }

  static Marker destinationMarkerDeemphasized({
    required LatLng position,
    required String label,
  }) {
    return _marker(
      id: 'destination',
      position: position,
      label: label,
      hue: destinationHue,
      alpha: destinationDeemphasizedAlpha,
    );
  }

  static Marker driverMarker({
    required String id,
    required LatLng position,
    required String label,
    String? snippet,
    bool isHighlighted = false,
    double? rotation,
    Offset? anchor,
    VoidCallback? onTap,
  }) {
    return _marker(
      id: id,
      position: position,
      label: label,
      snippet: snippet,
      hue: isHighlighted ? driverHighlightHue : driverHue,
      rotation: rotation,
      anchor: anchor,
      onTap: onTap,
    );
  }

  static Polyline routePolyline({
    required BuildContext context,
    required List<LatLng> points,
  }) {
    return Polyline(
      polylineId: const PolylineId('route'),
      points: points,
      color: Theme.of(context).colorScheme.primary,
      width: 5,
    );
  }

  static Marker _marker({
    required String id,
    required LatLng position,
    required String label,
    required double hue,
    String? snippet,
    double alpha = 1,
    double? rotation,
    Offset? anchor,
    VoidCallback? onTap,
  }) {
    return Marker(
      markerId: MarkerId(id),
      position: position,
      infoWindow: InfoWindow(title: label, snippet: snippet),
      icon: BitmapDescriptor.defaultMarkerWithHue(hue),
      alpha: alpha,
      rotation: rotation ?? 0,
      anchor: anchor ?? const Offset(0.5, 1),
      onTap: onTap,
    );
  }
}
