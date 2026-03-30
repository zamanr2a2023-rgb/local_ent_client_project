import '../entities/tariff.dart';

abstract class TariffRepository {
  Future<Tariff?> fetchTariff(String tariffId);
}
