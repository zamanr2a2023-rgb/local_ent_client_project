import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/environment_config.dart';
import '../../../services/analytics_service.dart';
import '../firebase_analytics_service.dart';

final analyticsServiceImplementationProvider = Provider<AnalyticsService>((
  ref,
) {
  return FirebaseAnalyticsService(
    analytics: FirebaseAnalytics.instance,
    flavorName: EnvironmentConfig.flavorName,
  );
});
