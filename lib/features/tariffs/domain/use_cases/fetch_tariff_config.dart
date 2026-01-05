import 'dart:developer';

import '../entities/tariff_config.dart';
import '../repositories/tariff_repository.dart';

class FetchTariffConfigUseCase {
  FetchTariffConfigUseCase(this._repository);

  final TariffRepository _repository;

  Future<TariffConfig> execute() async {
    log('Fetching tariff config.', name: 'FetchTariffConfigUseCase');
    return _repository.fetchTariffConfig();
  }
}
