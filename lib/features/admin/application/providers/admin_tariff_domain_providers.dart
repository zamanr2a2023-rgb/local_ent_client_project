import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pricing/application/providers/pricing_domain_providers.dart';
import '../../data/providers/admin_tariff_repository_provider.dart';
import '../../domain/usecases/save_tariff_with_audit.dart';

final saveTariffWithAuditProvider = Provider<SaveTariffWithAudit>((ref) {
  return SaveTariffWithAudit(
    adminTariffRepository: ref.watch(adminTariffRepositoryProvider),
    tariffRepository: ref.watch(tariffRepositoryProvider),
  );
});
