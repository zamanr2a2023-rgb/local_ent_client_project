import 'dart:developer' as developer;

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/presentation/validators/app_validators.dart';

import '../../domain/entities/admin_transport_type_draft.dart';
import '../../domain/entities/admin_transport_type_update.dart';
import '../../application/providers/admin_transport_type_domain_providers.dart';
import '../../domain/usecases/create_admin_transport_type.dart';
import '../../domain/usecases/update_admin_transport_type.dart';
import 'admin_transport_type_action_state.dart';

final adminTransportTypeActionControllerProvider =
    StateNotifierProvider<
      AdminTransportTypeActionController,
      AdminTransportTypeActionState
    >(
      (ref) {
        return AdminTransportTypeActionController(
          ref.watch(createAdminTransportTypeProvider),
          ref.watch(updateAdminTransportTypeProvider),
        );
      },
    );

class AdminTransportTypeActionController
    extends StateNotifier<AdminTransportTypeActionState> {
  AdminTransportTypeActionController(
    this._createTransportType,
    this._updateTransportType,
  ) : super(const AdminTransportTypeActionState.idle());

  final CreateAdminTransportType _createTransportType;
  final UpdateAdminTransportType _updateTransportType;
  AdminTransportTypeUpdate? _lastUpdateRequest;

  Future<bool> createType({
    required String id,
    required String name,
    required String description,
    required String multiplierText,
  }) async {
    developer.log(
      'Pedido para criar tipo de transporte.',
      name: 'AdminTransportTypeActionController',
    );
    final normalizedId = id.trim();
    final normalizedName = name.trim();
    final normalizedMultiplier = AppValidators.normalizeDecimalInput(
      multiplierText.trim(),
    );
    final multiplier = normalizedMultiplier == null
        ? null
        : double.tryParse(normalizedMultiplier);
    final normalizedDescription = description.trim();
    if (normalizedId.isEmpty ||
        normalizedId.length > 40 ||
        normalizedName.isEmpty ||
        normalizedName.length < 2 ||
        normalizedName.length > 120 ||
        normalizedDescription.length > 500 ||
        multiplier == null ||
        multiplier < 0.5 ||
        multiplier > 10) {
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.error,
        error: AdminTransportTypeActionError.missingFields,
        action: AdminTransportTypeActionType.create,
        clearResult: true,
      );
      return false;
    }
    state = state.copyWith(
      status: AdminTransportTypeActionStatus.loading,
      error: null,
      action: AdminTransportTypeActionType.create,
      clearResult: true,
    );
    try {
      await _createTransportType(
        AdminTransportTypeDraft(
          id: normalizedId,
          name: normalizedName,
          description: normalizedDescription,
          multiplier: multiplier,
        ),
      );
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.success,
        error: null,
        action: AdminTransportTypeActionType.create,
        clearResult: true,
      );
      _lastUpdateRequest = null;
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao criar tipo de transporte.',
        name: 'AdminTransportTypeActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.error,
        error: AdminTransportTypeActionError.requestFailed,
        action: AdminTransportTypeActionType.create,
        clearResult: true,
      );
      return false;
    }
  }

  Future<bool> updateType({
    required String id,
    required String name,
    required String description,
    required String multiplierText,
  }) async {
    developer.log(
      'Pedido para atualizar tipo de transporte.',
      name: 'AdminTransportTypeActionController',
    );
    final normalizedId = id.trim();
    final normalizedName = name.trim();
    final normalizedMultiplier = AppValidators.normalizeDecimalInput(
      multiplierText.trim(),
    );
    final multiplier = normalizedMultiplier == null
        ? null
        : double.tryParse(normalizedMultiplier);
    final normalizedDescription = description.trim();
    if (normalizedId.isEmpty ||
        normalizedId.length > 40 ||
        normalizedName.isEmpty ||
        normalizedName.length < 2 ||
        normalizedName.length > 120 ||
        normalizedDescription.length > 500 ||
        multiplier == null ||
        multiplier < 0.5 ||
        multiplier > 10) {
      developer.log(
        'Campos obrigatórios em falta ao atualizar tipo de transporte.',
        name: 'AdminTransportTypeActionController',
      );
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.error,
        error: AdminTransportTypeActionError.missingFields,
        action: AdminTransportTypeActionType.update,
        clearResult: true,
      );
      return false;
    }

    final update = AdminTransportTypeUpdate(
      id: normalizedId,
      name: normalizedName,
      description: normalizedDescription,
      multiplier: multiplier,
    );
    _lastUpdateRequest = update;
    state = state.copyWith(
      status: AdminTransportTypeActionStatus.loading,
      error: null,
      action: AdminTransportTypeActionType.update,
      clearResult: true,
    );
    try {
      final result = await _updateTransportType(update);
      developer.log(
        'Tipo de transporte ${update.id} atualizado com '
        'matched=${result.matchedVehicles}, '
        'updated=${result.updatedVehicles}, '
        'failed=${result.failedVehicles}, '
        'backfillCompleted=${result.backfillCompleted}.',
        name: 'AdminTransportTypeActionController',
      );
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.success,
        error: null,
        action: AdminTransportTypeActionType.update,
        result: result,
      );
      if (result.backfillCompleted) {
        _lastUpdateRequest = null;
      }
      return true;
    } on FirebaseFunctionsException catch (error, stackTrace) {
      developer.log(
        'Falha ao atualizar tipo de transporte: ${error.code} ${error.message}.',
        name: 'AdminTransportTypeActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.error,
        error: AdminTransportTypeActionError.requestFailed,
        action: AdminTransportTypeActionType.update,
        clearResult: true,
      );
      return false;
    } catch (error, stackTrace) {
      developer.log(
        'Falha inesperada ao atualizar tipo de transporte.',
        name: 'AdminTransportTypeActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.error,
        error: AdminTransportTypeActionError.requestFailed,
        action: AdminTransportTypeActionType.update,
        clearResult: true,
      );
      return false;
    }
  }

  Future<void> retryLastUpdate() async {
    final update = _lastUpdateRequest;
    if (update == null) {
      developer.log(
        'Retry ignorado: sem update pendente para tipo de transporte.',
        name: 'AdminTransportTypeActionController',
      );
      return;
    }
    developer.log(
      'A repetir atualização pendente do tipo de transporte ${update.id}.',
      name: 'AdminTransportTypeActionController',
    );
    await updateType(
      id: update.id,
      name: update.name,
      description: update.description,
      multiplierText: update.multiplier.toStringAsFixed(2),
    );
  }

  void reset() {
    if (state.status == AdminTransportTypeActionStatus.idle) {
      return;
    }
    developer.log(
      'A limpar estado de ação de tipos de transporte.',
      name: 'AdminTransportTypeActionController',
    );
    state = const AdminTransportTypeActionState.idle();
  }
}
