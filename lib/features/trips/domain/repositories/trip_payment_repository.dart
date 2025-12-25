import '../entities/payment_details.dart';
import '../entities/payment_method.dart';
import '../entities/trip.dart';

abstract class TripPaymentRepository {
  Future<PaymentDetails> fetchPaymentDetails(Trip trip);

  Future<PaymentDetails> selectPaymentMethod({
    required String tripId,
    required PaymentMethod method,
  });
}
