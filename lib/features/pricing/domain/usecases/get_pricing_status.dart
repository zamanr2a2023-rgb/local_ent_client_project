import '../entities/pricing_status.dart';
import '../repositories/pricing_repository.dart';

class GetPricingStatus {
  final PricingRepository repository;

  const GetPricingStatus(this.repository);

  Future<PricingStatus> call() {
    return repository.fetchStatus();
  }
}
