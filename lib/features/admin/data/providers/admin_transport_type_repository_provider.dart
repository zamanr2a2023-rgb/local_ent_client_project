import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../domain/repositories/admin_transport_type_repository.dart';
import '../mappers/admin_transport_type_firestore_mapper.dart';
import '../repositories/admin_transport_type_repository_impl.dart';

final adminTransportTypeRepositoryImplementationProvider =
    Provider<AdminTransportTypeRepository>((ref) {
      return AdminTransportTypeRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        ref.watch(functionsServiceProvider),
        const AdminTransportTypeFirestoreMapper(),
      );
    });
