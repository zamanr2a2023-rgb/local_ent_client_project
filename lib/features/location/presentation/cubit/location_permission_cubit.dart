import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_location_permission_status.dart';
import '../../domain/usecases/open_location_permission_settings.dart';
import '../../domain/usecases/request_location_permission.dart';
import 'location_permission_state.dart';

class LocationPermissionCubit extends Cubit<LocationPermissionState> {
  LocationPermissionCubit({
    required GetLocationPermissionStatusUseCase getStatusUseCase,
    required RequestLocationPermissionUseCase requestPermissionUseCase,
    required OpenLocationPermissionSettingsUseCase openSettingsUseCase,
  })  : _getStatusUseCase = getStatusUseCase,
        _requestPermissionUseCase = requestPermissionUseCase,
        _openSettingsUseCase = openSettingsUseCase,
        super(const LocationPermissionState.initial());

  final GetLocationPermissionStatusUseCase _getStatusUseCase;
  final RequestLocationPermissionUseCase _requestPermissionUseCase;
  final OpenLocationPermissionSettingsUseCase _openSettingsUseCase;

  Future<void> initialize() async {
    emit(const LocationPermissionState.requesting());
    try {
      final currentStatus = await _getStatusUseCase();
      if (currentStatus.isGranted) {
        log('Location permission already granted.',
            name: 'LocationPermissionCubit');
        emit(const LocationPermissionState.granted());
        return;
      }

      await requestPermission();
    } catch (error, stackTrace) {
      log(
        'Failed to initialize location permission.',
        name: 'LocationPermissionCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        const LocationPermissionState.failure(
          message: 'Unable to check location permission.',
        ),
      );
    }
  }

  Future<void> requestPermission() async {
    emit(const LocationPermissionState.requesting());
    try {
      final status = await _requestPermissionUseCase();

      if (status.isGranted) {
        emit(const LocationPermissionState.granted());
        return;
      }

      if (status.isPermanentlyDenied) {
        emit(
          const LocationPermissionState.permanentlyDenied(
            message: 'Location access is blocked. Enable it in settings.',
          ),
        );
        return;
      }

      emit(
        const LocationPermissionState.denied(
          message: 'Location access is needed to show your position.',
        ),
      );
    } catch (error, stackTrace) {
      log(
        'Failed to request location permission.',
        name: 'LocationPermissionCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        const LocationPermissionState.failure(
          message: 'Unable to request location permission.',
        ),
      );
    }
  }

  Future<void> openSettings() async {
    try {
      await _openSettingsUseCase();
    } catch (error, stackTrace) {
      log(
        'Failed to open app settings.',
        name: 'LocationPermissionCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        const LocationPermissionState.failure(
          message: 'Unable to open settings right now.',
        ),
      );
    }
  }
}
