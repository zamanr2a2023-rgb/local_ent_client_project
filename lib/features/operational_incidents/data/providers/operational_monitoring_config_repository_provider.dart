import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/operational_monitoring_config_repository.dart';
import '../mappers/operational_monitoring_config_firestore_mapper.dart';
import '../repositories/operational_monitoring_config_repository_impl.dart';

final operationalMonitoringConfigRepositoryProvider =
    Provider<OperationalMonitoringConfigRepository>((ref) {
      return OperationalMonitoringConfigRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const OperationalMonitoringConfigFirestoreMapper(),
      );
    });
