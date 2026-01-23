import 'dart:developer' as developer;

import '../../domain/entities/pricing_status.dart';
import '../../domain/repositories/pricing_repository.dart';

class PricingRepositoryImpl implements PricingRepository {
  @override
  Future<PricingStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de preços.',
      name: 'PricingRepositoryImpl',
    );
    return const PricingStatus(isAvailable: true);
  }
}
