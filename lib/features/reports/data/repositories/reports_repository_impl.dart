import 'dart:developer' as developer;

import 'package:intl/intl.dart';

import '../../domain/entities/report_metrics.dart';
import '../../domain/entities/report_query.dart';
import '../../domain/entities/report_result.dart';
import '../../domain/entities/report_row.dart';
import '../../domain/entities/report_type.dart';
import '../../domain/entities/reports_status.dart';
import '../../domain/repositories/reports_repository.dart';
import '../models/report_trip_record.dart';
import '../sources/reports_data_source.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this.dataSource);

  final ReportsDataSource dataSource;

  @override
  Future<ReportsStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de relatórios.',
      name: 'ReportsRepositoryImpl',
    );
    return const ReportsStatus(isAvailable: true);
  }

  @override
  Future<ReportResult> fetchReport(ReportQuery query) async {
    developer.log(
      'A obter relatório ${query.type} entre ${query.dateRange.start} e ${query.dateRange.end}.',
      name: 'ReportsRepositoryImpl',
    );
    final records = await dataSource.fetchTripRecords();
    final filtered = _filterRecords(records, query);
    final rows = _buildRows(filtered, query.type);
    return ReportResult(
      query: query,
      rows: rows,
      generatedAt: DateTime.now(),
    );
  }

  @override
  Future<String> exportReportCsv(
    ReportQuery query, {
    required String locale,
  }) async {
    developer.log(
      'A exportar relatório ${query.type} para CSV.',
      name: 'ReportsRepositoryImpl',
    );
    final report = await fetchReport(query);
    final buffer = StringBuffer();
    final currencyFormat = NumberFormat.simpleCurrency(locale: locale);
    final distanceFormat = NumberFormat('#0.0', locale);
    final intFormat = NumberFormat.decimalPattern(locale);
    final dateFormat = DateFormat.yMd(locale);

    buffer.writeln(_csvHeader(query.type));

    for (final row in report.rows) {
      final label = _rowLabel(query.type, row, dateFormat);
      buffer.writeln(
        [
          label,
          intFormat.format(row.metrics.tripCount),
          _formatDuration(row.metrics.totalDuration),
          distanceFormat.format(row.metrics.totalDistanceKm),
          currencyFormat.format(row.metrics.totalCost),
          currencyFormat.format(row.metrics.totalDebt),
        ].map(_escapeCsvValue).join(';'),
      );
    }

    return buffer.toString();
  }

  List<ReportTripRecord> _filterRecords(
    List<ReportTripRecord> records,
    ReportQuery query,
  ) {
    return records
        .where(
          (record) =>
              !record.startedAt.isBefore(query.dateRange.start) &&
              !record.startedAt.isAfter(query.dateRange.end),
        )
        .toList();
  }

  List<ReportRow> _buildRows(
    List<ReportTripRecord> records,
    ReportType type,
  ) {
    final Map<String, _ReportAccumulator> groups = {};

    for (final record in records) {
      final key = _groupKey(type, record);
      final accumulator = groups.putIfAbsent(
        key,
        () => _ReportAccumulator(
          label: key,
          periodStart: type == ReportType.period
              ? DateTime(
                  record.startedAt.year,
                  record.startedAt.month,
                  record.startedAt.day,
                )
              : null,
        ),
      );
      accumulator.add(record);
    }

    final rows = groups.values
        .map(
          (group) => ReportRow(
            label: group.label,
            metrics: group.metrics,
            periodStart: group.periodStart,
          ),
        )
        .toList();

    rows.sort((a, b) {
      if (type == ReportType.period) {
        final aDate = a.periodStart ?? DateTime(1970);
        final bDate = b.periodStart ?? DateTime(1970);
        return aDate.compareTo(bDate);
      }
      return a.label.compareTo(b.label);
    });

    return rows;
  }

  String _groupKey(ReportType type, ReportTripRecord record) {
    switch (type) {
      case ReportType.client:
        return record.clientName;
      case ReportType.driver:
        return record.driverName;
      case ReportType.vehicle:
        return record.vehicleName;
      case ReportType.period:
        return '${record.startedAt.year}-${record.startedAt.month}-${record.startedAt.day}';
    }
  }

  String _csvHeader(ReportType type) {
    final label = switch (type) {
      ReportType.client => 'Cliente',
      ReportType.driver => 'Motorista',
      ReportType.vehicle => 'Veículo',
      ReportType.period => 'Período',
    };
    return [
      label,
      'Viagens',
      'Tempo total',
      'Km',
      'Custos',
      'Dívida',
    ].join(';');
  }

  String _rowLabel(
    ReportType type,
    ReportRow row,
    DateFormat dateFormat,
  ) {
    if (type == ReportType.period && row.periodStart != null) {
      return dateFormat.format(row.periodStart!);
    }
    return row.label;
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
    }
    return '${minutes}m';
  }

  String _escapeCsvValue(String value) {
    final needsQuotes = value.contains(';') || value.contains('\n');
    if (needsQuotes) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}

class _ReportAccumulator {
  _ReportAccumulator({required this.label, required this.periodStart});

  final String label;
  final DateTime? periodStart;
  int _tripCount = 0;
  Duration _totalDuration = Duration.zero;
  double _totalDistanceKm = 0;
  double _totalCost = 0;
  double _totalDebt = 0;

  void add(ReportTripRecord record) {
    _tripCount += 1;
    _totalDuration += record.duration;
    _totalDistanceKm += record.distanceKm;
    _totalCost += record.totalCost;
    _totalDebt += record.totalDebt;
  }

  ReportMetrics get metrics => ReportMetrics(
        tripCount: _tripCount,
        totalDuration: _totalDuration,
        totalDistanceKm: _totalDistanceKm,
        totalCost: _totalCost,
        totalDebt: _totalDebt,
      );
}
