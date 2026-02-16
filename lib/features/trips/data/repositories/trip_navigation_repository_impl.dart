import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/trip_route_point.dart';
import '../../domain/repositories/trip_navigation_repository.dart';

class TripNavigationRepositoryImpl implements TripNavigationRepository {
  @override
  Future<bool> openExternalNavigation({
    required TripRoutePoint destination,
    String? label,
  }) async {
    final uri = _buildNavigationUri(
      destination: destination,
      label: label,
    );
    if (!await canLaunchUrl(uri)) {
      developer.log(
        'Sem handler para abrir navegação externa: $uri',
        name: 'TripNavigationRepositoryImpl',
      );
      return false;
    }
    final mode = kIsWeb
        ? LaunchMode.platformDefault
        : LaunchMode.externalApplication;
    final launched = await launchUrl(uri, mode: mode);
    if (!launched) {
      developer.log(
        'Falha ao abrir navegação externa: $uri',
        name: 'TripNavigationRepositoryImpl',
      );
    }
    return launched;
  }

  Uri _buildNavigationUri({
    required TripRoutePoint destination,
    required String? label,
  }) {
    final coordinates = '${destination.latitude},${destination.longitude}';
    if (kIsWeb) {
      return Uri.https(
        'www.google.com',
        '/maps/search/',
        {
          'api': '1',
          'query': coordinates,
        },
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return Uri.http(
        'maps.apple.com',
        '/',
        {
          'll': coordinates,
          if (label != null && label.isNotEmpty) 'q': label,
        },
      );
    }
    return Uri.https(
      'www.google.com',
      '/maps/search/',
      {
        'api': '1',
        'query': coordinates,
      },
    );
  }
}
