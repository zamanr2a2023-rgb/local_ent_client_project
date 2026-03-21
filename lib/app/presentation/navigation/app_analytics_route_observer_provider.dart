import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/providers/analytics_service_provider.dart';
import 'app_analytics_route_observer.dart';

final appAnalyticsRouteObserverProvider = Provider<NavigatorObserver>((ref) {
  return AppAnalyticsRouteObserver(ref.watch(analyticsServiceProvider));
});
