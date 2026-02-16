import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/tariff_repository.dart';
import '../mappers/tariff_firestore_mapper.dart';
import '../repositories/tariff_repository_impl.dart';

final tariffRepositoryImplementationProvider = Provider<TariffRepository>((
  ref,
) {
  return TariffRepositoryImpl(
    ref.watch(firestoreServiceProvider),
    const TariffFirestoreMapper(),
  );
});
