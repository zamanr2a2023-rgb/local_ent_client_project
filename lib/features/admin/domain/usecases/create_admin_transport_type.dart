import 'dart:developer' as developer;

import '../entities/admin_transport_type_draft.dart';
import '../repositories/admin_transport_type_repository.dart';

class CreateAdminTransportType {
  CreateAdminTransportType(this._repository);

  final AdminTransportTypeRepository _repository;

  Future<void> call(AdminTransportTypeDraft draft) {
    developer.log(
      'A criar tipo de transporte ${draft.name}.',
      name: 'CreateAdminTransportType',
    );
    return _repository.createTransportType(draft);
  }
}
