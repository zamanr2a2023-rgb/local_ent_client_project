import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/config/build_config.dart';

class MapView extends StatelessWidget {
  const MapView({
    super.key,
    required this.markers,
    required this.cameraPosition,
    required this.onCameraMove,
    this.myLocationEnabled = false,
    this.onMapCreated,
  });

  final Set<Marker> markers;
  final CameraPosition cameraPosition;
  final ValueChanged<CameraPosition> onCameraMove;
  final bool myLocationEnabled;
  final ValueChanged<GoogleMapController>? onMapCreated;

  @override
  Widget build(BuildContext context) {
    if (!BuildConfig.enableGoogleMaps) {
      debugPrint('MapView: Google Maps disabled for this build.');
      return const SizedBox.shrink();
    }

    return GoogleMap(
      initialCameraPosition: cameraPosition,
      markers: markers,
      myLocationEnabled: myLocationEnabled,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      onCameraMove: onCameraMove,
      onMapCreated: (controller) {
        debugPrint('MapView: Google Map ready.');
        onMapCreated?.call(controller);
      },
    );
  }
}
