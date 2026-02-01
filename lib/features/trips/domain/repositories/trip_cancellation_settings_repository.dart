import '../entities/trip_cancellation_settings.dart';

abstract class TripCancellationSettingsRepository {
  Future<TripCancellationSettings> fetchSettings();
}
