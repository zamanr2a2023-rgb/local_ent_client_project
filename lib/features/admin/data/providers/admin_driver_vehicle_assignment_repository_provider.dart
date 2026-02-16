import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/admin_driver_vehicle_assignment_repository.dart';
import '../repositories/admin_driver_vehicle_assignment_repository_impl.dart';

final adminDriverVehicleAssignmentRepositoryImplementationProvider =
    Provider<AdminDriverVehicleAssignmentRepository>((ref) {
      return AdminDriverVehicleAssignmentRepositoryImpl(
        ref.watch(firestoreServiceProvider),
      );
    });
