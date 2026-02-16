import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/services/scheduled_event_id_generator.dart';
import '../services/scheduled_event_id_generator_impl.dart';

final scheduledEventIdGeneratorImplementationProvider =
    Provider<ScheduledEventIdGenerator>((ref) {
      return ScheduledEventIdGeneratorImpl(
        ref.watch(firestoreServiceProvider),
      );
    });
