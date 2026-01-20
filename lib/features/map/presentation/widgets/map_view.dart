import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/config/build_config.dart';

class MapView extends StatelessWidget {
  const MapView({
    super.key,
    required this.markers,
    required this.cameraPosition,
    this.polylines = const {},
    this.onCameraMove,
    this.onCameraMoveStarted,
    this.onCameraIdle,
    this.myLocationEnabled = false,
    this.onMapCreated,
    this.disabledPlaceholder,
    this.mapStyle,
    this.padding,
    this.onTap,
  });

  final Set<Marker> markers;
  final CameraPosition cameraPosition;
  final Set<Polyline> polylines;
  final ValueChanged<CameraPosition>? onCameraMove;
  final VoidCallback? onCameraMoveStarted;
  final VoidCallback? onCameraIdle;
  final bool myLocationEnabled;
  final ValueChanged<GoogleMapController>? onMapCreated;
  final Widget? disabledPlaceholder;
  final String? mapStyle;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!BuildConfig.enableGoogleMaps) {
      debugPrint('MapView: Google Maps disabled for this build.');
      return disabledPlaceholder ?? const SizedBox.shrink();
    }

    return GoogleMap(
      initialCameraPosition: cameraPosition,
      style: mapStyle,
      markers: markers,
      polylines: polylines,
      myLocationEnabled: myLocationEnabled,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      rotateGesturesEnabled: true,
      onCameraMoveStarted: onCameraMoveStarted,
      onCameraMove: onCameraMove,
      onCameraIdle: onCameraIdle,
      onTap: onTap == null ? null : (_) => onTap?.call(),
      padding: padding ?? EdgeInsets.zero,
      onMapCreated: (controller) {
        debugPrint('MapView: Google Map ready.');
        onMapCreated?.call(controller);
      },
    );
  }
}
