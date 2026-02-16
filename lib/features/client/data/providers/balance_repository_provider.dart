import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/balance_repository.dart';
import '../mappers/balance_firestore_mapper.dart';
import '../repositories/balance_repository_impl.dart';

final balanceRepositoryImplementationProvider = Provider<BalanceRepository>((
  ref,
) {
  return BalanceRepositoryImpl(
    ref.watch(firestoreServiceProvider),
    const BalanceFirestoreMapper(),
  );
});
