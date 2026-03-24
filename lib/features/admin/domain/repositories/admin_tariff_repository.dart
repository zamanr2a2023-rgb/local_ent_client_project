import '../../../pricing/domain/entities/tariff.dart';

abstract class AdminTariffRepository {
  Future<void> saveTariff({
    required Tariff tariff,
    String? reason,
  });
}
