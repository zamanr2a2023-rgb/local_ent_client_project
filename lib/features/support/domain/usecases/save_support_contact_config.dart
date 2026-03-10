import '../entities/support_contact_config.dart';
import '../repositories/support_config_repository.dart';

class SaveSupportContactConfig {
  const SaveSupportContactConfig(this._repository);

  final SupportConfigRepository _repository;

  Future<void> call(SupportContactConfigDraft draft) {
    return _repository.saveConfig(draft);
  }
}
