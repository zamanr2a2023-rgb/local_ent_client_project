import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/admin_transport_type.dart';
import '../../domain/providers/admin_transport_type_domain_providers.dart';

final adminTransportTypeListProvider =
    StreamProvider<List<AdminTransportType>>((ref) {
  return ref.watch(watchAdminTransportTypesProvider)();
});
