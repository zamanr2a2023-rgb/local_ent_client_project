import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/reports_status.dart';
import '../../application/providers/reports_domain_providers.dart';

final reportsStatusProvider = FutureProvider<ReportsStatus>((ref) {
  developer.log(
    'A obter estado de relatórios.',
    name: 'ReportsStatusProvider',
  );
  return ref.watch(getReportsStatusProvider)();
});
