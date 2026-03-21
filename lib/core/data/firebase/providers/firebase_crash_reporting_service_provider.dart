import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/environment_config.dart';
import '../../../services/crash_reporting_service.dart';
import '../firebase_crash_reporting_service.dart';

final crashReportingServiceImplementationProvider =
    Provider<CrashReportingService>((ref) {
      return FirebaseCrashReportingService(
        crashlytics: FirebaseCrashlytics.instance,
        flavorName: EnvironmentConfig.flavorName,
      );
    });
