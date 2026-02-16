import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/special_day_repository.dart';
import '../mappers/special_day_firestore_mapper.dart';
import '../repositories/special_day_repository_impl.dart';

final specialDayRepositoryImplementationProvider =
    Provider<SpecialDayRepository>((ref) {
      return SpecialDayRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const SpecialDayFirestoreMapper(),
      );
    });
