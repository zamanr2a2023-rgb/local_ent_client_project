import 'dart:developer' as developer;
import 'dart:isolate';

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
    final stopwatch = Stopwatch()..start();
    final records = await dataSource.fetchTripRecords();
    developer.log(
      'Início do processamento do relatório ${query.type}. Registos: ${records.length}.',
      name: 'ReportsRepositoryImpl',
    );
    final rowsData = await Isolate.run(
      () => _buildReportRowsInIsolate(_buildReportRowsInput(query, records)),
    );
    stopwatch.stop();
    developer.log(
      'Fim do processamento do relatório ${query.type}. Registos: ${records.length}. Linhas: ${rowsData.length}. Duração: ${stopwatch.elapsedMilliseconds}ms.',
      name: 'ReportsRepositoryImpl',
    );
    final rows = _deserializeReportRows(rowsData);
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
    final stopwatch = Stopwatch()..start();
    final records = await dataSource.fetchTripRecords();
    developer.log(
      'Início da exportação do relatório ${query.type} para CSV. Registos: ${records.length}.',
      name: 'ReportsRepositoryImpl',
    );
    final rowsData = await Isolate.run(
      () => _buildReportRowsInIsolate(_buildReportRowsInput(query, records)),
    );
    final csv = await Isolate.run(
      () => _buildReportCsvInIsolate(
        _buildReportCsvInput(
          type: query.type,
          locale: locale,
          rowsData: rowsData,
        ),
      ),
    );
    stopwatch.stop();
    developer.log(
      'Fim da exportação do relatório ${query.type} para CSV. Registos: ${records.length}. Linhas: ${rowsData.length}. Duração: ${stopwatch.elapsedMilliseconds}ms.',
      name: 'ReportsRepositoryImpl',
    );
    return csv;
  }
}

const _rowsTypeKey = 'type';
const _rowsStartMsKey = 'startMs';
const _rowsEndMsKey = 'endMs';
const _rowsRecordsKey = 'records';

const _recordStartedAtMsKey = 'startedAtMs';
const _recordClientNameKey = 'clientName';
const _recordDriverNameKey = 'driverName';
const _recordVehicleNameKey = 'vehicleName';
const _recordDurationSecondsKey = 'durationSeconds';
const _recordDistanceKmKey = 'distanceKm';
const _recordTotalCostKey = 'totalCost';
const _recordTotalDebtKey = 'totalDebt';

const _rowLabelKey = 'label';
const _rowPeriodStartMsKey = 'periodStartMs';
const _rowTripCountKey = 'tripCount';
const _rowTotalDurationSecondsKey = 'totalDurationSeconds';
const _rowTotalDistanceKmKey = 'totalDistanceKm';
const _rowTotalCostKey = 'totalCost';
const _rowTotalDebtKey = 'totalDebt';

const _csvTypeKey = 'type';
const _csvLocaleKey = 'locale';
const _csvRowsKey = 'rows';

Map<String, Object?> _buildReportRowsInput(
  ReportQuery query,
  List<ReportTripRecord> records,
) {
  return {
    _rowsTypeKey: query.type.name,
    _rowsStartMsKey: query.dateRange.start.millisecondsSinceEpoch,
    _rowsEndMsKey: query.dateRange.end.millisecondsSinceEpoch,
    _rowsRecordsKey: records.map(_serializeRecord).toList(),
  };
}

Map<String, Object?> _serializeRecord(ReportTripRecord record) {
  return {
    _recordStartedAtMsKey: record.startedAt.millisecondsSinceEpoch,
    _recordClientNameKey: record.clientName,
    _recordDriverNameKey: record.driverName,
    _recordVehicleNameKey: record.vehicleName,
    _recordDurationSecondsKey: record.duration.inSeconds,
    _recordDistanceKmKey: record.distanceKm,
    _recordTotalCostKey: record.totalCost,
    _recordTotalDebtKey: record.totalDebt,
  };
}

List<Map<String, Object?>> _buildReportRowsInIsolate(
  Map<String, Object?> input,
) {
  final type = _reportTypeFromName(input[_rowsTypeKey] as String);
  final startMs = input[_rowsStartMsKey] as int;
  final endMs = input[_rowsEndMsKey] as int;
  final records = (input[_rowsRecordsKey] as List)
      .cast<Map<String, Object?>>();
  final start = DateTime.fromMillisecondsSinceEpoch(startMs);
  final end = DateTime.fromMillisecondsSinceEpoch(endMs);
  final Map<String, _SerializableReportAccumulator> groups = {};

  for (final record in records) {
    final startedAt = DateTime.fromMillisecondsSinceEpoch(
      record[_recordStartedAtMsKey] as int,
    );
    if (startedAt.isBefore(start) || startedAt.isAfter(end)) {
      continue;
    }
    final key = _groupKeyFromRecord(type, record, startedAt);
    final accumulator = groups.putIfAbsent(
      key,
      () => _SerializableReportAccumulator(
        label: key,
        periodStartMs: type == ReportType.period
            ? DateTime(
                startedAt.year,
                startedAt.month,
                startedAt.day,
              ).millisecondsSinceEpoch
            : null,
      ),
    );
    accumulator.add(record);
  }

  final rows = groups.values
      .map(
        (group) => group.toRowMap(),
      )
      .toList();

  rows.sort((a, b) {
    if (type == ReportType.period) {
      final aDate = (a[_rowPeriodStartMsKey] as int?) ?? 0;
      final bDate = (b[_rowPeriodStartMsKey] as int?) ?? 0;
      return aDate.compareTo(bDate);
    }
    return (a[_rowLabelKey] as String)
        .compareTo(b[_rowLabelKey] as String);
  });

  return rows;
}

