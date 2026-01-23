import 'dart:developer' as developer;

import '../../domain/entities/client_status.dart';
import '../../domain/repositories/client_repository.dart';

class ClientRepositoryImpl implements ClientRepository {
  @override
  Future<ClientStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de cliente.',
      name: 'ClientRepositoryImpl',
    );
    return const ClientStatus(isAvailable: true);
  }
}
