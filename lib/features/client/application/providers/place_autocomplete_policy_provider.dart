import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/environment_config.dart';
import '../policies/place_autocomplete_policy.dart';

const PlaceAutocompletePolicy _productionAutocompletePolicy =
    PlaceAutocompletePolicy(
      countryCodes: <String>['CV'],
      usesLocationBias: true,
    );

const PlaceAutocompletePolicy _debugAutocompletePolicy =
    PlaceAutocompletePolicy(
      countryCodes: <String>['CV', 'PT'],
      usesLocationBias: false,
    );

final placeAutocompletePolicyProvider = Provider<PlaceAutocompletePolicy>((
  ref,
) {
  final policy = kDebugMode || EnvironmentConfig.isDev
      ? _debugAutocompletePolicy
      : _productionAutocompletePolicy;
  developer.log(
    'Política de autocomplete resolvida: '
    'países=${policy.countryCodes.join(', ')}, '
    'bias=${policy.usesLocationBias} '
    '(flavor=${EnvironmentConfig.flavorName}, debug=$kDebugMode).',
    name: 'PlaceAutocompletePolicyProvider',
  );
  return policy;
});
