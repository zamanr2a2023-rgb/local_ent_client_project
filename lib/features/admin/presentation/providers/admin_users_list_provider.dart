import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/admin_user.dart';
import '../../application/providers/admin_users_domain_providers.dart';

final adminUsersListProvider = StreamProvider<List<AdminUser>>((ref) {
  return ref.watch(watchAdminUsersProvider)();
});
