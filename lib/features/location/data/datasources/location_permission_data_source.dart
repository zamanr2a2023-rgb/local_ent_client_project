import 'dart:developer';

import 'package:permission_handler/permission_handler.dart'
    as permission_handler;

class LocationPermissionDataSource {
  Future<permission_handler.PermissionStatus> fetchStatus() async {
    log('Checking location permission status.',
        name: 'LocationPermissionDataSource');
    return permission_handler.Permission.locationWhenInUse.status;
  }

  Future<permission_handler.PermissionStatus> requestPermission() async {
    log('Requesting location permission.',
        name: 'LocationPermissionDataSource');
    return permission_handler.Permission.locationWhenInUse.request();
  }

  Future<void> openAppSettings() async {
    final didOpen = await permission_handler.openAppSettings();
    log(
      'Open app settings result: $didOpen.',
      name: 'LocationPermissionDataSource',
    );
  }
}
