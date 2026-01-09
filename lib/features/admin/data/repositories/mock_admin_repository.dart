import 'dart:developer';

import '../../domain/entities/trips_report_query.dart';
import '../../domain/repositories/admin_repository.dart';
import '../../../audit/domain/entities/audit_log_entry.dart';
import '../../../shared/data/mock_data_store.dart';
import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../trips/domain/entities/trip.dart';

class MockAdminRepository implements AdminRepository {
  MockAdminRepository(this._store);

  final MockDataStore _store;

  @override
  Future<void> updateClientBalance({
    required String clientId,
    required int deltaCents,
    required String reason,
  }) async {
    log(
      'Admin updating balance for clientId=$clientId, deltaCents=$deltaCents.',
      name: 'MockAdminRepository',
    );
    final profile = _store.fetchUserProfile(clientId);
    final updatedProfile = profile.copyWith(
      balanceCents: profile.balanceCents + deltaCents,
    );
    _store.updateUserProfile(updatedProfile);
    _appendAudit(
      action: 'balance_adjustment',
      actorId: 'admin',
      targetId: clientId,
      metadata: {
        'deltaCents': deltaCents.toString(),
        'reason': reason,
      },
    );
  }

  @override
  Future<void> assignDriverToVehicle({
    required String driverId,
    required String? vehicleId,
  }) async {
    log(
      'Admin assigning driverId=$driverId to vehicleId=$vehicleId.',
      name: 'MockAdminRepository',
    );
    _store.assignDriverToVehicle(
      driverId: driverId,
      vehicleId: vehicleId,
    );
    _appendAudit(
      action: 'vehicle_assignment',
      actorId: 'admin',
      targetId: vehicleId ?? 'unassigned',
      metadata: {
        'driverId': driverId,
        if (vehicleId != null) 'vehicleId': vehicleId,
      },
    );
  }

  @override
  Future<void> updateTariffConfig({
    required TariffConfig tariffConfig,
  }) async {
    log(
      'Admin updating tariff config id=${tariffConfig.id}.',
      name: 'MockAdminRepository',
    );
    _store.updateTariffConfig(tariffConfig);
    _appendAudit(
      action: 'tariff_update',
      actorId: 'admin',
      targetId: tariffConfig.id,
      metadata: {
        'baseFareCents': tariffConfig.baseFareCents.toString(),
        'perKilometerCents': tariffConfig.perKilometerCents.toString(),
        'perMinuteCents': tariffConfig.perMinuteCents.toString(),
      },
    );
  }

  @override
  Future<List<Trip>> fetchTripsReport({
    required TripsReportQuery query,
  }) async {
    log('Admin fetching trips report.', name: 'MockAdminRepository');
    final trips = _store.fetchTrips();
    return trips.where((trip) {
      if (query.clientId != null && trip.riderId != query.clientId) {
        return false;
      }
      if (query.driverId != null && trip.driverId != query.driverId) {
        return false;
      }
      if (query.vehicleId != null && trip.vehicleId != query.vehicleId) {
        return false;
      }
      final period = query.period;
      if (period != null) {
        if (trip.requestedAt.isBefore(period.start)) {
          return false;
        }
        if (trip.requestedAt.isAfter(period.end)) {
          return false;
        }
      }
      return true;
    }).toList(growable: false);
  }

  void _appendAudit({
    required String action,
    required String actorId,
    String? targetId,
    Map<String, String>? metadata,
  }) {
    final entry = AuditLogEntry(
      id: 'audit-${DateTime.now().microsecondsSinceEpoch}',
      actorId: actorId,
      action: action,
      targetId: targetId,
      timestamp: DateTime.now(),
      metadata: metadata,
    );
    _store.appendAuditLog(entry);
  }
}
