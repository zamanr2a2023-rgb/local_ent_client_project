import 'dart:developer';

import '../entities/payment_details.dart';
import '../entities/payment_method.dart';
import '../repositories/trip_payment_repository.dart';

class SelectPaymentMethodUseCase {
  SelectPaymentMethodUseCase(this._repository);

  final TripPaymentRepository _repository;

  Future<PaymentDetails> execute({
    required String tripId,
    required PaymentMethod method,
  }) async {
    log(
      'Selecting payment method=${method.id} for tripId=$tripId.',
      name: 'SelectPaymentMethodUseCase',
    );
    return _repository.selectPaymentMethod(tripId: tripId, method: method);
  }
}
