import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/responsive/app_breakpoints.dart';
import '../../../../app/theme/semantic/app_density_semantics.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../../../../app/widgets/app_bottom_sheet.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_select_field.dart';
import '../../../../app/widgets/app_snackbar.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../admin/domain/use_cases/assign_driver_to_vehicle.dart';
import '../../../auth/domain/entities/user_account.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/use_cases/fetch_fleet_vehicles.dart';
import '../../../profiles/domain/entities/driver_profile.dart';
import '../../../profiles/domain/use_cases/fetch_driver_profile.dart';
import '../../../profiles/domain/use_cases/fetch_user_profiles.dart';

class AdminFleetScreen extends StatelessWidget {
  const AdminFleetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminFleetCubit(
        fetchFleetVehiclesUseCase: serviceLocator<FetchFleetVehiclesUseCase>(),
        fetchUserProfilesUseCase: serviceLocator<FetchUserProfilesUseCase>(),
        fetchDriverProfileUseCase: serviceLocator<FetchDriverProfileUseCase>(),
        assignDriverToVehicleUseCase:
            serviceLocator<AssignDriverToVehicleUseCase>(),
      )..load(),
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
              final density = context.recommendedDensity;
              return ListView.separated(
                padding: AppDensitySemantics.contentPadding(density),
                itemBuilder: (context, index) =>
                    _VehicleCard(vehicle: state.vehicles[index]),
                separatorBuilder: (context, index) =>
                    AppDensitySemantics.listSeparator(density),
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
    final cubit = context.read<AdminFleetCubit>();
    final state = context.watch<AdminFleetCubit>().state;
    final assignedDriver = state.assignedDriverByVehicle[vehicle.id];
    final availabilityLabel = assignedDriver == null
        ? l10n.adminFleetDriverUnassignedLabel
        : _availabilityLabel(l10n, assignedDriver.availability);
    final driverName =
        assignedDriver?.displayName ?? l10n.adminFleetAssignDriverUnassigned;

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.fleetVehicleTitle(vehicle.licensePlate),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(
              l10n.fleetVehicleDetails(
                vehicle.make,
                vehicle.model,
                vehicle.color,
                vehicle.capacity.toString(),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              l10n.adminFleetAssignedDriverLabel(driverName),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(
              l10n.adminFleetAvailabilityLabel(availabilityLabel),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.adminFleetAssignDriverCta,
              onPressed: () => _showAssignDriverSheet(
                context,
                cubit,
                vehicle,
                state.drivers,
                assignedDriver?.id,
              ),
              variant: AppButtonVariant.secondary,
            ),
          ],
        ),
      ),
    );
  }

  String _availabilityLabel(
    AppLocalizations l10n,
    DriverAvailability availability,
  ) {
    switch (availability) {
      case DriverAvailability.online:
        return l10n.adminUserAvailabilityOnline;
      case DriverAvailability.offline:
        return l10n.adminUserAvailabilityOffline;
      case DriverAvailability.busy:
        return l10n.adminUserAvailabilityBusy;
    }
  }

  Future<void> _showAssignDriverSheet(
    BuildContext context,
    AdminFleetCubit cubit,
    Vehicle vehicle,
    List<AdminFleetDriver> drivers,
    String? selectedDriverId,
  ) async {
    final l10n = context.l10n;
    final result = await AppBottomSheet.show<String?>(
      context: context,
      title: l10n.adminFleetAssignDriverTitle,
      subtitle: l10n.adminFleetAssignDriverSubtitle,
      child: _FleetAssignmentSheet(
        drivers: drivers,
        initialDriverId: selectedDriverId,
      ),
    );
    if (result == null && selectedDriverId == null) {
      return;
    }
    if (result == selectedDriverId) {
      return;
    }
    if (result == null && selectedDriverId != null) {
      await cubit.assignDriverToVehicle(
        driverId: selectedDriverId,
        vehicleId: null,
      );
    } else if (result != null) {
      await cubit.assignDriverToVehicle(
        driverId: result,
        vehicleId: vehicle.id,
      );
    }
    if (!context.mounted) {
      return;
    }
    final isFailure =
        cubit.state.assignmentStatus == AdminFleetAssignmentStatus.failure;
    final isBlocked =
        cubit.state.assignmentFailureReason ==
        AdminFleetAssignmentFailureReason.driverBusy;
    final message = isFailure
        ? isBlocked
              ? l10n.adminFleetAssignDriverBlockedMessage
              : l10n.adminFleetAssignDriverFailedMessage
        : l10n.adminFleetAssignDriverSuccessMessage;
    final tone = isFailure
        ? isBlocked
              ? Tone.warning
              : Tone.error
        : Tone.success;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(AppSnackBar(context: context, message: message, tone: tone));
    cubit.clearAssignmentStatus();
  }
}

