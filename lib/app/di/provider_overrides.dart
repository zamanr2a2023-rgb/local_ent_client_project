import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/admin/data/providers/admin_repository_provider.dart';
import '../../features/admin/domain/providers/admin_domain_providers.dart';
import '../../features/auth/data/providers/auth_repository_provider.dart';
import '../../features/auth/domain/providers/auth_domain_providers.dart';
import '../../features/client/data/providers/client_repository_provider.dart';
import '../../features/client/domain/providers/client_domain_providers.dart';
import '../../features/driver/data/providers/driver_repository_provider.dart';
import '../../features/driver/domain/providers/driver_domain_providers.dart';
import '../../features/onboarding/data/providers/onboarding_repository_provider.dart';
import '../../features/onboarding/domain/providers/onboarding_domain_providers.dart';
import '../../features/pricing/data/providers/pricing_repository_provider.dart';
import '../../features/pricing/domain/providers/pricing_domain_providers.dart';
import '../../features/reports/data/providers/reports_repository_provider.dart';
import '../../features/reports/domain/providers/reports_domain_providers.dart';
import '../../features/trips/data/providers/trips_repository_provider.dart';
import '../../features/trips/domain/providers/trips_domain_providers.dart';

List<Override> buildProviderOverrides() {
  return <Override>[
    adminRepositoryProvider.overrideWithProvider(
      adminRepositoryImplementationProvider,
    ),
    authRepositoryProvider.overrideWithProvider(
      authRepositoryImplementationProvider,
    ),
    clientRepositoryProvider.overrideWithProvider(
      clientRepositoryImplementationProvider,
    ),
    driverRepositoryProvider.overrideWithProvider(
      driverRepositoryImplementationProvider,
    ),
    onboardingRepositoryProvider.overrideWithProvider(
      onboardingRepositoryImplementationProvider,
    ),
    pricingRepositoryProvider.overrideWithProvider(
      pricingRepositoryImplementationProvider,
    ),
    reportsRepositoryProvider.overrideWithProvider(
      reportsRepositoryImplementationProvider,
    ),
    tripsRepositoryProvider.overrideWithProvider(
      tripsRepositoryImplementationProvider,
    ),
  ];
}
