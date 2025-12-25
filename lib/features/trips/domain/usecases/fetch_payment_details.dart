import 'dart:developer';

import '../entities/payment_details.dart';
import '../entities/trip.dart';
import '../repositories/trip_payment_repository.dart';

class FetchPaymentDetailsUseCase {
  FetchPaymentDetailsUseCase(this._repository);

  final TripPaymentRepository _repository;

  Future<PaymentDetails> execute(Trip trip) async {
    log(
      'Fetching payment details for tripId=${trip.id}.',
      name: 'FetchPaymentDetailsUseCase',
    );
    return _repository.fetchPaymentDetails(trip);
  }
}
