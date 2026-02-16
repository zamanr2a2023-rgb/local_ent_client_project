import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/location_repository.dart';
import '../repositories/location_repository_impl.dart';

final locationRepositoryImplementationProvider = Provider<LocationRepository>((
  ref,
) {
  return LocationRepositoryImpl();
});
