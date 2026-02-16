import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/client_repository.dart';
import '../repositories/client_repository_impl.dart';

final clientRepositoryImplementationProvider = Provider<ClientRepository>((
  ref,
) {
  return ClientRepositoryImpl();
});
