class Env {
  const Env._();

  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );
  static const String googleDirectionsApiKey = String.fromEnvironment(
    'GOOGLE_DIRECTIONS_API_KEY',
  );

  static const String realtimeDatabaseUrl = String.fromEnvironment(
    'REALTIME_DATABASE_URL',
  );
}
