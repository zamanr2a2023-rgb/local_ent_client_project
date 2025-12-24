import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/driver_location.dart';
import '../../domain/use_cases/load_available_drivers.dart';
import '../styles/map_visual_style.dart';
import 'map_event.dart';
import 'map_failure_reason.dart';
import 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc({required LoadAvailableDriversUseCase loadAvailableDriversUseCase})
      : _loadAvailableDriversUseCase = loadAvailableDriversUseCase,
        super(MapState.initial()) {
    on<MapInitialized>(_onMapInitialized);
    on<MapCameraUpdated>(_onMapCameraUpdated);
  }

  final LoadAvailableDriversUseCase _loadAvailableDriversUseCase;

  Future<void> _onMapInitialized(
    MapInitialized event,
    Emitter<MapState> emit,
  ) async {
    debugPrint('MapBloc: initializing map data.');
    emit(state.copyWith(status: MapStatus.loading, failureReason: null));

    try {
      final drivers = await _loadAvailableDriversUseCase();
      debugPrint('MapBloc: loaded ${drivers.length} drivers.');
      final markers = _buildMarkers(drivers);
      final cameraTarget = _computeCameraTarget(drivers);

      emit(
        state.copyWith(
          status: MapStatus.ready,
          drivers: drivers,
          markers: markers,
          cameraPosition: CameraPosition(target: cameraTarget, zoom: state.zoom),
        ),
      );
    } catch (error) {
      debugPrint('MapBloc: failed to load drivers - $error');
      emit(
        state.copyWith(
          status: MapStatus.failure,
          failureReason: MapFailureReason.loadDriversFailed,
        ),
      );
    }
  }

  void _onMapCameraUpdated(
    MapCameraUpdated event,
    Emitter<MapState> emit,
  ) {
    emit(state.copyWith(zoom: event.zoom));
  }

  Set<Marker> _buildMarkers(List<DriverLocation> drivers) {
    return drivers
        .map(
          (driver) => MapVisualStyle.driverMarker(
            id: driver.id,
            position: LatLng(driver.latitude, driver.longitude),
            label: driver.name,
          ),
        )
        .toSet();
  }

  LatLng _computeCameraTarget(List<DriverLocation> drivers) {
    if (drivers.isEmpty) {
      return state.cameraPosition.target;
    }

    final total = drivers.fold(
      (latitude: 0.0, longitude: 0.0),
      (accumulator, driver) => (
        latitude: accumulator.latitude + driver.latitude,
        longitude: accumulator.longitude + driver.longitude,
      ),
    );

    return LatLng(
      total.latitude / drivers.length,
      total.longitude / drivers.length,
    );
  }
}
