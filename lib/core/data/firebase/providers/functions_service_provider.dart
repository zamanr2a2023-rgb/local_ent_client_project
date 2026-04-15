import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config_provider.dart';
import 'auth_service_provider.dart';
import '../functions_service.dart';

final functionsServiceProvider = Provider<FunctionsService>((ref) {
  final authService = ref.watch(authServiceProvider);
  return FunctionsService(
    FirebaseFunctions.instanceFor(app: Firebase.app()),
    appConfig: ref.watch(appConfigProvider),
    authSessionSynchronizer: ({required forceRefresh}) async {
      final user = authService.currentUser();
      final uid = user?.uid.trim();
      if (user == null || uid == null || uid.isEmpty) {
        return const FunctionsAuthSession.unauthenticated();
      }
      final token = await authService.getIdToken(
        user,
        forceRefresh: forceRefresh,
      );
      return FunctionsAuthSession(
        uid: uid,
        hasToken: token?.trim().isNotEmpty ?? false,
      );
    },
    onAuthenticationFailure: () => authService.signOut(),
  );
});
