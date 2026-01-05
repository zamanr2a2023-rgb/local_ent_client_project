import 'dart:developer';

import '../entities/tariff_multipliers.dart';
import '../repositories/tariff_repository.dart';

class FetchTariffMultipliersUseCase {
  FetchTariffMultipliersUseCase(this._repository);

  final TariffRepository _repository;

  Future<TariffMultipliers> execute() async {
    log('Fetching tariff multipliers.', name: 'FetchTariffMultipliersUseCase');
    return _repository.fetchTariffMultipliers();
  }
}