String _groupKeyFromRecord(
  ReportType type,
  Map<String, Object?> record,
  DateTime startedAt,
) {
  switch (type) {
    case ReportType.client:
      return record[_recordClientNameKey] as String;
    case ReportType.driver:
      return record[_recordDriverNameKey] as String;
    case ReportType.vehicle:
      return record[_recordVehicleNameKey] as String;
    case ReportType.period:
      return '${startedAt.year}-${startedAt.month}-${startedAt.day}';
  }
}

List<ReportRow> _deserializeReportRows(
  List<Map<String, Object?>> rowsData,
) {
  return rowsData
      .map(
        (row) => ReportRow(
          label: row[_rowLabelKey] as String,
          periodStart: row[_rowPeriodStartMsKey] == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(
                  row[_rowPeriodStartMsKey] as int,
                ),
          metrics: ReportMetrics(
            tripCount: row[_rowTripCountKey] as int,
            totalDuration: Duration(
              seconds: row[_rowTotalDurationSecondsKey] as int,
            ),
            totalDistanceKm: (row[_rowTotalDistanceKmKey] as num).toDouble(),
            totalCost: (row[_rowTotalCostKey] as num).toDouble(),
            totalDebt: (row[_rowTotalDebtKey] as num).toDouble(),
          ),
        ),
      )
      .toList();
}

Map<String, Object?> _buildReportCsvInput({
  required ReportType type,
  required String locale,
  required List<Map<String, Object?>> rowsData,
}) {
  return {
    _csvTypeKey: type.name,
    _csvLocaleKey: locale,
    _csvRowsKey: rowsData,
  };
}

String _buildReportCsvInIsolate(Map<String, Object?> input) {
  final type = _reportTypeFromName(input[_csvTypeKey] as String);
  final locale = input[_csvLocaleKey] as String;
  final rows = (input[_csvRowsKey] as List)
      .cast<Map<String, Object?>>();
  final buffer = StringBuffer();
  final currencyFormat = NumberFormat.simpleCurrency(locale: locale);
  final distanceFormat = NumberFormat('#0.0', locale);
  final intFormat = NumberFormat.decimalPattern(locale);
  final dateFormat = DateFormat.yMd(locale);

  buffer.writeln(_csvHeader(type));

  for (final row in rows) {
    final label = _rowLabelFromRowData(type, row, dateFormat);
    buffer.writeln(
      [
        label,
        intFormat.format(row[_rowTripCountKey] as int),
        _formatDuration(
          Duration(
            seconds: row[_rowTotalDurationSecondsKey] as int,
          ),
        ),
        distanceFormat.format(row[_rowTotalDistanceKmKey] as num),
        currencyFormat.format(row[_rowTotalCostKey] as num),
        currencyFormat.format(row[_rowTotalDebtKey] as num),
      ].map(_escapeCsvValue).join(';'),
    );
  }

  return buffer.toString();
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

String _rowLabelFromRowData(
  ReportType type,
  Map<String, Object?> row,
  DateFormat dateFormat,
) {
  if (type == ReportType.period && row[_rowPeriodStartMsKey] != null) {
    return dateFormat.format(
      DateTime.fromMillisecondsSinceEpoch(
        row[_rowPeriodStartMsKey] as int,
      ),
    );
  }
  return row[_rowLabelKey] as String;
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

ReportType _reportTypeFromName(String name) {
  return ReportType.values.firstWhere((type) => type.name == name);
}

class _SerializableReportAccumulator {
  _SerializableReportAccumulator({
    required this.label,
    required this.periodStartMs,
  });

  final String label;
  final int? periodStartMs;
  int _tripCount = 0;
  int _totalDurationSeconds = 0;
  double _totalDistanceKm = 0;
  double _totalCost = 0;
  double _totalDebt = 0;

  void add(Map<String, Object?> record) {
    _tripCount += 1;
    _totalDurationSeconds += record[_recordDurationSecondsKey] as int;
    _totalDistanceKm += (record[_recordDistanceKmKey] as num).toDouble();
    _totalCost += (record[_recordTotalCostKey] as num).toDouble();
    _totalDebt += (record[_recordTotalDebtKey] as num).toDouble();
  }

  Map<String, Object?> toRowMap() {
    return {
      _rowLabelKey: label,
      _rowPeriodStartMsKey: periodStartMs,
      _rowTripCountKey: _tripCount,
      _rowTotalDurationSecondsKey: _totalDurationSeconds,
      _rowTotalDistanceKmKey: _totalDistanceKm,
      _rowTotalCostKey: _totalCost,
      _rowTotalDebtKey: _totalDebt,
    };
  }
}
