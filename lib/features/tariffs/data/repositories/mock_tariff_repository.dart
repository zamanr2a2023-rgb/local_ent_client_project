import 'dart:developer';

import '../../domain/entities/tariff_config.dart';
import '../../domain/entities/tariff_multipliers.dart';
import '../../domain/repositories/tariff_repository.dart';
import '../../../shared/data/mock_data_store.dart';

class MockTariffRepository implements TariffRepository {
  MockTariffRepository(this._store);

  final MockDataStore _store;

  @override
  Future<TariffConfig> fetchTariffConfig() async {
    log('Fetching tariff config.', name: 'MockTariffRepository');
    return _store.tariffConfig;
  }

  @override
  Future<TariffMultipliers> fetchTariffMultipliers() async {
    log('Fetching tariff multipliers.', name: 'MockTariffRepository');
    return _store.tariffMultipliers;
  }

  @override
  Stream<TariffConfig> watchTariffConfig() {
    log('Tariff config watch started.', name: 'MockTariffRepository');
    return _store.watchTariffConfig();
  }

  @override
  Stream<TariffMultipliers> watchTariffMultipliers() {
    log('Tariff multipliers watch started.', name: 'MockTariffRepository');
    return _store.watchTariffMultipliers();
  }
}
