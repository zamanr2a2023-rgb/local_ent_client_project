import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/pricing_repository.dart';
import '../repositories/pricing_repository_impl.dart';

final pricingRepositoryImplementationProvider = Provider<PricingRepository>((
  ref,
) {
  return PricingRepositoryImpl();
});
