import 'package:geolocator/geolocator.dart';

import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/driver_tracking_permission_status.dart';
import '../../domain/services/driver_tracking_permission_service.dart';

class GeolocatorDriverTrackingPermissionService
    implements DriverTrackingPermissionService {
  static const _logger = AppLogger(
    'GeolocatorDriverTrackingPermissionService',
  );

  @override
  Future<DriverTrackingPermissionStatus> getStatus() async {
    final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isServiceEnabled) {
      _logger.warn('Serviço de localização desativado.');
      return DriverTrackingPermissionStatus.serviceDisabled;
    }
    final permission = await Geolocator.checkPermission();
    return _mapPermission(permission);
  }

  @override
  Future<DriverTrackingPermissionStatus> requestForegroundPermission() async {
    final currentStatus = await getStatus();
    if (currentStatus == DriverTrackingPermissionStatus.serviceDisabled) {
      return currentStatus;
    }
    _logger.info('A pedir permissão foreground de localização.');
    final permission = await Geolocator.requestPermission();
    final resolvedStatus = _mapPermission(permission);
    _logger.info(
      'Resultado do pedido foreground: ${resolvedStatus.name}.',
    );
    return resolvedStatus;
  }

  @override
  Future<DriverTrackingPermissionStatus> requestAlwaysPermission() async {
    final currentStatus = await getStatus();
    if (currentStatus == DriverTrackingPermissionStatus.serviceDisabled) {
      return currentStatus;
    }
    _logger.info('A pedir permissão Always de localização.');
    final permission = await Geolocator.requestPermission();
    final resolvedStatus = _mapPermission(permission);
    _logger.info('Resultado do pedido Always: ${resolvedStatus.name}.');
    return resolvedStatus;
  }

  @override
  Future<bool> openAppSettings() async {
    _logger.warn('A abrir definições da app para localização.');
    return Geolocator.openAppSettings();
  }

  @override
  Future<bool> openLocationSettings() async {
    _logger.warn('A abrir definições do serviço de localização.');
    return Geolocator.openLocationSettings();
  }

  DriverTrackingPermissionStatus _mapPermission(
    LocationPermission permission,
  ) {
    switch (permission) {
      case LocationPermission.always:
        return DriverTrackingPermissionStatus.alwaysGranted;
      case LocationPermission.whileInUse:
        return DriverTrackingPermissionStatus.foregroundOnly;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return DriverTrackingPermissionStatus.denied;
      case LocationPermission.deniedForever:
        return DriverTrackingPermissionStatus.deniedForever;
    }
  }
}
