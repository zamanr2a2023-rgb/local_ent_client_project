import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pricing/application/providers/pricing_domain_providers.dart';
import './admin_audit_domain_providers.dart';
import '../../domain/usecases/save_tariff_with_audit.dart';

final saveTariffWithAuditProvider = Provider<SaveTariffWithAudit>((ref) {
  return SaveTariffWithAudit(
    tariffRepository: ref.watch(tariffRepositoryProvider),
    auditRepository: ref.watch(adminAuditRepositoryProvider),
  );
});
