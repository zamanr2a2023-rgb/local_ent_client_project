import 'dart:developer';

import '../repositories/admin_repository.dart';

class UpdateClientBalanceUseCase {
  UpdateClientBalanceUseCase(this._repository);

  final AdminRepository _repository;

  Future<void> execute(UpdateClientBalanceRequest request) async {
    log(
      'Updating client balance for clientId=${request.clientId}, deltaCents=${request.deltaCents}.',
      name: 'UpdateClientBalanceUseCase',
    );
    try {
      await _repository.updateClientBalance(
        clientId: request.clientId,
        deltaCents: request.deltaCents,
        reason: request.reason,
      );
      log(
        'Client balance updated for clientId=${request.clientId}.',
        name: 'UpdateClientBalanceUseCase',
      );
    } catch (error, stackTrace) {
      log(
        'Client balance update failed for clientId=${request.clientId}.',
        name: 'UpdateClientBalanceUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class UpdateClientBalanceRequest {
  const UpdateClientBalanceRequest({
    required this.clientId,
    required this.deltaCents,
    required this.reason,
  });

  final String clientId;
  final int deltaCents;
  final String reason;
}
