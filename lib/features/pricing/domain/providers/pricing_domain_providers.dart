import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/current_tariff_repository.dart';
import '../repositories/pricing_repository.dart';
import '../repositories/pricing_schedule_repository.dart';
import '../repositories/special_day_repository.dart';
import '../repositories/tariff_repository.dart';
import '../usecases/estimate_trip_price.dart';
import '../usecases/get_current_tariff.dart';
import '../usecases/get_pricing_status.dart';
import '../usecases/resolve_pricing_multiplier.dart';
import '../usecases/resolve_tariff_multiplier.dart';
import '../usecases/save_tariff.dart';

final pricingRepositoryProvider = Provider<PricingRepository>((ref) {
  throw UnimplementedError('PricingRepository deve ser fornecido.');
});

final currentTariffRepositoryProvider = Provider<CurrentTariffRepository>((ref) {
  throw UnimplementedError('CurrentTariffRepository deve ser fornecido.');
});

final tariffRepositoryProvider = Provider<TariffRepository>((ref) {
  throw UnimplementedError('TariffRepository deve ser fornecido.');
});

final pricingScheduleRepositoryProvider =
    Provider<PricingScheduleRepository>((ref) {
  throw UnimplementedError('PricingScheduleRepository deve ser fornecido.');
});

final specialDayRepositoryProvider = Provider<SpecialDayRepository>((ref) {
  throw UnimplementedError('SpecialDayRepository deve ser fornecido.');
});

final getPricingStatusProvider = Provider<GetPricingStatus>((ref) {
  return GetPricingStatus(ref.watch(pricingRepositoryProvider));
});

final getCurrentTariffProvider = Provider<GetCurrentTariff>((ref) {
  return GetCurrentTariff(ref.watch(currentTariffRepositoryProvider));
});

final estimateTripPriceProvider = Provider<EstimateTripPrice>((ref) {
  return const EstimateTripPrice();
});

final resolveTariffMultiplierProvider = Provider<ResolveTariffMultiplier>((ref) {
  return const ResolveTariffMultiplier();
});

final resolvePricingMultiplierProvider =
    Provider<ResolvePricingMultiplier>((ref) {
  return ResolvePricingMultiplier(
    ref.watch(pricingScheduleRepositoryProvider),
    ref.watch(specialDayRepositoryProvider),
  );
});

final saveTariffProvider = Provider<SaveTariff>((ref) {
  return SaveTariff(ref.watch(tariffRepositoryProvider));
});
