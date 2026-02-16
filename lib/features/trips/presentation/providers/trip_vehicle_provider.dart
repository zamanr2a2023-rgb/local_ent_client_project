import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/application/providers/vehicle_domain_providers.dart';

final tripVehicleProvider = FutureProvider.autoDispose
    .family<Vehicle?, String?>(
      (ref, vehicleId) async {
        final resolvedId = vehicleId?.trim() ?? '';
        if (resolvedId.isEmpty) {
          return null;
        }
        developer.log(
          'A obter detalhes da viatura $resolvedId para viagem.',
          name: 'TripVehicleProvider',
        );
        final getVehicleById = ref.watch(getVehicleByIdProvider);
        return getVehicleById(resolvedId);
      },
    );
