import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/admin_audit_repository.dart';
import '../mappers/audit_entry_firestore_mapper.dart';
import '../repositories/admin_audit_repository_impl.dart';

final adminAuditRepositoryImplementationProvider =
    Provider<AdminAuditRepository>((ref) {
      return AdminAuditRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        ref.watch(functionsServiceProvider),
        const AuditEntryFirestoreMapper(),
      );
    });
