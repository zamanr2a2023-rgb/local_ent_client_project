import 'dart:developer';

import '../../../../core/time/clock.dart';
import '../../../tariffs/domain/repositories/tariff_repository.dart';
import '../entities/trip.dart';
import '../entities/trip_status.dart';

class CanMarkNoShowUseCase {
  CanMarkNoShowUseCase(this._tariffRepository, this._clock);

  final TariffRepository _tariffRepository;
  final Clock _clock;

  Future<bool> execute(Trip trip) async {
    if (trip.status != TripStatus.arrived) {
      return false;
    }
    final config = await _tariffRepository.fetchTariffConfig();
    final threshold = Duration(minutes: config.noShowWaitingThresholdMinutes);
    final elapsed = _clock.now().difference(trip.updatedAt);
    final canMark = !elapsed.isNegative && elapsed >= threshold;
    if (!canMark) {
      log(
        'No-show blocked tripId=${trip.id} elapsed=${elapsed.inSeconds}s.',
        name: 'CanMarkNoShowUseCase',
      );
    }
    return canMark;
  }
}
