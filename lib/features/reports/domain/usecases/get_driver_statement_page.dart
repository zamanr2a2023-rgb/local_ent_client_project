import '../../../trips/domain/entities/trip_state.dart';
import '../entities/driver_statement_entry.dart';
import '../entities/driver_statement_page.dart';
import '../entities/driver_statement_query.dart';
import '../entities/driver_statement_summary.dart';
import '../entities/trip_explorer_record.dart';
import '../entities/trip_explorer_query.dart';
import '../repositories/trip_explorer_repository.dart';

class GetDriverStatementPage {
  const GetDriverStatementPage(this._repository);

  final TripExplorerRepository _repository;

  Future<DriverStatementPage> call(
    DriverStatementQuery query, {
    required int maxRecords,
  }) async {
    final dataset = await _repository.fetchDataset(
      TripExplorerQuery(
        dateRange: query.dateRange,
        exactDriverId: query.driverId,
        pageSize: TripExplorerQuery.maxPageSize,
      ),
      maxRecords: maxRecords,
    );
    final entries = dataset.records
        .map(
          (record) => DriverStatementEntry(
            tripId: record.operational.tripId,
            requestedAt: record.operational.requestedAt,
            acceptedAt: record.operational.acceptedAt,
            arrivedAt: record.operational.driverArrivedAt,
            completedAt: record.operational.completedAt,
            driverName:
                record.relational.driverName ??
                record.relational.driverId ??
                '—',
            clientName: record.relational.clientName,
            vehicleName: record.relational.vehicleName,
            vehiclePlate: record.relational.vehiclePlate,
            status: record.operational.status,
            pickupAddress: record.operational.pickupAddress,
            destinationAddress: record.operational.destinationAddress,
            distanceKm: record.operational.distanceKm,
            duration: record.operational.totalDuration,
            finalCost: record.financial.finalCost,
            totalDebt: record.financial.totalDebt,
            paymentStatus: record.financial.paymentStatus,
          ),
        )
        .toList(growable: false);
    return DriverStatementPage(
      query: query,
      entries: entries,
      summary: _buildSummary(dataset.records),
      isComplete: dataset.isComplete,
      generatedAt: DateTime.now(),
    );
  }

  DriverStatementSummary _buildSummary(List<TripExplorerRecord> records) {
    var assignedCount = 0;
    var acceptedCount = 0;
    var completedCount = 0;
    var cancelledAfterAcceptanceCount = 0;
    var totalDistanceKm = 0.0;
    var grossTotalMinor = 0;
    var totalDebtMinor = 0;
    var totalDuration = Duration.zero;
    var acceptDurationSum = Duration.zero;
    var acceptDurationCount = 0;
    var arrivalDurationSum = Duration.zero;
    var arrivalDurationCount = 0;

    for (final record in records) {
      assignedCount += 1;
      final status = record.operational.status;
      if (record.operational.requestedAt != null &&
          record.operational.acceptedAt != null) {
        acceptDurationSum += record.operational.acceptedAt!.difference(
          record.operational.requestedAt!,
        );
        acceptDurationCount += 1;
      }
      if (record.operational.driverArrivedAt != null &&
          record.operational.acceptedAt != null) {
        arrivalDurationSum += record.operational.driverArrivedAt!.difference(
          record.operational.acceptedAt!,
        );
        arrivalDurationCount += 1;
      }
      if (record.operational.acceptedAt != null) {
        acceptedCount += 1;
      }
      if (status == TripState.completed || status == TripState.chargeApplied) {
        completedCount += 1;
      }
      final wasCancelledAfterAcceptance =
          status == TripState.cancelledByDriver ||
          status == TripState.cancelledByClient ||
          status == TripState.noShow;
      if (wasCancelledAfterAcceptance && record.relational.driverId != null) {
        cancelledAfterAcceptanceCount += 1;
      }
      totalDistanceKm += record.operational.distanceKm;
      totalDuration += record.operational.totalDuration;
      grossTotalMinor += record.financial.finalCost?.amountMinor ?? 0;
      totalDebtMinor += record.financial.totalDebt?.amountMinor ?? 0;
    }

    return DriverStatementSummary(
      assignedCount: assignedCount,
      acceptedCount: acceptedCount,
      completedCount: completedCount,
      cancelledAfterAcceptanceCount: cancelledAfterAcceptanceCount,
      acceptanceRate: assignedCount == 0 ? 0 : acceptedCount / assignedCount,
      totalDistanceKm: totalDistanceKm,
      totalDuration: totalDuration,
      grossTotalMinor: grossTotalMinor,
      totalDebtMinor: totalDebtMinor,
      averageAcceptDuration: acceptDurationCount == 0
          ? null
          : Duration(
              milliseconds:
                  acceptDurationSum.inMilliseconds ~/ acceptDurationCount,
            ),
      averageArrivalDuration: arrivalDurationCount == 0
          ? null
          : Duration(
              milliseconds:
                  arrivalDurationSum.inMilliseconds ~/ arrivalDurationCount,
            ),
    );
  }
}
