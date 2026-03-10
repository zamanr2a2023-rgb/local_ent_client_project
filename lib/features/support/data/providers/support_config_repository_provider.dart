import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/support_config_repository.dart';
import '../mappers/support_contact_config_firestore_mapper.dart';
import '../repositories/support_config_repository_impl.dart';

final supportConfigRepositoryImplementationProvider =
    Provider<SupportConfigRepository>((ref) {
      return SupportConfigRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const SupportContactConfigFirestoreMapper(),
      );
    });
