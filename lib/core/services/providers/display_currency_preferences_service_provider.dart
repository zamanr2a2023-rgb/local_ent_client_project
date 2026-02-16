import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/display_currency_preferences_service.dart';

final displayCurrencyPreferencesServiceProvider =
    Provider<DisplayCurrencyPreferencesService>((ref) {
      return DisplayCurrencyPreferencesService();
    });
