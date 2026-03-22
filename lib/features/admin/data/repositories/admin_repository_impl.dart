import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/admin_status.dart';
import '../../domain/repositories/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Future<AdminStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de administração.',
      name: 'AdminRepositoryImpl',
    );
    final missingConfigs = <String>[];
    final configPaths = <String>[
      'config/cancellation_policy_admin',
      'config/currency',
      'config/operations_monitoring',
      'config/support',
      'tariffs/admin_default',
      'tariffs/public_default',
    ];

    for (final path in configPaths) {
      final document = await _firestoreService
          .getDocument<Map<String, dynamic>>(
            path: path,
            fromFirestore: (json) => json,
          );
      if (document == null) {
        missingConfigs.add(path);
        developer.log(
          'CRITICAL: configuração em falta: $path',
          name: 'AdminRepositoryImpl',
        );
      }
    }

    return AdminStatus(
      isAvailable: missingConfigs.isEmpty,
      missingConfigs: missingConfigs,
    );
  }
}
