import 'dart:developer' as developer;

import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/tariff.dart';
import '../../domain/entities/tariff_distance_tier.dart';
import '../../domain/entities/tariff_penalty_fees.dart';
import '../../domain/repositories/current_tariff_repository.dart';
import '../../domain/repositories/tariff_repository.dart';

class CurrentTariffRepositoryImpl implements CurrentTariffRepository {
  CurrentTariffRepositoryImpl(this._tariffRepository);

  final TariffRepository _tariffRepository;

  static const String _defaultTariffId = 'public_default';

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
      base: Money(amountMinor: 250, currency: CurrencyCode.eur),
      perKm: Money(amountMinor: 120, currency: CurrencyCode.eur),
      perMinute: Money(amountMinor: 30, currency: CurrencyCode.eur),
      perWaitMinute: Money(amountMinor: 10, currency: CurrencyCode.eur),
      extensionPerMinute: Money(amountMinor: 30, currency: CurrencyCode.eur),
      distanceTiers: [
        TariffDistanceTier(
          startMetersInclusive: 0,
          endMetersExclusive: null,
          perKm: Money(amountMinor: 120, currency: CurrencyCode.eur),
        ),
      ],
      penaltyFees: TariffPenaltyFees.empty(),
      multiplierRules: [],
    );
  }
}
