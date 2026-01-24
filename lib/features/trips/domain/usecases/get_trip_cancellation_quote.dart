import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_cancellation_quote.dart';
import '../repositories/trip_cancellation_settings_repository.dart';
import '../services/trip_cancellation_policy.dart';

class GetTripCancellationQuote {
  GetTripCancellationQuote(
    this._settingsRepository,
    this._policy,
  );

  final TripCancellationSettingsRepository _settingsRepository;
  final TripCancellationPolicy _policy;

  Future<TripCancellationQuote> call(Trip trip) async {
    developer.log(
      'A obter estimativa de cancelamento para ${trip.id}.',
      name: 'GetTripCancellationQuote',
    );
    final settings = await _settingsRepository.fetchSettings();
    return _policy.quoteForClient(trip: trip, settings: settings);
  }
}
