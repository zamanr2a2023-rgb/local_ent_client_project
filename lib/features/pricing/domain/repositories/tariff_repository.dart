import '../entities/tariff.dart';

abstract class TariffRepository {
  Future<Tariff?> fetchTariff(String tariffId);

  Future<void> createTariff(Tariff tariff);

  Future<void> upsertTariff(Tariff tariff);
}
