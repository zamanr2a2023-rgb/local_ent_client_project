import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/providers/connectivity_status_provider.dart';
import '../../application/providers/trips_domain_providers.dart';

final criticalTripActionAvailabilityProvider = Provider<bool>((ref) {
  ref.watch(connectivityStatusProvider);
  return ref.watch(canExecuteCriticalTripActionProvider)();
});
