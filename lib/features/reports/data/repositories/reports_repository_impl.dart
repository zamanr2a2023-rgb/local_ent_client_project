import 'dart:developer' as developer;
import 'dart:isolate';

import '../../domain/entities/report_query.dart';
import '../../domain/entities/report_result.dart';
import '../../domain/entities/reports_status.dart';
import '../../domain/repositories/reports_repository.dart';
import '../helpers/report_processing.dart';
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
      () => buildReportRowsInIsolate(buildReportRowsInput(query, records)),
    );
    final csv = await Isolate.run(
      () => buildReportCsvInIsolate(
        buildReportCsvInput(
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
