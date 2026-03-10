import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/admin_transport_type_repository.dart';
import '../../domain/usecases/create_admin_transport_type.dart';
import '../../domain/usecases/update_admin_transport_type.dart';
import '../../domain/usecases/watch_admin_transport_types.dart';

final adminTransportTypeRepositoryProvider =
    Provider<AdminTransportTypeRepository>((ref) {
      throw UnimplementedError(
        'AdminTransportTypeRepository deve ser fornecido.',
      );
    });

final watchAdminTransportTypesProvider = Provider<WatchAdminTransportTypes>((
  ref,
) {
  return WatchAdminTransportTypes(
    ref.watch(adminTransportTypeRepositoryProvider),
  );
});

final createAdminTransportTypeProvider = Provider<CreateAdminTransportType>((
  ref,
) {
  return CreateAdminTransportType(
    ref.watch(adminTransportTypeRepositoryProvider),
  );
});

final updateAdminTransportTypeProvider = Provider<UpdateAdminTransportType>((
  ref,
) {
  return UpdateAdminTransportType(
    ref.watch(adminTransportTypeRepositoryProvider),
  );
});
