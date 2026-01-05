import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/use_cases/fetch_fleet_vehicles.dart';

class AdminFleetScreen extends StatelessWidget {
  const AdminFleetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AdminFleetCubit(fetchFleetVehiclesUseCase: serviceLocator<FetchFleetVehiclesUseCase>())
            ..load(),
      child: const _AdminFleetView(),
    );
  }
}

class _AdminFleetView extends StatelessWidget {
  const _AdminFleetView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTabFleet)),
      body: BlocBuilder<AdminFleetCubit, AdminFleetState>(
        builder: (context, state) {
          switch (state.status) {
            case AdminFleetStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingFleetTitle,
                message: l10n.loadingFleetMessage,
              );
            case AdminFleetStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorFleetTitle,
                message: l10n.errorFleetMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: () => context.read<AdminFleetCubit>().load(),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case AdminFleetStatus.empty:
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyFleetTitle,
                message: l10n.emptyFleetMessage,
              );
            case AdminFleetStatus.ready:
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemBuilder: (context, index) =>
                    _VehicleCard(vehicle: state.vehicles[index]),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
                itemCount: state.vehicles.length,
              );
          }
        },
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.fleetVehicleTitle(vehicle.licensePlate),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.fleetVehicleDetails(
                vehicle.make,
                vehicle.model,
                vehicle.color,
                vehicle.capacity.toString(),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

enum AdminFleetStatus { loading, empty, ready, error }

class AdminFleetState {
  const AdminFleetState({
    required this.status,
    this.vehicles = const [],
  });

  final AdminFleetStatus status;
  final List<Vehicle> vehicles;

  AdminFleetState copyWith({
    AdminFleetStatus? status,
    List<Vehicle>? vehicles,
  }) {
    return AdminFleetState(
      status: status ?? this.status,
      vehicles: vehicles ?? this.vehicles,
    );
  }
}

class AdminFleetCubit extends Cubit<AdminFleetState> {
  AdminFleetCubit({required FetchFleetVehiclesUseCase fetchFleetVehiclesUseCase})
      : _fetchFleetVehiclesUseCase = fetchFleetVehiclesUseCase,
        super(const AdminFleetState(status: AdminFleetStatus.loading));

  final FetchFleetVehiclesUseCase _fetchFleetVehiclesUseCase;

  Future<void> load() async {
    log('AdminFleetCubit: loading vehicles.', name: 'AdminFleetCubit');
    emit(const AdminFleetState(status: AdminFleetStatus.loading));
    try {
      final vehicles = await _fetchFleetVehiclesUseCase.execute();
      if (vehicles.isEmpty) {
        emit(const AdminFleetState(status: AdminFleetStatus.empty));
        return;
      }
      emit(AdminFleetState(status: AdminFleetStatus.ready, vehicles: vehicles));
    } catch (error, stackTrace) {
      log(
        'AdminFleetCubit: failed to load vehicles.',
        name: 'AdminFleetCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(const AdminFleetState(status: AdminFleetStatus.error));
    }
  }
}
