import '../firestore_validation_builder.dart';

void validateOperationalLocation(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  bool required = false,
}) {
  final map = required
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (map == null) {
    return;
  }
  builder.optionalNum(map, 'latitude');
  builder.optionalNum(map, 'longitude');
  builder.optionalNum(map, 'heading');
  builder.optionalNum(map, 'speed');
  builder.optionalTimestamp(map, 'recordedAt');
  builder.optionalNonEmptyString(map, 'address');
}

void validateOperationalReplaySamples(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key,
) {
  final samples = builder.optionalList(data, key);
  if (samples == null) {
    return;
  }
  for (final sample in samples) {
    if (sample is! Map) {
      builder.warn('$key deve conter mapas.');
      continue;
    }
    final value = Map<String, dynamic>.from(sample);
    builder.optionalNum(value, 'latitude');
    builder.optionalNum(value, 'longitude');
    builder.optionalTimestamp(value, 'recordedAt');
  }
}

void validateOperationalExpectedRoute(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key,
) {
  final route = builder.optionalMap(data, key);
  if (route == null) {
    return;
  }
  builder.optionalNonEmptyString(route, 'routeKey');
  validateOperationalLocation(builder, route, 'origin');
  validateOperationalLocation(builder, route, 'destination');
  builder.optionalNonEmptyString(route, 'encodedPolyline');
  builder.optionalNum(route, 'distanceKm');
  builder.optionalNum(route, 'durationMinutes');
  builder.optionalBool(route, 'isFallback');
  builder.optionalTimestamp(route, 'fetchedAt');
}

void validateOperationalApprovalSummary(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key,
) {
  final summary = builder.optionalMap(data, key);
  if (summary == null) {
    return;
  }
  builder.optionalNonEmptyString(summary, 'approvalId');
  builder.optionalNonEmptyString(summary, 'reason');
  builder.optionalTimestamp(summary, 'expiresAt');
  builder.optionalNonEmptyString(summary, 'destinationLabel');
}

void validateOperationalCircularGeofence(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  bool required = false,
}) {
  final geofence = required
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (geofence == null) {
    return;
  }
  builder.optionalNonEmptyString(geofence, 'label');
  validateOperationalLocation(builder, geofence, 'center');
  builder.optionalNum(geofence, 'radiusMeters');
}

void validateOperationalDistanceMetrics(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  List<String> keys,
) {
  for (final key in keys) {
    builder.optionalNum(data, key);
  }
}
