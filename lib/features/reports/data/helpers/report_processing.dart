import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/domain/value_objects/decimal_ratio.dart';
import '../../../../core/services/currency_conversion_engine.dart';
import '../../domain/entities/report_metrics.dart';
import '../../domain/entities/report_query.dart';
import '../../domain/entities/report_row.dart';
import '../../domain/entities/report_sort.dart';
import '../../domain/entities/report_type.dart';
import '../models/report_trip_record.dart';

const _rowsTypeKey = 'type';
const _rowsStartMsKey = 'startMs';
const _rowsEndMsKey = 'endMs';
const _rowsRecordsKey = 'records';
const _rowsSortByKey = 'sortBy';
const _rowsSortOrderKey = 'sortOrder';

const _recordStartedAtMsKey = 'startedAtMs';
const _recordClientNameKey = 'clientName';
const _recordDriverNameKey = 'driverName';
const _recordVehicleNameKey = 'vehicleName';
const _recordDurationSecondsKey = 'durationSeconds';
const _recordDistanceKmKey = 'distanceKm';
const _recordTotalCostKey = 'totalCostMinor';
const _recordTotalDebtKey = 'totalDebtMinor';

const _rowLabelKey = 'label';
const _rowPeriodStartMsKey = 'periodStartMs';
const _rowTripCountKey = 'tripCount';
const _rowTotalDurationSecondsKey = 'totalDurationSeconds';
const _rowTotalDistanceKmKey = 'totalDistanceKm';
const _rowTotalCostKey = 'totalCostMinor';
const _rowTotalDebtKey = 'totalDebtMinor';

const _csvTypeKey = 'type';
const _csvLocaleKey = 'locale';
const _csvRowsKey = 'rows';
const _csvDisplayCurrencyCodeKey = 'displayCurrencyCode';
const _csvCveToEurKey = 'cveToEur';
const _csvCveToUsdKey = 'cveToUsd';

Map<String, Object?> buildReportRowsInput(
  ReportQuery query,
  List<ReportTripRecord> records,
) {
  return {
    _rowsTypeKey: query.type.name,
    _rowsStartMsKey: query.dateRange.start.millisecondsSinceEpoch,
    _rowsEndMsKey: query.dateRange.end.millisecondsSinceEpoch,
    _rowsRecordsKey: records.map(_serializeRecord).toList(),
    _rowsSortByKey: query.sort.by.name,
    _rowsSortOrderKey: query.sort.order.name,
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
    _recordTotalCostKey: record.totalCostMinor,
    _recordTotalDebtKey: record.totalDebtMinor,
  };
}

