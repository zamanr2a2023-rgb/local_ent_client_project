import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/config/build_config.dart';
import '../../domain/entities/map_availability.dart';
import 'map_platform_data_source.dart';

class MethodChannelMapPlatformDataSource implements MapPlatformDataSource {
  static const MethodChannel _channel = MethodChannel('local_transport/maps');

  @override
  Future<MapAvailability> fetchAvailability() async {
    if (!BuildConfig.enableGoogleMaps) {
      debugPrint('MapPlatformDataSource: maps disabled for this build.');
      return const MapAvailability.unavailable(
        reason: 'Google Maps is disabled for this build.',
      );
    }

    if (kIsWeb) {
      debugPrint('MapPlatformDataSource: maps disabled on web.');
      return const MapAvailability.unavailable(
        reason: 'Google Maps is not available on web.',
      );
    }

    try {
      final isAvailable =
          await _channel.invokeMethod<bool>('isGoogleMapsAvailable') ?? false;
      debugPrint(
        'MapPlatformDataSource: Google Maps availability=$isAvailable.',
      );

      if (isAvailable) {
        return const MapAvailability.available();
      }

      return const MapAvailability.unavailable(
        reason: 'Google Maps API key is missing.',
      );
    } on MissingPluginException catch (error) {
      debugPrint('MapPlatformDataSource: missing plugin - $error');
      return const MapAvailability.unavailable(
        reason: 'Maps platform integration is unavailable.',
      );
    } on PlatformException catch (error) {
      debugPrint('MapPlatformDataSource: platform error - $error');
      return const MapAvailability.unavailable(
        reason: 'Unable to verify Google Maps availability.',
      );
    }
  }
}
