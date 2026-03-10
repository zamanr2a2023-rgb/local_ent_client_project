import '../entities/admin_transport_type.dart';
import '../entities/admin_transport_type_draft.dart';
import '../entities/admin_transport_type_update.dart';
import '../entities/admin_transport_type_update_result.dart';

abstract class AdminTransportTypeRepository {
  Stream<List<AdminTransportType>> watchTransportTypes();
  Future<void> createTransportType(AdminTransportTypeDraft draft);
  Future<AdminTransportTypeUpdateResult> updateTransportType(
    AdminTransportTypeUpdate update,
  );
}
