import '../entities/support_contact_config.dart';
import '../repositories/support_config_repository.dart';

class WatchSupportContactConfig {
  const WatchSupportContactConfig(this._repository);

  final SupportConfigRepository _repository;

  Stream<SupportContactConfig?> call() {
    return _repository.watchConfig();
  }
}
