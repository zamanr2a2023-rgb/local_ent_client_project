import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../firebase_options.dart';
import '../admin_user_auth_service.dart';

final adminUserAuthServiceProvider = Provider<AdminUserAuthService>((ref) {
  return AdminUserAuthService(DefaultFirebaseOptions.currentPlatform);
});
