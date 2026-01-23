import '../entities/tariff.dart';

abstract class CurrentTariffRepository {
  Future<Tariff> fetchCurrentTariff();
}
