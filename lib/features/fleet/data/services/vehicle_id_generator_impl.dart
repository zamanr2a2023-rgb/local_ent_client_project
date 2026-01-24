import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/services/vehicle_id_generator.dart';

class VehicleIdGeneratorImpl implements VehicleIdGenerator {
  VehicleIdGeneratorImpl(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  String generateVehicleId() {
    return _firestoreService.generateDocumentId('vehicles');
  }
}
