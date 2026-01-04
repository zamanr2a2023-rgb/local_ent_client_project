import 'dart:developer';

import '../../../tariffs/domain/entities/tariff_config.dart';
import '../repositories/admin_repository.dart';

class UpdateTariffConfigUseCase {
  UpdateTariffConfigUseCase(this._repository);

  final AdminRepository _repository;

  Future<void> execute(TariffConfig tariffConfig) async {
    log(
      'Updating tariff config id=${tariffConfig.id}.',
      name: 'UpdateTariffConfigUseCase',
    );
    try {
      await _repository.updateTariffConfig(tariffConfig: tariffConfig);
      log(
        'Tariff config updated id=${tariffConfig.id}.',
        name: 'UpdateTariffConfigUseCase',
      );
    } catch (error, stackTrace) {
      log(
        'Tariff config update failed id=${tariffConfig.id}.',
        name: 'UpdateTariffConfigUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
