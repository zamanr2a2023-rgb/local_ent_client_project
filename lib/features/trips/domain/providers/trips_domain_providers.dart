import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/trips_repository.dart';
import '../usecases/get_trips_status.dart';

final tripsRepositoryProvider = Provider<TripsRepository>((ref) {
  throw UnimplementedError('TripsRepository deve ser fornecido.');
});

final getTripsStatusProvider = Provider<GetTripsStatus>((ref) {
  return GetTripsStatus(ref.watch(tripsRepositoryProvider));
});
