import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/scheduled_event_repository.dart';
import '../mappers/scheduled_event_firestore_mapper.dart';
import '../repositories/scheduled_event_repository_impl.dart';

final scheduledEventRepositoryImplementationProvider =
    Provider<ScheduledEventRepository>((ref) {
      return ScheduledEventRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const ScheduledEventFirestoreMapper(),
      );
    });
