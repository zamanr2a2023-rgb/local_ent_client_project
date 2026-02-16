import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../client/application/providers/client_domain_providers.dart';
import '../../../fleet/domain/entities/vehicle_transport_type.dart';

final vehicleTransportTypesProvider =
    FutureProvider<List<VehicleTransportType>>((ref) async {
      final types = await ref.watch(getTransportTypesProvider)();
      return types
          .map((type) => VehicleTransportType(id: type.id, name: type.name))
          .toList();
    });
