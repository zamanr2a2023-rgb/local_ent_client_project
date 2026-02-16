import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/admin_user_auth_service_provider.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/firebase_storage_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../../../core/data/media/providers/image_compression_service_provider.dart';
import '../../domain/repositories/admin_users_repository.dart';
import '../mappers/admin_user_firestore_mapper.dart';
import '../repositories/admin_users_repository_impl.dart';

final adminUsersRepositoryImplementationProvider =
    Provider<AdminUsersRepository>(
      (ref) {
        return AdminUsersRepositoryImpl(
          ref.watch(adminUserAuthServiceProvider),
          ref.watch(firestoreServiceProvider),
          ref.watch(functionsServiceProvider),
          ref.watch(firebaseStorageServiceProvider),
          ref.watch(imageCompressionServiceProvider),
          const AdminUserFirestoreMapper(),
        );
      },
    );