enum AdminFleetStatus { loading, empty, ready, error }

enum AdminFleetAssignmentStatus { idle, saving, success, failure }

enum AdminFleetAssignmentFailureReason { none, driverBusy }

class AdminFleetState {
  const AdminFleetState({
    required this.status,
    this.vehicles = const [],
    this.drivers = const [],
    this.assignedDriverByVehicle = const {},
    this.assignmentStatus = AdminFleetAssignmentStatus.idle,
    this.assignmentFailureReason = AdminFleetAssignmentFailureReason.none,
  });

  final AdminFleetStatus status;
  final List<Vehicle> vehicles;
  final List<AdminFleetDriver> drivers;
  final Map<String, AdminFleetDriver> assignedDriverByVehicle;
  final AdminFleetAssignmentStatus assignmentStatus;
  final AdminFleetAssignmentFailureReason assignmentFailureReason;

  AdminFleetState copyWith({
    AdminFleetStatus? status,
    List<Vehicle>? vehicles,
    List<AdminFleetDriver>? drivers,
    Map<String, AdminFleetDriver>? assignedDriverByVehicle,
    AdminFleetAssignmentStatus? assignmentStatus,
    AdminFleetAssignmentFailureReason? assignmentFailureReason,
  }) {
    return AdminFleetState(
      status: status ?? this.status,
      vehicles: vehicles ?? this.vehicles,
      drivers: drivers ?? this.drivers,
      assignedDriverByVehicle:
          assignedDriverByVehicle ?? this.assignedDriverByVehicle,
      assignmentStatus: assignmentStatus ?? this.assignmentStatus,
      assignmentFailureReason:
          assignmentFailureReason ?? this.assignmentFailureReason,
    );
  }
}

class AdminFleetCubit extends Cubit<AdminFleetState> {
  AdminFleetCubit({
    required FetchFleetVehiclesUseCase fetchFleetVehiclesUseCase,
    required FetchUserProfilesUseCase fetchUserProfilesUseCase,
    required FetchDriverProfileUseCase fetchDriverProfileUseCase,
    required AssignDriverToVehicleUseCase assignDriverToVehicleUseCase,
  }) : _fetchFleetVehiclesUseCase = fetchFleetVehiclesUseCase,
       _fetchUserProfilesUseCase = fetchUserProfilesUseCase,
       _fetchDriverProfileUseCase = fetchDriverProfileUseCase,
       _assignDriverToVehicleUseCase = assignDriverToVehicleUseCase,
       super(const AdminFleetState(status: AdminFleetStatus.loading));

  final FetchFleetVehiclesUseCase _fetchFleetVehiclesUseCase;
  final FetchUserProfilesUseCase _fetchUserProfilesUseCase;
  final FetchDriverProfileUseCase _fetchDriverProfileUseCase;
  final AssignDriverToVehicleUseCase _assignDriverToVehicleUseCase;

