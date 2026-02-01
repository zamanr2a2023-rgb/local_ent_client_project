import 'dart:developer' as developer;

import '../entities/admin_transport_type.dart';
import '../repositories/admin_transport_type_repository.dart';

class WatchAdminTransportTypes {
  WatchAdminTransportTypes(this._repository);

  final AdminTransportTypeRepository _repository;

  Stream<List<AdminTransportType>> call() {
    developer.log(
      'A subscrever tipos de transporte.',
      name: 'WatchAdminTransportTypes',
    );
    return _repository.watchTransportTypes();
  }
}
