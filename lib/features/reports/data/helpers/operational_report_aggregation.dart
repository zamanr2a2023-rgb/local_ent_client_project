import '../../domain/entities/operational_report_group_row.dart';
import '../../domain/entities/operational_report_summary.dart';
import '../../domain/entities/panorama_mode.dart';
import '../../domain/entities/trip_explorer_record.dart';
import '../../../trips/domain/entities/trip_state.dart';

OperationalReportSummary buildOperationalReportSummary(
  List<TripExplorerRecord> records,
) {
  var requestedCount = 0;
  var completedCount = 0;
  var cancelledCount = 0;
  var noShowCount = 0;
  var totalDistanceKm = 0.0;
  var totalDuration = Duration.zero;
  var grossTotalMinor = 0;
  var totalDebtMinor = 0;
  var acceptanceDurationTotal = Duration.zero;
  var acceptanceDurationCount = 0;
  var pickupArrivalDurationTotal = Duration.zero;
  var pickupArrivalDurationCount = 0;

  for (final record in records) {
    requestedCount += 1;
    final status = record.operational.status;
    if (status == TripState.completed || status == TripState.chargeApplied) {
      completedCount += 1;
    }
    if (status == TripState.noShow) {
      noShowCount += 1;
      cancelledCount += 1;
    } else if (status == TripState.cancelledByClient ||
        status == TripState.cancelledByDriver) {
      cancelledCount += 1;
    }
    totalDistanceKm += record.operational.distanceKm;
    totalDuration += record.operational.totalDuration;
    grossTotalMinor += record.financial.finalCost?.amountMinor ?? 0;
    totalDebtMinor += record.financial.totalDebt?.amountMinor ?? 0;

    final requestedAt = record.operational.requestedAt;
    final acceptedAt = record.operational.acceptedAt;
    if (requestedAt != null && acceptedAt != null) {
      acceptanceDurationTotal += acceptedAt.difference(requestedAt);
      acceptanceDurationCount += 1;
    }
    final arrivedAt = record.operational.driverArrivedAt;
    if (acceptedAt != null && arrivedAt != null) {
      pickupArrivalDurationTotal += arrivedAt.difference(acceptedAt);
      pickupArrivalDurationCount += 1;
    }
  }

  return OperationalReportSummary(
    requestedCount: requestedCount,
    completedCount: completedCount,
    cancelledCount: cancelledCount,
    noShowCount: noShowCount,
    completionRate: requestedCount == 0 ? 0 : completedCount / requestedCount,
    cancellationRate: requestedCount == 0 ? 0 : cancelledCount / requestedCount,
    totalDistanceKm: totalDistanceKm,
    totalDuration: totalDuration,
    grossTotalMinor: grossTotalMinor,
    totalDebtMinor: totalDebtMinor,
    averageAcceptanceDuration: acceptanceDurationCount == 0
        ? null
        : Duration(
            milliseconds:
                acceptanceDurationTotal.inMilliseconds ~/
                acceptanceDurationCount,
          ),
    averagePickupArrivalDuration: pickupArrivalDurationCount == 0
        ? null
        : Duration(
            milliseconds:
                pickupArrivalDurationTotal.inMilliseconds ~/
                pickupArrivalDurationCount,
          ),
  );
}

List<OperationalReportGroupRow> buildOperationalReportGroupRows({
  required List<TripExplorerRecord> records,
  required PanoramaMode mode,
}) {
  final grouped = <String, List<TripExplorerRecord>>{};
  final labels = <String, String>{};
  final entityIds = <String, String?>{};
  final periodStarts = <String, DateTime?>{};

  for (final record in records) {
    final group = switch (mode) {
      PanoramaMode.client => (
        key: _groupKey(
          record.relational.clientId,
          record.relational.clientName,
        ),
        label: record.relational.clientName,
        entityId: record.relational.clientId,
        periodStart: null,
      ),
      PanoramaMode.driver => (
        key: _groupKey(
          record.relational.driverId,
          record.relational.driverName,
        ),
        label: record.relational.driverName ?? 'Sem motorista',
        entityId: record.relational.driverId,
        periodStart: null,
      ),
      PanoramaMode.vehicle => (
        key: _groupKey(
          record.relational.vehicleId,
          record.relational.vehiclePlate ?? record.relational.vehicleName,
        ),
        label:
            record.relational.vehiclePlate ??
            record.relational.vehicleName ??
            'Sem viatura',
        entityId: record.relational.vehicleId,
        periodStart: null,
      ),
      PanoramaMode.period => (
        key: _periodKey(record.operational.requestedAt),
        label: _periodKey(record.operational.requestedAt),
        entityId: null,
        periodStart: _periodStart(record.operational.requestedAt),
      ),
      PanoramaMode.detail => throw ArgumentError(
        'PanoramaMode.detail não suporta agregação.',
      ),
    };
    grouped.putIfAbsent(group.key, () => <TripExplorerRecord>[]).add(record);
    labels[group.key] = group.label;
    entityIds[group.key] = group.entityId;
    periodStarts[group.key] = group.periodStart;
  }

  final rows =
      grouped.entries
          .map(
            (entry) => OperationalReportGroupRow(
              groupKey: entry.key,
              label: labels[entry.key] ?? entry.key,
              entityId: entityIds[entry.key],
              periodStart: periodStarts[entry.key],
              summary: buildOperationalReportSummary(entry.value),
            ),
          )
          .toList(growable: false)
        ..sort((left, right) {
          final metricCompare = right.summary.grossTotalMinor.compareTo(
            left.summary.grossTotalMinor,
          );
          if (metricCompare != 0) {
            return metricCompare;
          }
          return left.label.compareTo(right.label);
        });
  return rows;
}

String _groupKey(String? entityId, String? label) {
  final normalizedId = (entityId ?? '').trim();
  if (normalizedId.isNotEmpty) {
    return normalizedId;
  }
  final normalizedLabel = (label ?? '').trim();
  return normalizedLabel.isEmpty ? 'desconhecido' : normalizedLabel;
}

String _periodKey(DateTime? requestedAt) {
  final date = _periodStart(requestedAt);
  if (date == null) {
    return 'Sem data';
  }
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

DateTime? _periodStart(DateTime? requestedAt) {
  if (requestedAt == null) {
    return null;
  }
  return DateTime(requestedAt.year, requestedAt.month, requestedAt.day);
}
