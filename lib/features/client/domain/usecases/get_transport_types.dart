import '../entities/transport_type.dart';
import '../repositories/transport_type_repository.dart';

class GetTransportTypes {
  GetTransportTypes(this.repository);

  final TransportTypeRepository repository;

  Future<List<TransportType>> call() {
    return repository.fetchTransportTypes();
  }
}
