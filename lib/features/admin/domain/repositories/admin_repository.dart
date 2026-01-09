import '../../../tariffs/domain/entities/tariff_config.dart';
import '../../../tariffs/domain/entities/tariff_multipliers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../entities/trips_report_query.dart';

abstract class AdminRepository {
  Future<void> updateClientBalance({
    required String clientId,
    required int deltaCents,
    required String reason,
  });

  Future<void> assignDriverToVehicle({
    required String driverId,
    required String? vehicleId,
  });

  Future<void> updateTariffConfig({
    required TariffConfig tariffConfig,
  });

  Future<void> updateTariffMultipliers({
    required TariffMultipliers multipliers,
  });

  Future<List<Trip>> fetchTripsReport({
    required TripsReportQuery query,
  });
}
