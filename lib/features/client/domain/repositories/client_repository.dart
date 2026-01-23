import '../entities/client_status.dart';

abstract class ClientRepository {
  Future<ClientStatus> fetchStatus();
}
