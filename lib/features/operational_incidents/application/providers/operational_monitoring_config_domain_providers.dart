import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/operational_monitoring_config_repository_provider.dart';
import '../../domain/usecases/operational_monitoring_config_usecases.dart';

final watchOperationalMonitoringConfigProvider =
    Provider<WatchOperationalMonitoringConfig>((ref) {
      return WatchOperationalMonitoringConfig(
        ref.watch(operationalMonitoringConfigRepositoryProvider),
      );
    });

final getOperationalMonitoringConfigProvider =
    Provider<GetOperationalMonitoringConfig>((ref) {
      return GetOperationalMonitoringConfig(
        ref.watch(operationalMonitoringConfigRepositoryProvider),
      );
    });

final saveOperationalMonitoringConfigProvider =
    Provider<SaveOperationalMonitoringConfig>((ref) {
      return SaveOperationalMonitoringConfig(
        ref.watch(operationalMonitoringConfigRepositoryProvider),
      );
    });
