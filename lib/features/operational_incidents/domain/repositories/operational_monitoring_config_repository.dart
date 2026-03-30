import '../entities/operational_monitoring_config.dart';

abstract class OperationalMonitoringConfigRepository {
  Stream<OperationalMonitoringConfig?> watchConfig();

  Future<OperationalMonitoringConfig?> fetchConfig();

  Future<void> saveConfig(OperationalMonitoringConfigDraft draft);
}
