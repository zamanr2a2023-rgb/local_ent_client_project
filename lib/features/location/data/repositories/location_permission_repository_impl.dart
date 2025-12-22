import 'dart:developer';

import 'package:permission_handler/permission_handler.dart'
    as permission_handler;

import '../../domain/entities/location_permission_status.dart';
import '../../domain/repositories/location_permission_repository.dart';
import '../datasources/location_permission_data_source.dart';

class LocationPermissionRepositoryImpl implements LocationPermissionRepository {
  LocationPermissionRepositoryImpl(this._dataSource);

  final LocationPermissionDataSource _dataSource;

  @override
  Future<LocationPermissionStatus> getStatus() async {
    final status = await _dataSource.fetchStatus();
    final mapped = _mapStatus(status);
    log(
      'Location permission status: granted=${mapped.isGranted}, '
      'permanentlyDenied=${mapped.isPermanentlyDenied}.',
      name: 'LocationPermissionRepositoryImpl',
    );
    return mapped;
  }

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    final status = await _dataSource.requestPermission();
    final mapped = _mapStatus(status);
    log(
      'Location permission requested: granted=${mapped.isGranted}, '
      'permanentlyDenied=${mapped.isPermanentlyDenied}.',
      name: 'LocationPermissionRepositoryImpl',
    );
    return mapped;
  }

  @override
  Future<void> openAppSettings() {
    return _dataSource.openAppSettings();
  }

  LocationPermissionStatus _mapStatus(
    permission_handler.PermissionStatus status,
  ) {
    final isGranted = status.isGranted || status.isLimited;
    final isPermanentlyDenied =
        status.isPermanentlyDenied || status.isRestricted;
    return LocationPermissionStatus(
      isGranted: isGranted,
      isPermanentlyDenied: isPermanentlyDenied,
    );
  }
}
