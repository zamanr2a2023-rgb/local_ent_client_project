import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/trips_repository.dart';
import '../repositories/trips_repository_impl.dart';

final tripsRepositoryImplementationProvider = Provider<TripsRepository>((ref) {
  return TripsRepositoryImpl();
});
