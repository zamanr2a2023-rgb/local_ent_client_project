import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/admin_driver_vehicle_assignment_domain_providers.dart';
import '../../domain/usecases/assign_vehicle_to_driver.dart';
import 'admin_driver_vehicle_assignment_state.dart';

final adminDriverVehicleAssignmentControllerProvider =
    StateNotifierProvider<
      AdminDriverVehicleAssignmentController,
      AdminDriverVehicleAssignmentState
    >(
      (ref) {
        return AdminDriverVehicleAssignmentController(
          ref.watch(assignVehicleToDriverProvider),
        );
      },
    );

class AdminDriverVehicleAssignmentController
    extends StateNotifier<AdminDriverVehicleAssignmentState> {
  AdminDriverVehicleAssignmentController(this._assignVehicleToDriver)
    : super(const AdminDriverVehicleAssignmentState.idle());

  final AssignVehicleToDriver _assignVehicleToDriver;

  Future<bool> assignVehicleToDriver({
    required String driverId,
    required String vehicleId,
  }) async {
    developer.log(
      'Pedido para atribuir viatura $vehicleId ao motorista $driverId.',
      name: 'AdminDriverVehicleAssignmentController',
    );
    state = state.copyWith(
      status: AdminDriverVehicleAssignmentStatus.loading,
      error: null,
    );
    try {
      await _assignVehicleToDriver(
        driverId: driverId,
        vehicleId: vehicleId,
      );
      developer.log(
        'Atribuição de viatura concluída.',
        name: 'AdminDriverVehicleAssignmentController',
      );
      state = state.copyWith(
        status: AdminDriverVehicleAssignmentStatus.success,
        error: null,
      );
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao atribuir viatura.',
        name: 'AdminDriverVehicleAssignmentController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminDriverVehicleAssignmentStatus.error,
        error: AdminDriverVehicleAssignmentError.requestFailed,
      );
      return false;
    }
  }

  void reset() {
    if (state.status == AdminDriverVehicleAssignmentStatus.idle) {
      return;
    }
    developer.log(
      'A limpar estado de atribuição de viaturas.',
      name: 'AdminDriverVehicleAssignmentController',
    );
    state = const AdminDriverVehicleAssignmentState.idle();
  }
}
