import '../entities/client_status.dart';
import '../repositories/client_repository.dart';

class GetClientStatus {
  final ClientRepository repository;

  const GetClientStatus(this.repository);

  Future<ClientStatus> call() {
    return repository.fetchStatus();
  }
}
