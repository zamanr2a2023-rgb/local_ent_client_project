import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/presentation/validators/app_validators.dart';

import '../../domain/entities/admin_transport_type_draft.dart';
import '../../application/providers/admin_transport_type_domain_providers.dart';
import '../../domain/usecases/create_admin_transport_type.dart';
import 'admin_transport_type_action_state.dart';

final adminTransportTypeActionControllerProvider =
    StateNotifierProvider<
      AdminTransportTypeActionController,
      AdminTransportTypeActionState
    >(
      (ref) {
        return AdminTransportTypeActionController(
          ref.watch(createAdminTransportTypeProvider),
        );
      },
    );

class AdminTransportTypeActionController
    extends StateNotifier<AdminTransportTypeActionState> {
  AdminTransportTypeActionController(this._createTransportType)
    : super(const AdminTransportTypeActionState.idle());

  final CreateAdminTransportType _createTransportType;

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
    if (normalizedId.isEmpty ||
        normalizedName.isEmpty ||
        multiplier == null ||
        multiplier <= 0) {
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.error,
        error: AdminTransportTypeActionError.missingFields,
      );
      return false;
    }
    state = state.copyWith(
      status: AdminTransportTypeActionStatus.loading,
      error: null,
    );
    try {
      await _createTransportType(
        AdminTransportTypeDraft(
          id: normalizedId,
          name: normalizedName,
          description: description.trim(),
          multiplier: multiplier,
        ),
      );
      state = state.copyWith(
        status: AdminTransportTypeActionStatus.success,
        error: null,
      );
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
      );
      return false;
    }
  }

  void reset() {
    if (state.status == AdminTransportTypeActionStatus.idle) {
      return;
    }
    state = const AdminTransportTypeActionState.idle();
  }
}
