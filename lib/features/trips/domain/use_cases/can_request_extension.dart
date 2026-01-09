import 'dart:developer';

import '../../../../core/time/clock.dart';
import '../entities/extension_request_status.dart';
import '../entities/trip.dart';
import '../entities/trip_status.dart';

class CanRequestExtensionUseCase {
  CanRequestExtensionUseCase(this._clock);

  final Clock _clock;

  bool execute(Trip trip) {
    final endsAt = trip.extensionWindowEndsAt;
    if (trip.status != TripStatus.extensionWindow ||
        endsAt == null ||
        trip.extensionUsed) {
      return false;
    }
    final now = _clock.now();
    final canRequest = now.isBefore(endsAt) &&
        trip.extensionStatus == ExtensionRequestStatus.none;
    if (!canRequest) {
      log(
        'Extension request blocked tripId=${trip.id} status=${trip.extensionStatus.name}.',
        name: 'CanRequestExtensionUseCase',
      );
    }
    return canRequest;
  }
}
