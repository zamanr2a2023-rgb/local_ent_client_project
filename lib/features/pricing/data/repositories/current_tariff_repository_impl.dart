import 'dart:developer' as developer;

import '../../domain/entities/tariff.dart';
import '../../domain/repositories/current_tariff_repository.dart';
import '../../domain/repositories/tariff_repository.dart';

class CurrentTariffRepositoryImpl implements CurrentTariffRepository {
  CurrentTariffRepositoryImpl(this._tariffRepository);

  final TariffRepository _tariffRepository;

  static const String _defaultTariffId = 'default';

  @override
  Future<Tariff> fetchCurrentTariff() async {
    developer.log(
      'A obter tarifa atual com id $_defaultTariffId.',
      name: 'CurrentTariffRepositoryImpl',
    );
    final tariff = await _tariffRepository.fetchTariff(_defaultTariffId);
    if (tariff != null) {
      return tariff;
    }
    developer.log(
      'Tarifa não encontrada, a usar valores de fallback.',
      name: 'CurrentTariffRepositoryImpl',
    );
    return const Tariff(
      id: _defaultTariffId,
      baseCents: 250,
      perKmCents: 120,
      perMinCents: 30,
      perWaitMinCents: 10,
      multipliers: {
        'economy': 1,
        'comfort': 1.2,
        'premium': 1.5,
      },
    );
  }
}
