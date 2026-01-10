import 'package:flutter/material.dart';

import '../../../../app/l10n/number_formatters.dart';
import '../../../trips/domain/entities/geo_point.dart';

const GeoPoint defaultPickup =
    GeoPoint(latitude: 38.7223, longitude: -9.1393);
const GeoPoint defaultDestination =
    GeoPoint(latitude: 38.7369, longitude: -9.1427);

String formatCoordinateLabel(BuildContext context, GeoPoint point) {
  final latitude = formatDecimal(context, point.latitude, 4);
  final longitude = formatDecimal(context, point.longitude, 4);
  return '$latitude, $longitude';
}
