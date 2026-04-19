import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/recent_destinations_preferences_service.dart';

final recentDestinationsPreferencesServiceProvider =
    Provider<RecentDestinationsPreferencesService>((ref) {
      return RecentDestinationsPreferencesService();
    });
