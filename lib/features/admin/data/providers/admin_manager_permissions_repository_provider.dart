import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../domain/repositories/admin_manager_permissions_repository.dart';
import '../mappers/admin_manager_permissions_firestore_mapper.dart';
import '../repositories/admin_manager_permissions_repository_impl.dart';

final adminManagerPermissionsRepositoryImplementationProvider =
    Provider<AdminManagerPermissionsRepository>((ref) {
      return AdminManagerPermissionsRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        ref.watch(functionsServiceProvider),
        const AdminManagerPermissionsFirestoreMapper(),
      );
    });
