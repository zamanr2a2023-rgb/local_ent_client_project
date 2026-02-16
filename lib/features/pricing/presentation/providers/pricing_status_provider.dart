import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/pricing_status.dart';
import '../../application/providers/pricing_domain_providers.dart';

final pricingStatusProvider = FutureProvider<PricingStatus>((ref) {
  developer.log(
    'A obter estado de preços.',
    name: 'PricingStatusProvider',
  );
  return ref.watch(getPricingStatusProvider)();
});
