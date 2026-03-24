import 'dart:developer' as developer;

import '../../../../core/data/firebase/functions_service.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/data/mappers/tariff_firestore_mapper.dart';
import '../../domain/repositories/admin_tariff_repository.dart';

class AdminTariffRepositoryImpl implements AdminTariffRepository {
  AdminTariffRepositoryImpl(
    this._functionsService,
    this._tariffMapper,
  );

  final FunctionsService _functionsService;
  final TariffFirestoreMapper _tariffMapper;

  @override
  Future<void> saveTariff({
    required Tariff tariff,
    String? reason,
  }) async {
    developer.log(
      'A guardar tarifário ${tariff.id} via callable.',
      name: 'AdminTariffRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'saveAdminTariff',
      parameters: <String, dynamic>{
        'tariff': _tariffMapper.toCallableJson(tariff),
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
  }
}
