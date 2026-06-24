import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'google_maps_api_key_resolver.dart';

class NativeGoogleMapsApiKeyResolver implements GoogleMapsApiKeyResolver {
  const NativeGoogleMapsApiKeyResolver();

  static const MethodChannel _channel = MethodChannel('local_transport/maps');

  @override
  Future<String?> resolveGoogleMapsApiKey() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return null;
    }

    try {
      final apiKey = await _channel.invokeMethod<String>('getGoogleMapsApiKey');
      final trimmed = apiKey?.trim();
      if (trimmed == null || trimmed.isEmpty) {
        return null;
      }
      return trimmed;
    } on MissingPluginException {
      debugPrint(
        'NativeGoogleMapsApiKeyResolver: canal nativo indisponível; '
        'a usar chave compilada.',
      );
      return null;
    } on PlatformException catch (error) {
      debugPrint(
        'NativeGoogleMapsApiKeyResolver: falha ao resolver chave nativa: '
        '${error.code}.',
      );
      return null;
    }
  }
}
