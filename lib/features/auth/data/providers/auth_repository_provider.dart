import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/auth_service_provider.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../../../core/data/firebase/providers/realtime_db_auth_session_synchronizer_provider.dart';
import '../../domain/repositories/auth_repository.dart';
import '../mappers/user_profile_firestore_mapper.dart';
import '../repositories/auth_repository_impl.dart';

final authRepositoryImplementationProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authServiceProvider),
    ref.watch(firestoreServiceProvider),
    ref.watch(functionsServiceProvider),
    ref.watch(realtimeDbAuthSessionSynchronizerProvider),
    const UserProfileFirestoreMapper(),
  );
});
