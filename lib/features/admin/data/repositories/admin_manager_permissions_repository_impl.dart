import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../../auth/domain/entities/manager_permission.dart';
import '../../domain/entities/admin_manager_permissions_entry.dart';
import '../../domain/repositories/admin_manager_permissions_repository.dart';
import '../mappers/admin_manager_permissions_firestore_mapper.dart';

class AdminManagerPermissionsRepositoryImpl
    implements AdminManagerPermissionsRepository {
  AdminManagerPermissionsRepositoryImpl(
    this._firestoreService,
    this._functionsService,
    this._mapper,
  );

  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
  final AdminManagerPermissionsFirestoreMapper _mapper;

  @override
  Stream<List<AdminManagerPermissionsEntry>> watchManagers() {
    developer.log(
      'A observar managers para configuração de permissões.',
      name: 'AdminManagerPermissionsRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'users',
      queryBuilder: (collection) =>
          collection.where('role', isEqualTo: 'manager'),
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<void> setManagerPermissions({
    required String userId,
    required Map<ManagerPermission, bool> permissions,
  }) async {
    developer.log(
      'A atualizar permissões do manager $userId.',
      name: 'AdminManagerPermissionsRepositoryImpl',
    );
    await _functionsService.call<Map<String, dynamic>>(
      name: 'setManagerPermissions',
      parameters: _mapper.toCallablePayload(
        userId: userId,
        permissions: permissions,
      ),
    );
  }
}
