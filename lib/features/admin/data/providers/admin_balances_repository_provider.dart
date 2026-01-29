import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/admin_balances_repository.dart';
import '../providers/admin_audit_repository_provider.dart';
import '../mappers/balance_adjustment_firestore_mapper.dart';
import '../mappers/client_profile_firestore_mapper.dart';
import '../repositories/admin_balances_repository_impl.dart';

final adminBalancesRepositoryImplementationProvider =
    Provider<AdminBalancesRepository>((ref) {
      return AdminBalancesRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const ClientProfileFirestoreMapper(),
        const BalanceAdjustmentFirestoreMapper(),
        ref.watch(adminAuditRepositoryImplementationProvider),
      );
    });
