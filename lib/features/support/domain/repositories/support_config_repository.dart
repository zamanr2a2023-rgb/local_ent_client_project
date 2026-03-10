import '../entities/support_contact_config.dart';

abstract class SupportConfigRepository {
  Future<SupportContactConfig?> fetchConfig();

  Stream<SupportContactConfig?> watchConfig();

  Future<void> saveConfig(SupportContactConfigDraft draft);
}
