import '../entities/tariff.dart';
import '../repositories/tariff_repository.dart';

class SaveTariff {
  const SaveTariff(this.repository);

  final TariffRepository repository;

  Future<void> call(Tariff tariff) {
    return repository.upsertTariff(tariff);
  }
}
