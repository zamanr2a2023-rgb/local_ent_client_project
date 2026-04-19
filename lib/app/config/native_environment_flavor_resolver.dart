import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'environment_flavor_resolver.dart';

class NativeEnvironmentFlavorResolver implements EnvironmentFlavorResolver {
  const NativeEnvironmentFlavorResolver();

  static const MethodChannel _channel = MethodChannel(
    'local_transport/environment',
  );

  @override
  Future<String?> resolveFlavorName() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }

    try {
      final metadata = await _channel.invokeMapMethod<String, dynamic>(
        'getEnvironmentMetadata',
      );
      final flavor = metadata?['flavor'] as String?;
      final applicationId = metadata?['applicationId'] as String?;
      if (flavor != null && flavor.isNotEmpty) {
        debugPrint(
          'NativeEnvironmentFlavorResolver: flavor Android nativo=$flavor '
          '(applicationId=$applicationId).',
        );
        return flavor;
      }
      if (applicationId != null && applicationId.endsWith('.dev')) {
        debugPrint(
          'NativeEnvironmentFlavorResolver: fallback por applicationId=$applicationId -> dev.',
        );
        return 'dev';
      }
      return null;
    } on MissingPluginException {
      debugPrint(
        'NativeEnvironmentFlavorResolver: canal nativo indisponível; a usar flavor compilado.',
      );
      return null;
    } on PlatformException catch (error) {
      debugPrint(
        'NativeEnvironmentFlavorResolver: falha ao resolver flavor nativo: '
        '${error.code}.',
      );
      return null;
    }
  }
}
