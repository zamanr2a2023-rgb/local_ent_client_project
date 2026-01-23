import 'dart:developer' as developer;

import '../../domain/entities/auth_status.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<AuthStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de autenticação.',
      name: 'AuthRepositoryImpl',
    );
    return const AuthStatus(isAvailable: true);
  }
}
