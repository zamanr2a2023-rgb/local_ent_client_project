import 'operational_coordinate.dart';

class OperationalLocationSample extends OperationalCoordinate {
  const OperationalLocationSample({
    required super.latitude,
    required super.longitude,
    required this.recordedAt,
    this.heading,
    this.speed,
  });

  final double? heading;
  final double? speed;
  final DateTime recordedAt;
}
