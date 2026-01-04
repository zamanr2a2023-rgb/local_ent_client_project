import 'dart:developer';

import '../repositories/pricing_repository.dart';
import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../trips/domain/entities/trip.dart';

class ComputeFareUseCase {
  ComputeFareUseCase(this._repository);

  final PricingRepository _repository;

  Future<int> execute(ComputeFareRequest request) async {
    log(
      'Fare computation started for tripId=${request.trip.id}.',
      name: 'ComputeFareUseCase',
    );
    try {
      final fareCents = await _repository.computeFareCents(
        trip: request.trip,
        tariffConfig: request.tariffConfig,
      );
      log(
        'Fare computation completed for tripId=${request.trip.id}, fareCents=$fareCents.',
        name: 'ComputeFareUseCase',
      );
      return fareCents;
    } catch (error, stackTrace) {
      log(
        'Fare computation failed for tripId=${request.trip.id}.',
        name: 'ComputeFareUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class ComputeFareRequest {
  const ComputeFareRequest({
    required this.trip,
    required this.tariffConfig,
  });

  final Trip trip;
  final TariffConfig tariffConfig;
}
