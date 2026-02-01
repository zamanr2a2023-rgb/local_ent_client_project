import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/admin_repository.dart';
import '../repositories/admin_repository_impl.dart';

final adminRepositoryImplementationProvider = Provider<AdminRepository>((ref) {
  return AdminRepositoryImpl(ref.watch(firestoreServiceProvider));
});
