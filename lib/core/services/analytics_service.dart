abstract class AnalyticsService {
  Future<void> initialize();

  Future<void> setUser({
    required String userId,
    required String userRole,
  });

  Future<void> clearUser();

  Future<void> logLogin({
    required String method,
  });

  Future<void> logLogout();

  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  });
}
