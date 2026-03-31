import '../entities/operational_monitoring_config.dart';
import '../repositories/operational_monitoring_config_repository.dart';

class WatchOperationalMonitoringConfig {
  const WatchOperationalMonitoringConfig(this._repository);

  final OperationalMonitoringConfigRepository _repository;

  Stream<OperationalMonitoringConfig?> call() => _repository.watchConfig();
}

class GetOperationalMonitoringConfig {
  const GetOperationalMonitoringConfig(this._repository);

  final OperationalMonitoringConfigRepository _repository;

  Future<OperationalMonitoringConfig?> call() => _repository.fetchConfig();
}

class SaveOperationalMonitoringConfig {
  const SaveOperationalMonitoringConfig(this._repository);

  final OperationalMonitoringConfigRepository _repository;

  Future<void> call(OperationalMonitoringConfigDraft draft) =>
      _repository.saveConfig(draft);
}
