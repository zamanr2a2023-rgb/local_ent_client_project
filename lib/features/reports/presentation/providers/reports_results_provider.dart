import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/report_result.dart';
import '../../application/providers/reports_domain_providers.dart';
import 'reports_filter_controller.dart';
import 'reports_filter_query_mapper.dart';

final reportsResultsProvider = FutureProvider<ReportResult>((ref) {
  final filter = ref.watch(reportsFilterProvider);
  developer.log(
    'A carregar relatório para ${filter.type}.',
    name: 'ReportsResultsProvider',
  );
  final query = buildReportQueryFromFilter(filter);
  return ref.watch(getReportsProvider)(query);
});
