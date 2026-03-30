import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../../pricing/data/mappers/tariff_firestore_mapper.dart';
import '../../domain/repositories/admin_tariff_repository.dart';
import '../repositories/admin_tariff_repository_impl.dart';

final adminTariffRepositoryProvider = Provider<AdminTariffRepository>((ref) {
  return AdminTariffRepositoryImpl(
    ref.watch(functionsServiceProvider),
    const TariffFirestoreMapper(),
  );
});
