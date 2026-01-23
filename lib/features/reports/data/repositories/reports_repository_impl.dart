import 'dart:developer' as developer;

import '../../domain/entities/reports_status.dart';
import '../../domain/repositories/reports_repository.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  @override
  Future<ReportsStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de relatórios.',
      name: 'ReportsRepositoryImpl',
    );
    return const ReportsStatus(isAvailable: true);
  }
}
