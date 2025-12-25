import 'dart:developer';

import '../../../../core/error/failure.dart';
import '../../domain/entities/payment_details.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trip_payment_repository.dart';

class TripPaymentRepositoryFakeImpl implements TripPaymentRepository {
  final Map<String, PaymentDetails> _paymentDetails = {};

  @override
  Future<PaymentDetails> fetchPaymentDetails(Trip trip) async {
    final existing = _paymentDetails[trip.id];
    if (existing != null) {
      log(
        'Payment details cache hit for tripId=${trip.id}.',
        name: 'TripPaymentRepository',
      );
      return existing;
    }

    log(
      'Building payment details for tripId=${trip.id}.',
      name: 'TripPaymentRepository',
    );
    final methods = _defaultMethods();
    final details = PaymentDetails(
      tripId: trip.id,
      distanceKm: trip.distanceKm,
      durationMinutes: trip.durationMinutes,
      totalFare: trip.estimatedPrice,
      availableMethods: methods,
      selectedMethod: methods.first,
    );
    _paymentDetails[trip.id] = details;
    return details;
  }

  @override
  Future<PaymentDetails> selectPaymentMethod({
    required String tripId,
    required PaymentMethod method,
  }) async {
    final existing = _paymentDetails[tripId];
    if (existing == null) {
      throw Failure('Payment details not found.', code: tripId);
    }
    final selected = existing.availableMethods.firstWhere(
      (candidate) => candidate.id == method.id,
      orElse: () => method,
    );
    final updated = PaymentDetails(
      tripId: existing.tripId,
      distanceKm: existing.distanceKm,
      durationMinutes: existing.durationMinutes,
      totalFare: existing.totalFare,
      availableMethods: existing.availableMethods,
      selectedMethod: selected,
    );
    _paymentDetails[tripId] = updated;
    log(
      'Payment method updated for tripId=$tripId to ${selected.id}.',
      name: 'TripPaymentRepository',
    );
    return updated;
  }

  List<PaymentMethod> _defaultMethods() {
    return const [
      PaymentMethod(
        id: 'card-primary',
        type: PaymentMethodType.card,
        lastFour: '4321',
      ),
      PaymentMethod(id: 'cash', type: PaymentMethodType.cash),
      PaymentMethod(id: 'wallet', type: PaymentMethodType.wallet),
    ];
  }
}
