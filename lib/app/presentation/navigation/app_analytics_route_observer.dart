import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/services/analytics_service.dart';

class AppAnalyticsRouteObserver extends NavigatorObserver {
  AppAnalyticsRouteObserver(this._analyticsService);

  final AnalyticsService _analyticsService;
  final AppLogger _logger = const AppLogger('AppAnalyticsRouteObserver');

  @override
  void didPush(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    super.didPush(route, previousRoute);
    _track(route);
  }

  @override
  void didPop(
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    super.didPop(route, previousRoute);
    _track(previousRoute);
  }

  @override
  void didReplace({
    Route<dynamic>? newRoute,
    Route<dynamic>? oldRoute,
  }) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _track(newRoute);
  }

  void _track(Route<dynamic>? route) {
    final screenName = _resolveScreenName(route);
    if (screenName == null) {
      return;
    }
    _logger.debug(
      'A registar screen view.',
      requestId: screenName,
    );
    unawaited(
      _analyticsService.logScreenView(
        screenName: screenName,
        screenClass: route.runtimeType.toString(),
      ),
    );
  }

  String? _resolveScreenName(Route<dynamic>? route) {
    if (route is! PageRoute<dynamic>) {
      return null;
    }
    final routeName = route.settings.name?.trim();
    if (routeName != null && routeName.isNotEmpty) {
      return routeName;
    }
    return route.runtimeType.toString();
  }
}
