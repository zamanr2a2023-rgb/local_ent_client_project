import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../mappers/user_profile_firestore_mapper.dart';
import '../repositories/user_profile_repository_impl.dart';

final userProfileRepositoryImplementationProvider =
    Provider<UserProfileRepository>((ref) {
      return UserProfileRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const UserProfileFirestoreMapper(),
      );
    });
