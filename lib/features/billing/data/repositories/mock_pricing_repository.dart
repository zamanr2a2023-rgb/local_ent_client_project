import 'dart:developer';

import '../../domain/repositories/pricing_repository.dart';
import '../../domain/rules/fare_engine.dart';
import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../trips/domain/entities/trip.dart';

class MockPricingRepository implements PricingRepository {
  MockPricingRepository() : _fareEngine = const FareEngine();

  final FareEngine _fareEngine;

  @override
  Future<int> computeFareCents({
    required Trip trip,
    required TariffConfig tariffConfig,
  }) async {
    log(
      'Computing mock fare for tripId=${trip.id}.',
      name: 'MockPricingRepository',
    );
    return _fareEngine.computeFareCents(
      trip: trip,
      tariffConfig: tariffConfig,
    );
  }
}
