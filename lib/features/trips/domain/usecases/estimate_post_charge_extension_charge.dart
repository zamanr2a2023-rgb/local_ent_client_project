import '../../../../core/domain/value_objects/money.dart';
import '../entities/trip_pricing_snapshot.dart';

class EstimatePostChargeExtensionCharge {
  const EstimatePostChargeExtensionCharge();

  Money call({
    required TripPricingSnapshot pricingSnapshot,
    required int requestedMinutes,
  }) {
    return Money(
      amountMinor: pricingSnapshot.perWaitMinute.amountMinor * requestedMinutes,
      currency: pricingSnapshot.perWaitMinute.currency,
    );
  }
}
