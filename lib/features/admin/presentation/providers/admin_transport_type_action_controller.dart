import 'dart:developer' as developer;

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/value_objects/decimal_ratio.dart';
import '../../../../core/domain/value_objects/money.dart';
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
    required String name,
    required String description,
    required String initialBaseFareText,
    required String packagePriceMultiplierText,
  }) async {
    developer.log(
      'Pedido para criar tipo de transporte.',
      name: 'AdminTransportTypeActionController',
    );
    final normalizedName = name.trim();
    final normalizedDescription = description.trim();
    final initialBaseFareMinor = AppValidators.parseMoneyToMinor(
      raw: initialBaseFareText.trim(),
      currency: CurrencyCode.eur,
    );
    final packagePriceMultiplierBasisPoints =
        _parsePackageMultiplierBasisPoints(
          packagePriceMultiplierText,
        );
    if (normalizedName.isEmpty ||
        normalizedName.length < 2 ||
        normalizedName.length > 120 ||
        normalizedDescription.length > 500 ||
        initialBaseFareMinor == null ||
        packagePriceMultiplierBasisPoints == null) {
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
          name: normalizedName,
          description: normalizedDescription,
          initialBaseFare: Money(
            amountMinor: initialBaseFareMinor,
            currency: CurrencyCode.eur,
          ),
          packagePriceMultiplierBasisPoints: packagePriceMultiplierBasisPoints,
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
    required String baseFareText,
    required String packagePriceMultiplierText,
  }) async {
    developer.log(
      'Pedido para atualizar tipo de transporte.',
      name: 'AdminTransportTypeActionController',
    );
    final normalizedId = id.trim();
    final normalizedName = name.trim();
    final normalizedDescription = description.trim();
    final baseFareMinor = AppValidators.parseMoneyToMinor(
      raw: baseFareText.trim(),
      currency: CurrencyCode.eur,
    );
    final packagePriceMultiplierBasisPoints =
        _parsePackageMultiplierBasisPoints(
          packagePriceMultiplierText,
        );
    if (normalizedId.isEmpty ||
        normalizedId.length > 40 ||
        normalizedName.isEmpty ||
        normalizedName.length < 2 ||
        normalizedName.length > 120 ||
        normalizedDescription.length > 500 ||
        baseFareMinor == null ||
        packagePriceMultiplierBasisPoints == null) {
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
      baseFare: Money(
        amountMinor: baseFareMinor,
        currency: CurrencyCode.eur,
      ),
      packagePriceMultiplierBasisPoints: packagePriceMultiplierBasisPoints,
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
      baseFareText: update.baseFare.amount.toStringAsFixed(
        update.baseFare.currency.minorUnitExponent,
      ),
      packagePriceMultiplierText: _formatPackageMultiplier(
        update.packagePriceMultiplierBasisPoints,
      ),
    );
  }

  int? _parsePackageMultiplierBasisPoints(String raw) {
    final parsed = AppValidators.parseDecimal(
      raw.trim(),
      requirePositive: true,
    );
    if (parsed == null) {
      return null;
    }
    final rounded = _roundHalfUp(
      numerator: parsed.numerator * BigInt.from(10000),
      denominator: parsed.denominator,
    );
    final basisPoints = rounded.toInt();
    if (basisPoints < 5000 || basisPoints > 30000) {
      return null;
    }
    return basisPoints;
  }

  String _formatPackageMultiplier(int basisPoints) {
    final ratio = DecimalRatio(
      numerator: BigInt.from(basisPoints),
      denominator: BigInt.from(10000),
    );
    return ratio.toDouble().toStringAsFixed(2);
  }

  BigInt _roundHalfUp({
    required BigInt numerator,
    required BigInt denominator,
  }) {
    final quotient = numerator ~/ denominator;
    final remainder = numerator % denominator;
    if (remainder == BigInt.zero) {
      return quotient;
    }
    return remainder * BigInt.from(2) >= denominator
        ? quotient + BigInt.one
        : quotient;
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
