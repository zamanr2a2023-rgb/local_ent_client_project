import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../domain/repositories/operational_incident_repository.dart';
import '../mappers/operational_monitoring_firestore_mapper.dart';
import '../repositories/operational_incident_repository_impl.dart';

final operationalIncidentRepositoryProvider =
    Provider<OperationalIncidentRepository>((ref) {
      return OperationalIncidentRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        ref.watch(functionsServiceProvider),
        const OperationalMonitoringFirestoreMapper(),
      );
    });
