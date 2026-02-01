import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pricing/domain/providers/pricing_domain_providers.dart';
import '../providers/admin_audit_domain_providers.dart';
import '../usecases/save_tariff_with_audit.dart';

final saveTariffWithAuditProvider = Provider<SaveTariffWithAudit>((ref) {
  return SaveTariffWithAudit(
    tariffRepository: ref.watch(tariffRepositoryProvider),
    auditRepository: ref.watch(adminAuditRepositoryProvider),
  );
});
