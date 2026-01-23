import 'dart:developer' as developer;

import '../../domain/entities/admin_status.dart';
import '../../domain/repositories/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  @override
  Future<AdminStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de administração.',
      name: 'AdminRepositoryImpl',
    );
    return const AdminStatus(isAvailable: true);
  }
}
