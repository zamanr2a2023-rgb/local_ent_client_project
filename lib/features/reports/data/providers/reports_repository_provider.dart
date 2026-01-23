import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/reports_repository.dart';
import '../repositories/reports_repository_impl.dart';

final reportsRepositoryImplementationProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepositoryImpl();
});
