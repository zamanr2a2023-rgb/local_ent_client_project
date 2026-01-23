import '../entities/tariff.dart';
import '../repositories/current_tariff_repository.dart';

class GetCurrentTariff {
  const GetCurrentTariff(this.repository);

  final CurrentTariffRepository repository;

  Future<Tariff> call() {
    return repository.fetchCurrentTariff();
  }
}
