import '../entities/admin_transport_type.dart';
import '../entities/admin_transport_type_draft.dart';

abstract class AdminTransportTypeRepository {
  Stream<List<AdminTransportType>> watchTransportTypes();
  Future<void> createTransportType(AdminTransportTypeDraft draft);
}
