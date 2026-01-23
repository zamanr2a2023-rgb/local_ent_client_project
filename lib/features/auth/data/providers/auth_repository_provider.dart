import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/auth_service_provider.dart';
import '../../domain/repositories/auth_repository.dart';
import '../repositories/auth_repository_impl.dart';

final authRepositoryImplementationProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authServiceProvider));
});
