import 'dart:developer';

import '../../../trips/domain/entities/trip.dart';
import '../entities/trips_report_query.dart';
import '../repositories/admin_repository.dart';

class QueryTripsReportUseCase {
  QueryTripsReportUseCase(this._repository);

  final AdminRepository _repository;

  Future<List<Trip>> execute(TripsReportQuery query) async {
    log(
      'Trips report query started.',
      name: 'QueryTripsReportUseCase',
    );
    try {
      final trips = await _repository.fetchTripsReport(query: query);
      log(
        'Trips report query completed with ${trips.length} trips.',
        name: 'QueryTripsReportUseCase',
      );
      return trips;
    } catch (error, stackTrace) {
      log(
        'Trips report query failed.',
        name: 'QueryTripsReportUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
