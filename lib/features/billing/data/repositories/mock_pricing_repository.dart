import 'dart:developer';

import '../../domain/repositories/pricing_repository.dart';
import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../trips/domain/entities/trip.dart';

class MockPricingRepository implements PricingRepository {
  @override
  Future<int> computeFareCents({
    required Trip trip,
    required TariffConfig tariffConfig,
  }) async {
    log(
      'Computing mock fare for tripId=${trip.id}.',
      name: 'MockPricingRepository',
    );
    final baseFare = tariffConfig.baseFareCents;
    return baseFare < tariffConfig.minimumFareCents
        ? tariffConfig.minimumFareCents
        : baseFare;
  }
}
