import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/pricing_repository.dart';
import '../usecases/get_pricing_status.dart';

final pricingRepositoryProvider = Provider<PricingRepository>((ref) {
  throw UnimplementedError('PricingRepository deve ser fornecido.');
});

final getPricingStatusProvider = Provider<GetPricingStatus>((ref) {
  return GetPricingStatus(ref.watch(pricingRepositoryProvider));
});
