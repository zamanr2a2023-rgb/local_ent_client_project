import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/app/config/environment_config.dart';
import 'package:local_transport/app/config/environment_flavor_resolver.dart';
import 'package:local_transport/app/config/google_maps_api_key_resolver.dart';

void main() {
  tearDown(EnvironmentConfig.debugResetForTests);

  test('uses native flavor when resolver returns dev', () async {
    await EnvironmentConfig.initialize(
      flavorResolver: const _FakeEnvironmentFlavorResolver('dev'),
      googleMapsApiKeyResolver: const _FakeGoogleMapsApiKeyResolver(null),
    );

    expect(EnvironmentConfig.flavorName, 'dev');
    expect(EnvironmentConfig.isDev, isTrue);
  });

  test('keeps compiled flavor when resolver returns null', () async {
    await EnvironmentConfig.initialize(
      flavorResolver: const _FakeEnvironmentFlavorResolver(null),
      googleMapsApiKeyResolver: const _FakeGoogleMapsApiKeyResolver(null),
    );

    expect(EnvironmentConfig.flavorName, 'prod');
    expect(EnvironmentConfig.isDev, isFalse);
  });

  test('uses native google maps key when compiled keys are absent', () async {
    await EnvironmentConfig.initialize(
      flavorResolver: const _FakeEnvironmentFlavorResolver(null),
      googleMapsApiKeyResolver: const _FakeGoogleMapsApiKeyResolver(
        'native-key',
      ),
    );

    expect(EnvironmentConfig.googleMapsApiKey, 'native-key');
  });
}

class _FakeEnvironmentFlavorResolver implements EnvironmentFlavorResolver {
  const _FakeEnvironmentFlavorResolver(this._flavorName);

  final String? _flavorName;

  @override
  Future<String?> resolveFlavorName() async => _flavorName;
}

class _FakeGoogleMapsApiKeyResolver implements GoogleMapsApiKeyResolver {
  const _FakeGoogleMapsApiKeyResolver(this._apiKey);

  final String? _apiKey;

  @override
  Future<String?> resolveGoogleMapsApiKey() async => _apiKey;
}
