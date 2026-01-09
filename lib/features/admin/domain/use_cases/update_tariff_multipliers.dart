import 'dart:developer';

import '../../../tariffs/domain/entities/tariff_multipliers.dart';
import '../repositories/admin_repository.dart';

class UpdateTariffMultipliersUseCase {
  UpdateTariffMultipliersUseCase(this._repository);

  final AdminRepository _repository;

  Future<void> execute(TariffMultipliers multipliers) async {
    log(
      'Updating tariff multipliers.',
      name: 'UpdateTariffMultipliersUseCase',
    );
    try {
      await _repository.updateTariffMultipliers(multipliers: multipliers);
      log(
        'Tariff multipliers updated.',
        name: 'UpdateTariffMultipliersUseCase',
      );
    } catch (error, stackTrace) {
      log(
        'Tariff multipliers update failed.',
        name: 'UpdateTariffMultipliersUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
