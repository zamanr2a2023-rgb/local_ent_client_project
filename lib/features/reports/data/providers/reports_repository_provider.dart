import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/reports_repository.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../repositories/reports_repository_impl.dart';
import '../sources/reports_firestore_data_source.dart';

final reportsRepositoryImplementationProvider = Provider<ReportsRepository>((
  ref,
) {
  return ReportsRepositoryImpl(
    ReportsFirestoreDataSource(ref.watch(firestoreServiceProvider)),
  );
});
