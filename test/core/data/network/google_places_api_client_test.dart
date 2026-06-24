import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:local_transport/core/data/network/google_places_api_client.dart';

void main() {
  test(
    'autocomplete returns empty predictions when api key is missing',
    () async {
      var requestCount = 0;
      final client = GooglePlacesApiClient(
        MockClient((request) async {
          requestCount += 1;
          return http.Response('unexpected', 500);
        }),
        '',
      );

      final payload = await client.fetchAutocomplete(
        'aix',
        countryCodes: const <String>['cv'],
        sessionToken: 'session-1',
      );

      expect(payload['status'], 'ZERO_RESULTS');
      expect(payload['predictions'], isEmpty);
      expect(requestCount, 0);
    },
  );

  test(
    'autocomplete sends geocode requests with the configured api key',
    () async {
      late Uri requestedUri;
      final client = GooglePlacesApiClient(
        MockClient((request) async {
          requestedUri = request.url;
          return http.Response(
            jsonEncode(<String, dynamic>{
              'status': 'OK',
              'predictions': <dynamic>[],
            }),
            200,
          );
        }),
        ' api-key ',
      );

      await client.fetchAutocomplete(
        'aix',
        countryCodes: const <String>['cv', 'pt'],
        sessionToken: 'session-1',
      );

      expect(requestedUri.queryParameters['key'], 'api-key');
      expect(requestedUri.queryParameters['types'], 'geocode');
      expect(
        requestedUri.queryParameters['components'],
        'country:cv|country:pt',
      );
    },
  );
}
