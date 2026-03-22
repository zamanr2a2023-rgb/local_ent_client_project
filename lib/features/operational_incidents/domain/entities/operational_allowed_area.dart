import 'operational_coordinate.dart';

class OperationalAllowedArea {
  const OperationalAllowedArea({
    required this.center,
    required this.radiusMeters,
    this.label,
  });

  final String? label;
  final OperationalCoordinate center;
  final double radiusMeters;
}
