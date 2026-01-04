import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../trips/domain/entities/trip.dart';

abstract class PricingRepository {
  Future<int> computeFareCents({
    required Trip trip,
    required TariffConfig tariffConfig,
  });
}
