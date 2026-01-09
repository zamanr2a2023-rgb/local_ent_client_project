import 'dart:developer';

import '../../../auth/domain/entities/user_account.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/repositories/fleet_repository.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../profiles/domain/repositories/user_repository.dart';
import '../../../trips/domain/entities/trip.dart';
import '../entities/trips_report_grouping.dart';
import '../entities/trips_report_metrics.dart';
import '../entities/trips_report_query.dart';
import '../entities/trips_report_request.dart';
import '../entities/trips_report_result.dart';
import '../entities/trips_report_row.dart';
import '../repositories/admin_repository.dart';

class BuildTripsReportUseCase {
  BuildTripsReportUseCase({
    required AdminRepository adminRepository,
    required UserRepository userRepository,
    required FleetRepository fleetRepository,
  })  : _adminRepository = adminRepository,
        _userRepository = userRepository,
        _fleetRepository = fleetRepository;

  final AdminRepository _adminRepository;
  final UserRepository _userRepository;
  final FleetRepository _fleetRepository;

  Future<TripsReportResult> execute(TripsReportRequest request) async {
    log('Building trips report.', name: 'BuildTripsReportUseCase');
    final trips = await _adminRepository.fetchTripsReport(
      query: TripsReportQuery(period: request.period),
    );
    if (trips.isEmpty) {
      return TripsReportResult.empty(
        period: request.period,
        grouping: request.grouping,
      );
    }

    final profiles = await _userRepository.fetchUserProfiles();
    final vehicles = await _fleetRepository.fetchVehicles();
    final profileById = {
      for (final profile in profiles) profile.id: profile,
    };
    final vehicleById = {for (final vehicle in vehicles) vehicle.id: vehicle};
    final debtByClient = _buildDebtByClient(profileById.values);

    final summary = _buildMetrics(
      trips,
      debtByClient: debtByClient,
      debtClientIds: trips.map((trip) => trip.riderId).toSet(),
    );

    final rows = _buildRows(
      trips,
      request.grouping,
      profileById,
      vehicleById,
      debtByClient,
    );

    return TripsReportResult(
      period: request.period,
      grouping: request.grouping,
      summary: summary,
      rows: rows,
    );
  }

  Map<String, int> _buildDebtByClient(Iterable<UserProfile> profiles) {
    return {
      for (final profile in profiles)
        if (profile.role == UserRole.client)
          profile.id: profile.balanceCents < 0 ? -profile.balanceCents : 0,
    };
  }

  TripsReportMetrics _buildMetrics(
    List<Trip> trips, {
    required Map<String, int> debtByClient,
    required Set<String> debtClientIds,
  }) {
    var totalDurationSeconds = 0;
    var totalDistanceMeters = 0;
    var totalCostCents = 0;
    for (final trip in trips) {
      totalDurationSeconds += trip.tripDurationSeconds;
      totalDistanceMeters += trip.tripDistanceMeters;
      totalCostCents += trip.actualFareCents ?? trip.estimatedFareCents ?? 0;
    }
    final totalDebtCents = debtClientIds.fold<int>(
      0,
      (total, clientId) => total + (debtByClient[clientId] ?? 0),
    );
    return TripsReportMetrics(
      tripsCount: trips.length,
      totalDurationSeconds: totalDurationSeconds,
      totalDistanceMeters: totalDistanceMeters,
      totalCostCents: totalCostCents,
      totalDebtCents: totalDebtCents,
    );
  }

  List<TripsReportRow> _buildRows(
    List<Trip> trips,
    TripsReportGrouping grouping,
    Map<String, UserProfile> profileById,
    Map<String, Vehicle> vehicleById,
    Map<String, int> debtByClient,
  ) {
    final groups = <String, _GroupAccumulator>{};
    for (final trip in trips) {
      final groupId = _groupIdForTrip(trip, grouping);
      final accumulator = groups.putIfAbsent(
        groupId,
        () => _GroupAccumulator(id: groupId),
      );
      accumulator.trips.add(trip);
      accumulator.riderIds.add(trip.riderId);
    }

    final rows = groups.values.map((group) {
      final metrics = _buildMetrics(
        group.trips,
        debtByClient: debtByClient,
        debtClientIds: group.riderIds,
      );
      return _buildRow(
        grouping: grouping,
        metrics: metrics,
        profileById: profileById,
        vehicleById: vehicleById,
        groupId: group.id,
      );
    }).toList(growable: false);

    final sortedRows = List<TripsReportRow>.from(rows)
      ..sort((a, b) {
        if (a.isUnassigned != b.isUnassigned) {
          return a.isUnassigned ? 1 : -1;
        }
        final labelA = a.label ?? '';
        final labelB = b.label ?? '';
        return labelA.compareTo(labelB);
      });

    return sortedRows;
  }

  TripsReportRow _buildRow({
    required TripsReportGrouping grouping,
    required TripsReportMetrics metrics,
    required Map<String, UserProfile> profileById,
    required Map<String, Vehicle> vehicleById,
    required String groupId,
  }) {
    switch (grouping) {
      case TripsReportGrouping.client:
        final profile = profileById[groupId];
        return TripsReportRow(
          id: groupId,
          grouping: grouping,
          metrics: metrics,
          isUnassigned: false,
          label: profile?.displayName,
        );
      case TripsReportGrouping.driver:
        final isUnassigned = groupId == _unassignedDriverId;
        final profile = profileById[groupId];
        return TripsReportRow(
          id: groupId,
          grouping: grouping,
          metrics: metrics,
          isUnassigned: isUnassigned,
          label: profile?.displayName,
        );
      case TripsReportGrouping.vehicle:
        final isUnassigned = groupId == _unassignedVehicleId;
        final vehicle = vehicleById[groupId];
        return TripsReportRow(
          id: groupId,
          grouping: grouping,
          metrics: metrics,
          isUnassigned: isUnassigned,
          label: vehicle?.licensePlate,
          secondaryLabel: vehicle == null
              ? null
              : '${vehicle.make} ${vehicle.model}',
        );
    }
  }

  String _groupIdForTrip(Trip trip, TripsReportGrouping grouping) {
    switch (grouping) {
      case TripsReportGrouping.client:
        return trip.riderId;
      case TripsReportGrouping.driver:
        return trip.driverId ?? _unassignedDriverId;
      case TripsReportGrouping.vehicle:
        return trip.vehicleId ?? _unassignedVehicleId;
    }
  }
}

class _GroupAccumulator {
  _GroupAccumulator({required this.id});

  final String id;
  final List<Trip> trips = [];
  final Set<String> riderIds = {};
}

const String _unassignedDriverId = 'unassigned-driver';
const String _unassignedVehicleId = 'unassigned-vehicle';
