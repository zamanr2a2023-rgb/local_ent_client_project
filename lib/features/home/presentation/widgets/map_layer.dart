import 'package:flutter/material.dart';

import '../../../../app/home/models/home_map_model.dart';
import '../../../map/presentation/widgets/map_surface.dart';

class MapLayer extends StatelessWidget {
  const MapLayer({
    super.key,
    required this.model,
  });

  final HomeMapModel model;

  @override
  Widget build(BuildContext context) {
    final mapState = model.state;

    return IgnorePointer(
      ignoring: model.isInteractionLocked,
      child: MapSurface(
        cameraPosition: mapState.cameraPosition,
        markers: mapState.pins,
        polylines: mapState.routes,
        mapAvailable: model.isAvailable,
        maxOverlayHeightFactor: model.maxOverlayHeightFactor,
      ),
    );
  }
}
