import 'dart:developer' as developer;

import 'package:geolocator/geolocator.dart';

import '../../domain/entities/geo_coordinates.dart';
import '../../domain/exceptions/location_permission_exception.dart';
import '../../domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  @override
  Future<GeoCoordinates> fetchCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      developer.log(
        'Serviço de localização desativado.',
        name: 'LocationRepository',
      );
      throw const LocationPermissionDeniedException(
        'Serviço de localização desativado.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      developer.log(
        'Permissão de localização negada.',
        name: 'LocationRepository',
      );
      throw const LocationPermissionDeniedException(
        'Permissão de localização negada.',
      );
    }

    developer.log(
      'A obter localização atual.',
      name: 'LocationRepository',
    );
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    return GeoCoordinates(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
