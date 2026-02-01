import '../services/trip_extension_window_policy.dart';

class GetExtensionWindowRemaining {
  const GetExtensionWindowRemaining(this._policy);

  final TripExtensionWindowPolicy _policy;

  Duration call({
    required DateTime? startedAt,
    required DateTime now,
  }) {
    return _policy.remaining(startedAt, now);
  }
}
