import '../entities/pricing_status.dart';

abstract class PricingRepository {
  Future<PricingStatus> fetchStatus();
}
