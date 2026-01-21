import 'map_state.dart';

class HomeMapModel {
  const HomeMapModel({
    required this.state,
    required this.isAvailable,
    required this.snapPoints,
    required this.isInteractionLocked,
    required this.isTripPreview,
  });

  final MapState state;
  final bool isAvailable;
  final List<double> snapPoints;
  final bool isInteractionLocked;
  final bool isTripPreview;

  double get maxOverlayHeightFactor => snapPoints.last;
}
