import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/admin_repository.dart';
import '../../domain/usecases/get_admin_status.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  throw UnimplementedError('AdminRepository deve ser fornecido.');
});

final getAdminStatusProvider = Provider<GetAdminStatus>((ref) {
  return GetAdminStatus(ref.watch(adminRepositoryProvider));
});
