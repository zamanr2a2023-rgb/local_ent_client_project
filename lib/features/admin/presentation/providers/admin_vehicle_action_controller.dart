import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../fleet/domain/entities/vehicle_draft.dart';
import '../../../fleet/domain/entities/vehicle_transport_type.dart';
import '../../../fleet/domain/entities/vehicle_update.dart';
import '../../../fleet/application/providers/vehicle_domain_providers.dart';
import '../../../fleet/domain/usecases/create_vehicle.dart';
import '../../../fleet/domain/usecases/delete_vehicle.dart';
import '../../../fleet/domain/usecases/update_vehicle.dart';
import '../../../fleet/domain/usecases/upload_vehicle_photo.dart';
import 'admin_vehicle_action_state.dart';

final adminVehicleActionControllerProvider =
    StateNotifierProvider<
      AdminVehicleActionController,
      AdminVehicleActionState
    >(
      (ref) {
        return AdminVehicleActionController(
          ref.watch(createVehicleProvider),
          ref.watch(updateVehicleProvider),
          ref.watch(deleteVehicleProvider),
          ref.watch(uploadVehiclePhotoProvider),
        );
      },
    );

class AdminVehicleActionController
    extends StateNotifier<AdminVehicleActionState> {
  AdminVehicleActionController(
    this._createVehicle,
    this._updateVehicle,
    this._deleteVehicle,
    this._uploadVehiclePhoto,
  ) : super(const AdminVehicleActionState.idle());

  final CreateVehicle _createVehicle;
  final UpdateVehicle _updateVehicle;
  final DeleteVehicle _deleteVehicle;
  final UploadVehiclePhoto _uploadVehiclePhoto;

  Future<bool> createVehicle({
    required String plate,
    required String model,
    required String capacityText,
    required bool isActive,
    required String notes,
    required VehicleTransportType? defaultTransportType,
    required Uint8List? photoBytes,
    required String? photoContentType,
  }) async {
    developer.log(
      'Pedido para criar viatura.',
      name: 'AdminVehicleActionController',
    );
    final capacity = int.tryParse(capacityText.trim()) ?? 0;
    if (plate.trim().isEmpty || model.trim().isEmpty || capacity <= 0) {
      developer.log(
        'Campos obrigatórios em falta ao criar viatura.',
        name: 'AdminVehicleActionController',
      );
      state = state.copyWith(
        status: AdminVehicleActionStatus.error,
        error: AdminVehicleActionError.missingFields,
        action: AdminVehicleActionType.create,
      );
      return false;
    }

    state = state.copyWith(
      status: AdminVehicleActionStatus.loading,
      error: null,
      action: AdminVehicleActionType.create,
    );

    try {
      final vehicleId = await _createVehicle(
        VehicleDraft(
          plate: plate.trim(),
          model: model.trim(),
          capacity: capacity,
          isActive: isActive,
          notes: notes.trim(),
          defaultTransportType: defaultTransportType,
        ),
      );
      final photoUrl = await _uploadPhotoIfNeeded(
        vehicleId: vehicleId,
        photoBytes: photoBytes,
        photoContentType: photoContentType,
      );
      if (photoUrl != null) {
        await _updateVehicle(
          VehicleUpdate(
            id: vehicleId,
            plate: plate.trim(),
            model: model.trim(),
            capacity: capacity,
            isActive: isActive,
            notes: notes.trim(),
            defaultTransportType: defaultTransportType,
            photoUrl: photoUrl,
          ),
        );
      }
      developer.log(
        'Viatura criada com sucesso.',
        name: 'AdminVehicleActionController',
      );
      state = state.copyWith(
        status: AdminVehicleActionStatus.success,
        error: null,
        action: AdminVehicleActionType.create,
      );
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao criar viatura.',
        name: 'AdminVehicleActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminVehicleActionStatus.error,
        error: AdminVehicleActionError.requestFailed,
        action: AdminVehicleActionType.create,
      );
      return false;
    }
  }

  Future<bool> updateVehicle({
    required String id,
    required String plate,
    required String model,
    required String capacityText,
    required bool isActive,
    required String notes,
    required VehicleTransportType? defaultTransportType,
    required Uint8List? photoBytes,
    required String? photoContentType,
  }) async {
    developer.log(
      'Pedido para atualizar viatura.',
      name: 'AdminVehicleActionController',
    );
    final capacity = int.tryParse(capacityText.trim()) ?? 0;
    if (plate.trim().isEmpty || model.trim().isEmpty || capacity <= 0) {
      developer.log(
        'Campos obrigatórios em falta ao atualizar viatura.',
        name: 'AdminVehicleActionController',
      );
      state = state.copyWith(
        status: AdminVehicleActionStatus.error,
        error: AdminVehicleActionError.missingFields,
        action: AdminVehicleActionType.update,
      );
      return false;
    }

    state = state.copyWith(
      status: AdminVehicleActionStatus.loading,
      error: null,
      action: AdminVehicleActionType.update,
    );

    try {
      final photoUrl = await _uploadPhotoIfNeeded(
        vehicleId: id,
        photoBytes: photoBytes,
        photoContentType: photoContentType,
      );
      await _updateVehicle(
        VehicleUpdate(
          id: id,
          plate: plate.trim(),
          model: model.trim(),
          capacity: capacity,
          isActive: isActive,
          notes: notes.trim(),
          defaultTransportType: defaultTransportType,
          photoUrl: photoUrl,
        ),
      );
      developer.log(
        'Viatura atualizada com sucesso.',
        name: 'AdminVehicleActionController',
      );
      state = state.copyWith(
        status: AdminVehicleActionStatus.success,
        error: null,
        action: AdminVehicleActionType.update,
      );
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao atualizar viatura.',
        name: 'AdminVehicleActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminVehicleActionStatus.error,
        error: AdminVehicleActionError.requestFailed,
        action: AdminVehicleActionType.update,
      );
      return false;
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    developer.log(
      'Pedido para apagar viatura.',
      name: 'AdminVehicleActionController',
    );
    state = state.copyWith(
      status: AdminVehicleActionStatus.loading,
      error: null,
      action: AdminVehicleActionType.delete,
    );
    try {
      await _deleteVehicle(vehicleId);
      developer.log(
        'Viatura apagada com sucesso.',
        name: 'AdminVehicleActionController',
      );
      state = state.copyWith(
        status: AdminVehicleActionStatus.success,
        error: null,
        action: AdminVehicleActionType.delete,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao apagar viatura.',
        name: 'AdminVehicleActionController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminVehicleActionStatus.error,
        error: AdminVehicleActionError.requestFailed,
        action: AdminVehicleActionType.delete,
      );
    }
  }

  void reset() {
    if (state.status == AdminVehicleActionStatus.idle) {
      return;
    }
    developer.log(
      'A limpar estado de ação de viaturas.',
      name: 'AdminVehicleActionController',
    );
    state = const AdminVehicleActionState.idle();
  }

  Future<String?> _uploadPhotoIfNeeded({
    required String vehicleId,
    required Uint8List? photoBytes,
    required String? photoContentType,
  }) async {
    if (photoBytes == null || photoContentType == null) {
      return null;
    }
    developer.log(
      'A carregar foto da viatura $vehicleId.',
      name: 'AdminVehicleActionController',
    );
    return _uploadVehiclePhoto(
      vehicleId: vehicleId,
      bytes: photoBytes,
      contentType: photoContentType,
    );
  }
}
