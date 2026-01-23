import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/auth_repository.dart';
import '../usecases/get_auth_status.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  throw UnimplementedError('AuthRepository deve ser fornecido.');
});

final getAuthStatusProvider = Provider<GetAuthStatus>((ref) {
  return GetAuthStatus(ref.watch(authRepositoryProvider));
});
