import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/client_repository.dart';
import '../usecases/get_client_status.dart';

final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  throw UnimplementedError('ClientRepository deve ser fornecido.');
});

final getClientStatusProvider = Provider<GetClientStatus>((ref) {
  return GetClientStatus(ref.watch(clientRepositoryProvider));
});
