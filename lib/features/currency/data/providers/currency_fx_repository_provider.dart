import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/currency_fx_repository.dart';
import '../mappers/currency_fx_config_firestore_mapper.dart';
import '../repositories/currency_fx_repository_impl.dart';

final currencyFxRepositoryImplementationProvider =
    Provider<CurrencyFxRepository>((ref) {
      return CurrencyFxRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const CurrencyFxConfigFirestoreMapper(),
      );
    });
