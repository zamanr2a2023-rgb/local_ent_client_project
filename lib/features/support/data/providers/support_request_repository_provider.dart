import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../domain/repositories/support_request_repository.dart';
import '../mappers/support_request_firestore_mapper.dart';
import '../repositories/support_request_repository_impl.dart';

final supportRequestRepositoryImplementationProvider =
    Provider<SupportRequestRepository>((ref) {
      return SupportRequestRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        ref.watch(functionsServiceProvider),
        const SupportRequestFirestoreMapper(),
      );
    });
