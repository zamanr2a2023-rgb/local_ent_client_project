import '../entities/transport_type.dart';
import '../repositories/transport_type_repository.dart';

class GetDefaultTransportType {
  GetDefaultTransportType(this.repository);

  final TransportTypeRepository repository;

  Future<TransportType> call() {
    return repository.getDefaultTransportType();
  }
}
