import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/transport_type_repository.dart';
import '../config/transport_type_catalog.dart';
import '../mappers/transport_type_firestore_mapper.dart';
import '../repositories/transport_type_repository_impl.dart';

final transportTypeRepositoryImplementationProvider =
    Provider<TransportTypeRepository>((ref) {
      return TransportTypeRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const TransportTypeFirestoreMapper(),
        transportTypeCatalog,
      );
    });
