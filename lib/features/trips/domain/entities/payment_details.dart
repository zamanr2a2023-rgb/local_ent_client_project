import 'payment_method.dart';

class PaymentDetails {
  const PaymentDetails({
    required this.tripId,
    required this.distanceKm,
    required this.durationMinutes,
    required this.totalFare,
    required this.availableMethods,
    required this.selectedMethod,
  });

  final String tripId;
  final double distanceKm;
  final int durationMinutes;
  final double totalFare;
  final List<PaymentMethod> availableMethods;
  final PaymentMethod selectedMethod;
}
