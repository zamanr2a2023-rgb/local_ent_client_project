import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/lat_lng.dart';
import '../../domain/usecases/fetch_route_polyline.dart';
import 'route_preview_state.dart';

class RoutePreviewCubit extends Cubit<RoutePreviewState> {
  RoutePreviewCubit({required FetchRoutePolylineUseCase fetchRoutePolylineUseCase})
      : _fetchRoutePolylineUseCase = fetchRoutePolylineUseCase,
        super(RoutePreviewState.initial());

  final FetchRoutePolylineUseCase _fetchRoutePolylineUseCase;

  Future<void> loadRoute({
    required LatLng pickup,
    required LatLng destination,
  }) async {
    log(
      'RoutePreviewCubit: loading route preview.',
      name: 'RoutePreviewCubit',
    );
    emit(state.copyWith(status: RoutePreviewStatus.loading));

    try {
      final polyline = await _fetchRoutePolylineUseCase.execute(
        pickup: _toEntity(pickup),
        destination: _toEntity(destination),
      );
      emit(
        state.copyWith(
          status: RoutePreviewStatus.success,
          polyline: polyline
              .map((point) => LatLng(point.latitude, point.longitude))
              .toList(growable: false),
        ),
      );
    } catch (error, stackTrace) {
      log(
        'RoutePreviewCubit: failed to load route preview.',
        name: 'RoutePreviewCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(status: RoutePreviewStatus.failure));
    }
  }

  LatLngEntity _toEntity(LatLng value) {
    return LatLngEntity(latitude: value.latitude, longitude: value.longitude);
  }
}
