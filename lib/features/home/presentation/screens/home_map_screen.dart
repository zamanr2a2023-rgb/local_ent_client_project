import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../map/presentation/widgets/map_view.dart';

class HomeMapScreen extends StatelessWidget {
  const HomeMapScreen({
    super.key,
  });

  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(38.7223, -9.1393),
    zoom: 12,
  );

  @override
  Widget build(BuildContext context) {
    return MapView(
      markers: const {},
      cameraPosition: _defaultCamera,
      myLocationEnabled: true,
    );
  }
}
