import 'map_state.dart';

class HomeMapModel {
  const HomeMapModel({
    required this.state,
    required this.isAvailable,
    required this.snapPoints,
    required this.isInteractionLocked,
  });

  final MapState state;
  final bool isAvailable;
  final List<double> snapPoints;
  final bool isInteractionLocked;

  double get maxOverlayHeightFactor => snapPoints.last;
}
