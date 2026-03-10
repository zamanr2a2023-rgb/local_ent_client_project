import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/environment_config.dart';

const List<String> _productionAutocompleteCountryCodes = <String>['CV'];
const List<String> _debugAutocompleteCountryCodes = <String>['CV', 'PT'];

final placeAutocompleteCountryCodesProvider = Provider<List<String>>((ref) {
  final countryCodes = kDebugMode || EnvironmentConfig.isDev
      ? _debugAutocompleteCountryCodes
      : _productionAutocompleteCountryCodes;
  developer.log(
    'Países permitidos no autocomplete: ${countryCodes.join(', ')} '
    '(flavor=${EnvironmentConfig.flavorName}, '
    'debug=$kDebugMode).',
    name: 'PlaceAutocompleteCountryCodesProvider',
  );
  return countryCodes;
});
