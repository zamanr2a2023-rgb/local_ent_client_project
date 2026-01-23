import '../../domain/services/trip_id_generator.dart';
import '../../../../core/data/firebase/firestore_service.dart';

class TripIdGeneratorImpl implements TripIdGenerator {
  TripIdGeneratorImpl(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  String generateTripId() {
    return _firestoreService.generateDocumentId('trips');
  }

  @override
  String generateTripEventId(String tripId) {
    return _firestoreService.generateDocumentId('tripEvents/$tripId/events');
  }
}
