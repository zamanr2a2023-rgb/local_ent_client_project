import '../entities/tariff_config.dart';
import '../entities/tariff_multipliers.dart';

abstract class TariffRepository {
  Future<TariffConfig> fetchTariffConfig();

  Future<TariffMultipliers> fetchTariffMultipliers();

  Stream<TariffConfig> watchTariffConfig();

  Stream<TariffMultipliers> watchTariffMultipliers();
}
