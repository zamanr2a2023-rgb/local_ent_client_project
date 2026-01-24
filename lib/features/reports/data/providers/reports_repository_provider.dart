import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/reports_repository.dart';
import '../repositories/reports_repository_impl.dart';
import '../sources/reports_in_memory_data_source.dart';

final reportsRepositoryImplementationProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepositoryImpl(ReportsInMemoryDataSource());
});
