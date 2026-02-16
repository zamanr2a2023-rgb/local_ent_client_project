import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/pricing_schedule_repository.dart';
import '../mappers/pricing_schedule_firestore_mapper.dart';
import '../repositories/pricing_schedule_repository_impl.dart';

final pricingScheduleRepositoryImplementationProvider =
    Provider<PricingScheduleRepository>((ref) {
      return PricingScheduleRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const PricingScheduleFirestoreMapper(),
      );
    });