List<Map<String, Object?>> buildReportRowsInIsolate(
  Map<String, Object?> input,
) {
  final type = _reportTypeFromName(input[_rowsTypeKey]! as String);
  final startMs = input[_rowsStartMsKey]! as int;
  final endMs = input[_rowsEndMsKey]! as int;
  final records = (input[_rowsRecordsKey]! as List)
      .cast<Map<String, Object?>>();
  final sortBy = _reportSortByFromName(input[_rowsSortByKey]! as String);
  final sortOrder = _sortOrderFromName(input[_rowsSortOrderKey]! as String);
  final start = DateTime.fromMillisecondsSinceEpoch(startMs);
  final end = DateTime.fromMillisecondsSinceEpoch(endMs);
  final Map<String, _SerializableReportAccumulator> groups = {};

  for (final record in records) {
    final startedAt = DateTime.fromMillisecondsSinceEpoch(
      record[_recordStartedAtMsKey]! as int,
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

  rows.sort((a, b) => _compareRows(a, b, type, sortBy, sortOrder));

  return rows;
}

String _groupKeyFromRecord(
  ReportType type,
  Map<String, Object?> record,
  DateTime startedAt,
) {
  switch (type) {
    case ReportType.client:
      return record[_recordClientNameKey]! as String;
    case ReportType.driver:
      return record[_recordDriverNameKey]! as String;
    case ReportType.vehicle:
      return record[_recordVehicleNameKey]! as String;
    case ReportType.period:
      return '${startedAt.year}-${startedAt.month}-${startedAt.day}';
  }
}

List<ReportRow> deserializeReportRows(
  List<Map<String, Object?>> rowsData,
) {
  return rowsData
      .map(
        (row) => ReportRow(
          label: row[_rowLabelKey]! as String,
          periodStart: row[_rowPeriodStartMsKey] == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(
                  row[_rowPeriodStartMsKey]! as int,
                ),
          metrics: ReportMetrics(
            tripCount: row[_rowTripCountKey]! as int,
            totalDuration: Duration(
              seconds: row[_rowTotalDurationSecondsKey]! as int,
            ),
            totalDistanceKm: (row[_rowTotalDistanceKmKey]! as num).toDouble(),
            totalCostMinor: (row[_rowTotalCostKey]! as num).round(),
            totalDebtMinor: (row[_rowTotalDebtKey]! as num).round(),
          ),
        ),
      )
      .toList();
}

Map<String, Object?> buildReportCsvInput({
  required ReportType type,
  required String locale,
  required List<Map<String, Object?>> rowsData,
  required CurrencyCode displayCurrency,
  required String? cveToEur,
  required String? cveToUsd,
}) {
  return {
    _csvTypeKey: type.name,
    _csvLocaleKey: locale,
    _csvRowsKey: rowsData,
    _csvDisplayCurrencyCodeKey: displayCurrency.code,
    _csvCveToEurKey: cveToEur,
    _csvCveToUsdKey: cveToUsd,
  };
}

Future<String> buildReportCsvInIsolate(Map<String, Object?> input) async {
  final type = _reportTypeFromName(input[_csvTypeKey]! as String);
  final locale = input[_csvLocaleKey]! as String;
  final rows = (input[_csvRowsKey]! as List).cast<Map<String, Object?>>();
  final buffer = StringBuffer();
  final displayCurrencyCode =
      (input[_csvDisplayCurrencyCodeKey] as String?) ?? 'CVE';
  final displayCurrency = CurrencyCode.fromCode(displayCurrencyCode);
  final cveToEur = input[_csvCveToEurKey] as String?;
  final cveToUsd = input[_csvCveToUsdKey] as String?;
  final parsedCveToEur = cveToEur == null
      ? null
      : DecimalRatio.parse(cveToEur, requirePositive: true);
  final parsedCveToUsd = cveToUsd == null
      ? null
      : DecimalRatio.parse(cveToUsd, requirePositive: true);
  final rates = parsedCveToEur != null && parsedCveToUsd != null
      ? CurrencyFxRates(cveToEur: parsedCveToEur, cveToUsd: parsedCveToUsd)
      : null;
  const conversionEngine = CurrencyConversionEngine();
  final currencyFormats = <CurrencyCode, NumberFormat>{
    CurrencyCode.eur: NumberFormat.currency(
      locale: locale,
      name: CurrencyCode.eur.code,
      symbol: CurrencyCode.eur.symbol,
      decimalDigits: CurrencyCode.eur.minorUnitExponent,
    ),
    CurrencyCode.cve: NumberFormat.currency(
      locale: locale,
      name: CurrencyCode.cve.code,
      symbol: CurrencyCode.cve.symbol,
      decimalDigits: CurrencyCode.cve.minorUnitExponent,
    ),
    CurrencyCode.usd: NumberFormat.currency(
      locale: locale,
      name: CurrencyCode.usd.code,
      symbol: CurrencyCode.usd.symbol,
      decimalDigits: CurrencyCode.usd.minorUnitExponent,
    ),
  };
  final distanceFormat = NumberFormat('#0.0', locale);
  final intFormat = NumberFormat.decimalPattern(locale);
  DateFormat? dateFormat;
  if (type == ReportType.period) {
    await initializeDateFormatting(locale);
    dateFormat = DateFormat.yMd(locale);
  }

  buffer.writeln(_csvHeader(type));

  for (final row in rows) {
    final label = _rowLabelFromRowData(type, row, dateFormat);
    buffer.writeln(
      [
        label,
        intFormat.format(row[_rowTripCountKey]! as int),
        _formatDuration(
          Duration(
            seconds: row[_rowTotalDurationSecondsKey]! as int,
          ),
        ),
        distanceFormat.format(row[_rowTotalDistanceKmKey]! as num),
        _formatCurrencyFromEurMinor(
          eurMinor: (row[_rowTotalCostKey]! as num).round(),
          displayCurrency: displayCurrency,
          rates: rates,
          conversionEngine: conversionEngine,
          currencyFormats: currencyFormats,
        ),
        _formatCurrencyFromEurMinor(
          eurMinor: (row[_rowTotalDebtKey]! as num).round(),
          displayCurrency: displayCurrency,
          rates: rates,
          conversionEngine: conversionEngine,
          currencyFormats: currencyFormats,
        ),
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
  DateFormat? dateFormat,
) {
  if (type == ReportType.period && row[_rowPeriodStartMsKey] != null) {
    return dateFormat!.format(
      DateTime.fromMillisecondsSinceEpoch(
        row[_rowPeriodStartMsKey]! as int,
      ),
    );
  }
  return row[_rowLabelKey]! as String;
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

ReportSortBy _reportSortByFromName(String name) {
  return ReportSortBy.values.firstWhere((value) => value.name == name);
}

SortOrder _sortOrderFromName(String name) {
  return SortOrder.values.firstWhere((value) => value.name == name);
}

int _compareRows(
  Map<String, Object?> a,
  Map<String, Object?> b,
  ReportType type,
  ReportSortBy sortBy,
  SortOrder order,
) {
  final direction = order == SortOrder.ascending ? 1 : -1;
  int result;
  switch (sortBy) {
    case ReportSortBy.totalCost:
      result = (a[_rowTotalCostKey]! as num).round().compareTo(
        (b[_rowTotalCostKey]! as num).round(),
      );
    case ReportSortBy.tripCount:
      result = (a[_rowTripCountKey]! as int).compareTo(
        b[_rowTripCountKey]! as int,
      );
    case ReportSortBy.totalDuration:
      result = (a[_rowTotalDurationSecondsKey]! as int).compareTo(
        b[_rowTotalDurationSecondsKey]! as int,
      );
    case ReportSortBy.label:
      if (type == ReportType.period) {
        final aDate = (a[_rowPeriodStartMsKey] as int?) ?? 0;
        final bDate = (b[_rowPeriodStartMsKey] as int?) ?? 0;
        result = aDate.compareTo(bDate);
      } else {
        result = (a[_rowLabelKey]! as String).compareTo(
          b[_rowLabelKey]! as String,
        );
      }
  }
  if (result == 0) {
    result = (a[_rowLabelKey]! as String).compareTo(b[_rowLabelKey]! as String);
  }
  return result * direction;
}

String _formatCurrencyFromEurMinor({
  required int eurMinor,
  required CurrencyCode displayCurrency,
  required CurrencyFxRates? rates,
  required CurrencyConversionEngine conversionEngine,
  required Map<CurrencyCode, NumberFormat> currencyFormats,
}) {
  var effectiveCurrency = displayCurrency;
  if ((displayCurrency == CurrencyCode.cve ||
          displayCurrency == CurrencyCode.usd) &&
      rates == null) {
    effectiveCurrency = CurrencyCode.eur;
  }
  var convertedMinor = eurMinor;
  if (effectiveCurrency != CurrencyCode.eur && rates != null) {
    convertedMinor = conversionEngine.convertMinor(
      amountMinor: eurMinor,
      fromCurrency: CurrencyCode.eur,
      toCurrency: effectiveCurrency,
      rates: rates,
    );
  }
  final formatter = currencyFormats[effectiveCurrency]!;
  final major = convertedMinor / effectiveCurrency.minorUnitFactor;
  return formatter.format(major);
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
  int _totalCostMinor = 0;
  int _totalDebtMinor = 0;

  void add(Map<String, Object?> record) {
    _tripCount += 1;
    _totalDurationSeconds += record[_recordDurationSecondsKey]! as int;
    _totalDistanceKm += (record[_recordDistanceKmKey]! as num).toDouble();
    _totalCostMinor += (record[_recordTotalCostKey]! as num).round();
    _totalDebtMinor += (record[_recordTotalDebtKey]! as num).round();
  }

  Map<String, Object?> toRowMap() {
    return {
      _rowLabelKey: label,
      _rowPeriodStartMsKey: periodStartMs,
      _rowTripCountKey: _tripCount,
      _rowTotalDurationSecondsKey: _totalDurationSeconds,
      _rowTotalDistanceKmKey: _totalDistanceKm,
      _rowTotalCostKey: _totalCostMinor,
      _rowTotalDebtKey: _totalDebtMinor,
    };
  }
}
