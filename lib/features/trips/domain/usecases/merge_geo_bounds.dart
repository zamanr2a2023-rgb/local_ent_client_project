import 'dart:developer' as developer;
import 'dart:math' as math;

import '../entities/geo_bounds.dart';

class MergeGeoBounds {
  const MergeGeoBounds();

  GeoBounds? call(List<GeoBounds> boundsList) {
    if (boundsList.isEmpty) {
      developer.log(
        'Sem limites para combinar.',
        name: 'MergeGeoBounds',
      );
      return null;
    }
    double minLat = boundsList.first.minLat;
    double maxLat = boundsList.first.maxLat;
    double minLng = boundsList.first.minLng;
    double maxLng = boundsList.first.maxLng;
    for (final bounds in boundsList.skip(1)) {
      minLat = math.min(minLat, bounds.minLat);
      maxLat = math.max(maxLat, bounds.maxLat);
      minLng = math.min(minLng, bounds.minLng);
      maxLng = math.max(maxLng, bounds.maxLng);
    }
    developer.log(
      'Limites combinados calculados (${boundsList.length} segmentos).',
      name: 'MergeGeoBounds',
    );
    return GeoBounds(
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      maxLng: maxLng,
    );
  }
}
