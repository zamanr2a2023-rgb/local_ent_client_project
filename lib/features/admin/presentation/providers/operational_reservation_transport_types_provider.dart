import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../client/application/providers/client_domain_providers.dart';
import '../../../client/domain/entities/transport_type.dart';

final operationalReservationTransportTypesProvider =
    FutureProvider<List<TransportType>>((ref) {
      return ref.watch(getTransportTypesProvider)();
    });