  Future<void> load() async {
    log('AdminFleetCubit: loading vehicles.', name: 'AdminFleetCubit');
    emit(const AdminFleetState(status: AdminFleetStatus.loading));
    try {
      final vehicles = await _fetchFleetVehiclesUseCase.execute();
      if (vehicles.isEmpty) {
        emit(const AdminFleetState(status: AdminFleetStatus.empty));
        return;
      }
      final drivers = await _loadDrivers();
      emit(
        AdminFleetState(
          status: AdminFleetStatus.ready,
          vehicles: vehicles,
          drivers: drivers,
          assignedDriverByVehicle: _mapAssignments(drivers),
        ),
      );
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

  Future<void> assignDriverToVehicle({
    required String driverId,
    required String? vehicleId,
  }) async {
    emit(
      state.copyWith(
        assignmentStatus: AdminFleetAssignmentStatus.saving,
        assignmentFailureReason: AdminFleetAssignmentFailureReason.none,
      ),
    );
    try {
      await _assignDriverToVehicleUseCase.execute(
        AssignDriverToVehicleRequest(driverId: driverId, vehicleId: vehicleId),
      );
      await _refreshAssignments();
      emit(
        state.copyWith(
          assignmentStatus: AdminFleetAssignmentStatus.success,
          assignmentFailureReason: AdminFleetAssignmentFailureReason.none,
        ),
      );
    } on DriverAssignmentNotAllowedException {
      emit(
        state.copyWith(
          assignmentStatus: AdminFleetAssignmentStatus.failure,
          assignmentFailureReason: AdminFleetAssignmentFailureReason.driverBusy,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'AdminFleetCubit: assignment failed.',
        name: 'AdminFleetCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          assignmentStatus: AdminFleetAssignmentStatus.failure,
          assignmentFailureReason: AdminFleetAssignmentFailureReason.none,
        ),
      );
    }
  }

  void clearAssignmentStatus() {
    emit(
      state.copyWith(
        assignmentStatus: AdminFleetAssignmentStatus.idle,
        assignmentFailureReason: AdminFleetAssignmentFailureReason.none,
      ),
    );
  }

  Future<void> _refreshAssignments() async {
    final drivers = await _loadDrivers();
    emit(
      state.copyWith(
        drivers: drivers,
        assignedDriverByVehicle: _mapAssignments(drivers),
      ),
    );
  }

  Future<List<AdminFleetDriver>> _loadDrivers() async {
    final users = await _fetchUserProfilesUseCase.execute();
    final driverUsers = users
        .where((user) => user.role == UserRole.driver)
        .toList();
    if (driverUsers.isEmpty) {
      return [];
    }
    final entries = await Future.wait(
      driverUsers.map((user) async {
        try {
          final profile = await _fetchDriverProfileUseCase.execute(user.id);
          return AdminFleetDriver(
            id: user.id,
            displayName: user.displayName,
            availability: profile.availability,
            currentVehicleId: profile.currentVehicleId,
            activeTripId: profile.activeTripId,
          );
        } catch (error, stackTrace) {
          log(
            'AdminFleetCubit: driver load failed.',
            name: 'AdminFleetCubit',
            error: error,
            stackTrace: stackTrace,
          );
          return null;
        }
      }),
    );
    return entries.whereType<AdminFleetDriver>().toList(growable: false);
  }

  Map<String, AdminFleetDriver> _mapAssignments(
    List<AdminFleetDriver> drivers,
  ) {
    final Map<String, AdminFleetDriver> assignments = {};
    for (final driver in drivers) {
      final vehicleId = driver.currentVehicleId;
      if (vehicleId != null) {
        assignments[vehicleId] = driver;
      }
    }
    return assignments;
  }
}

class AdminFleetDriver {
  const AdminFleetDriver({
    required this.id,
    required this.displayName,
    required this.availability,
    required this.currentVehicleId,
    required this.activeTripId,
  });

  final String id;
  final String displayName;
  final DriverAvailability availability;
  final String? currentVehicleId;
  final String? activeTripId;
}

class _FleetAssignmentSheet extends StatefulWidget {
  const _FleetAssignmentSheet({
    required this.drivers,
    required this.initialDriverId,
  });

  final List<AdminFleetDriver> drivers;
  final String? initialDriverId;

  @override
  State<_FleetAssignmentSheet> createState() => _FleetAssignmentSheetState();
}

class _FleetAssignmentSheetState extends State<_FleetAssignmentSheet> {
  String? _selectedDriverId;

  @override
  void initState() {
    super.initState();
    _selectedDriverId = widget.initialDriverId;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sortedDrivers = List<AdminFleetDriver>.from(widget.drivers)
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return Padding(
      padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSelectField<String?>(
            value: _selectedDriverId,
            labelText: l10n.adminFleetAssignDriverLabel,
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(l10n.adminFleetAssignDriverUnassigned),
              ),
              ...sortedDrivers.map(
                (driver) => DropdownMenuItem<String?>(
                  value: driver.id,
                  child: Text(
                    l10n.adminFleetAssignDriverOption(
                      driver.displayName,
                      _availabilityLabel(l10n, driver.availability),
                    ),
                  ),
                ),
              ),
            ],
            onChanged: (value) => setState(() {
              _selectedDriverId = value;
            }),
            debugLabel: 'adminFleetAssignDriver',
          ),
          SizedBox(height: AppSpacingSemantics.gapStack),
          AppButton(
            label: l10n.adminFleetAssignDriverConfirmCta,
            onPressed:
                _selectedDriverId == null && widget.initialDriverId == null
                ? null
                : () => Navigator.of(context).pop(_selectedDriverId),
            isFullWidth: true,
          ),
        ],
      ),
    );
  }

  String _availabilityLabel(
    AppLocalizations l10n,
    DriverAvailability availability,
  ) {
    switch (availability) {
      case DriverAvailability.online:
        return l10n.adminUserAvailabilityOnline;
      case DriverAvailability.offline:
        return l10n.adminUserAvailabilityOffline;
      case DriverAvailability.busy:
        return l10n.adminUserAvailabilityBusy;
    }
  }
}
