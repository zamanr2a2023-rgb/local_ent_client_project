import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/list_filters_preferences_service.dart';

final listFiltersPreferencesServiceProvider =
    Provider<ListFiltersPreferencesService>((ref) {
      return ListFiltersPreferencesService();
    });
