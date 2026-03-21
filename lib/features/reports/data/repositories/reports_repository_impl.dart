import 'dart:developer' as developer;
import 'dart:isolate';

import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/report_debt_filter.dart';
import '../../domain/entities/report_query.dart';
import '../../domain/entities/report_result.dart';
import '../../domain/entities/report_trip_query.dart';
import '../../domain/entities/reports_status.dart';
import '../../domain/repositories/reports_repository.dart';
import '../helpers/report_processing.dart';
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
    final records = await _fetchRecords(query);
    developer.log(
      'Início do processamento do relatório ${query.type}. Registos: ${records.length}.',
      name: 'ReportsRepositoryImpl',
    );
    final rowsData = await Isolate.run(
      () => buildReportRowsInIsolate(buildReportRowsInput(query, records)),
    );
    stopwatch.stop();
    developer.log(
      'Fim do processamento do relatório ${query.type}. Registos: ${records.length}. Linhas: ${rowsData.length}. Duração: ${stopwatch.elapsedMilliseconds}ms.',
      name: 'ReportsRepositoryImpl',
    );
    final rows = deserializeReportRows(rowsData);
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
    required CurrencyCode displayCurrency,
    required String? cveToEur,
    required String? cveToUsd,
  }) async {
    developer.log(
      'A exportar relatório ${query.type} para CSV. locale=$locale, moeda=${displayCurrency.code}.',
      name: 'ReportsRepositoryImpl',
    );
    final stopwatch = Stopwatch()..start();
    final records = await _fetchRecords(query);
    developer.log(
      'Início da exportação do relatório ${query.type} para CSV. Registos: ${records.length}. locale=$locale, moeda=${displayCurrency.code}.',
      name: 'ReportsRepositoryImpl',
    );
    final rowsData = await Isolate.run(
      () => buildReportRowsInIsolate(buildReportRowsInput(query, records)),
    );
    final csv = await Isolate.run(
      () => buildReportCsvInIsolate(
        buildReportCsvInput(
          type: query.type,
          locale: locale,
          rowsData: rowsData,
          displayCurrency: displayCurrency,
          cveToEur: cveToEur,
          cveToUsd: cveToUsd,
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

  Future<List<ReportTripRecord>> _fetchRecords(ReportQuery query) async {
    const dateField = ReportTripDateField.completedAt;
    final fromInclusive = query.dateRange.start;
    final toExclusive = _toExclusiveRangeEnd(query.dateRange.end);
    developer.log(
      'A preparar leitura de relatórios com dateField=${dateField.name}, fromInclusive=$fromInclusive e toExclusive=$toExclusive.',
      name: 'ReportsRepositoryImpl',
    );
    final tripQuery = ReportTripQuery(
      dateRange: query.dateRange,
      dateField: dateField,
    );
    var remaining = tripQuery.maxRecords;
    var cursor = tripQuery.cursor;
    final records = <ReportTripRecord>[];
    var pageIndex = 1;

    while (remaining > 0) {
      final pageSize = remaining < tripQuery.pageSize
          ? remaining
          : tripQuery.pageSize;
      final pageQuery = tripQuery.withCursor(cursor, pageSize: pageSize);
      developer.log(
        'A carregar página $pageIndex de viagens para relatórios. Limite: ${pageQuery.pageSize}.',
        name: 'ReportsRepositoryImpl',
      );
      final page = await dataSource.fetchTripRecords(pageQuery);
      if (page.records.isEmpty) {
        break;
      }
      records.addAll(page.records);
      remaining -= page.records.length;
      cursor = page.nextCursor;
      if (cursor == null || page.records.length < pageQuery.pageSize) {
        break;
      }
      pageIndex += 1;
    }

    if (remaining == 0 && cursor != null) {
      developer.log(
        'CRITICAL: Limite de registos atingido em relatórios. Considere agregação/exports no backend para histórico em escala.',
        name: 'ReportsRepositoryImpl',
      );
    }

    developer.log(
      'Registos carregados para relatório: ${records.length}. dateField=${tripQuery.dateField.name}, fromInclusive=$fromInclusive, toExclusive=$toExclusive.',
      name: 'ReportsRepositoryImpl',
    );
    final filteredByDebt = _applyDebtFilter(records, query.debtFilter);
    developer.log(
      'Registos após filtro de dívida (${query.debtFilter}): ${filteredByDebt.length}.',
      name: 'ReportsRepositoryImpl',
    );
    final filteredByClient = _applyTextFilter(
      filteredByDebt,
      query.clientSearchText,
      selector: (record) => record.clientName,
    );
    developer.log(
      'Registos após filtro de cliente: ${filteredByClient.length}.',
      name: 'ReportsRepositoryImpl',
    );
    final filteredByDriver = _applyTextFilter(
      filteredByClient,
      query.driverSearchText,
      selector: (record) => record.driverName,
    );
    developer.log(
      'Registos após filtro de motorista: ${filteredByDriver.length}.',
      name: 'ReportsRepositoryImpl',
    );
    final filteredByVehicle = _applyTextFilter(
      filteredByDriver,
      query.vehicleSearchText,
      selector: (record) => record.vehicleName,
    );
    final filteredBySearch = _applyGlobalSearch(
      filteredByVehicle,
      query.searchText,
    );
    developer.log(
      'Registos finais para agregação: ${filteredBySearch.length}.',
      name: 'ReportsRepositoryImpl',
    );

    return filteredBySearch;
  }

  List<ReportTripRecord> _applyDebtFilter(
    List<ReportTripRecord> records,
    ReportDebtFilter debtFilter,
  ) {
    switch (debtFilter) {
      case ReportDebtFilter.all:
        return records;
      case ReportDebtFilter.withDebt:
        return records.where((record) => record.totalDebtMinor > 0).toList();
      case ReportDebtFilter.withoutDebt:
        return records.where((record) => record.totalDebtMinor <= 0).toList();
    }
  }

  List<ReportTripRecord> _applyTextFilter(
    List<ReportTripRecord> records,
    String? rawFilter, {
    required String Function(ReportTripRecord record) selector,
  }) {
    final normalizedFilter = _normalizeFilter(rawFilter);
    if (normalizedFilter.isEmpty) {
      return records;
    }
    return records.where((record) {
      final value = selector(record).trim().toLowerCase();
      return value.contains(normalizedFilter);
    }).toList();
  }

  String _normalizeFilter(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
  }

  List<ReportTripRecord> _applyGlobalSearch(
    List<ReportTripRecord> records,
    String? rawFilter,
  ) {
    final normalizedFilter = _normalizeFilter(rawFilter);
    if (normalizedFilter.isEmpty) {
      return records;
    }
    return records.where((record) {
      final values = <String>[
        record.id,
        record.clientName,
        record.driverName,
        record.vehicleName,
      ];
      return values.any(
        (value) => value.trim().toLowerCase().contains(normalizedFilter),
      );
    }).toList();
  }

  DateTime _toExclusiveRangeEnd(DateTime end) {
    final isMidnight =
        end.hour == 0 &&
        end.minute == 0 &&
        end.second == 0 &&
        end.millisecond == 0 &&
        end.microsecond == 0;
    return isMidnight ? end.add(const Duration(days: 1)) : end;
  }
}
