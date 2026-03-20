import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../admin/data/mappers/balance_adjustment_firestore_mapper.dart';
import '../../../admin/data/mappers/client_profile_firestore_mapper.dart';
import '../../domain/repositories/client_statement_repository.dart';
import '../repositories/client_statement_repository_impl.dart';

final clientStatementRepositoryImplementationProvider =
    Provider<ClientStatementRepository>((ref) {
      return ClientStatementRepositoryImpl(
        firestoreService: ref.watch(firestoreServiceProvider),
        balanceAdjustmentMapper: const BalanceAdjustmentFirestoreMapper(),
        clientProfileMapper: const ClientProfileFirestoreMapper(),
      );
    });
