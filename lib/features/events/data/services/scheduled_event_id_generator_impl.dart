import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/services/scheduled_event_id_generator.dart';

class ScheduledEventIdGeneratorImpl implements ScheduledEventIdGenerator {
  ScheduledEventIdGeneratorImpl(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  String generateEventId() {
    return _firestoreService.generateDocumentId('events');
  }
}
