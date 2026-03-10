import 'dart:developer' as developer;

import '../entities/admin_transport_type_update.dart';
import '../entities/admin_transport_type_update_result.dart';
import '../repositories/admin_transport_type_repository.dart';

class UpdateAdminTransportType {
  UpdateAdminTransportType(this._repository);

  final AdminTransportTypeRepository _repository;

  Future<AdminTransportTypeUpdateResult> call(
    AdminTransportTypeUpdate update,
  ) {
    developer.log(
      'A atualizar tipo de transporte ${update.id}.',
      name: 'UpdateAdminTransportType',
    );
    return _repository.updateTransportType(update);
  }
}
