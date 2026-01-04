import 'dart:developer';

import '../repositories/balance_repository.dart';

class ApplyChargeUseCase {
  ApplyChargeUseCase(this._repository);

  final BalanceRepository _repository;

  Future<void> execute(ApplyChargeRequest request) async {
    log(
      'Apply charge started for tripId=${request.tripId}, amountCents=${request.amountCents}.',
      name: 'ApplyChargeUseCase',
    );
    try {
      await _repository.applyCharge(
        tripId: request.tripId,
        amountCents: request.amountCents,
      );
      log(
        'Apply charge completed for tripId=${request.tripId}.',
        name: 'ApplyChargeUseCase',
      );
    } catch (error, stackTrace) {
      log(
        'Apply charge failed for tripId=${request.tripId}.',
        name: 'ApplyChargeUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class ApplyChargeRequest {
  const ApplyChargeRequest({
    required this.tripId,
    required this.amountCents,
  });

  final String tripId;
  final int amountCents;
}
