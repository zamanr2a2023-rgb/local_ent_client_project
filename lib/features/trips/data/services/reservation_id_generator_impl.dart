import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/services/reservation_id_generator.dart';

class ReservationIdGeneratorImpl implements ReservationIdGenerator {
  ReservationIdGeneratorImpl(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  String generateReservationId() {
    return _firestoreService.generateDocumentId('reservations');
  }
}
