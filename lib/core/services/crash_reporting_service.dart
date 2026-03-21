import 'package:flutter/foundation.dart';

abstract class CrashReportingService {
  Future<void> initialize();

  Future<void> setUser({
    required String userId,
    required String userRole,
  });

  Future<void> clearUser();

  Future<void> setCustomKey(
    String key,
    Object value,
  );

  Future<void> log(String message);

  Future<void> recordFlutterFatalError(FlutterErrorDetails details);

  Future<void> recordFlutterError(FlutterErrorDetails details);

  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  });
}
