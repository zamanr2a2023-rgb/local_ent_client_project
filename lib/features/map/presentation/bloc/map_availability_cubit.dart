import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/map_availability_reason.dart';
import '../../domain/use_cases/get_map_availability.dart';
import 'map_availability_state.dart';

class MapAvailabilityCubit extends Cubit<MapAvailabilityState> {
  MapAvailabilityCubit({required GetMapAvailabilityUseCase useCase})
      : _useCase = useCase,
        super(const MapAvailabilityState.loading());

  final GetMapAvailabilityUseCase _useCase;

  Future<void> loadAvailability() async {
    debugPrint('MapAvailabilityCubit: checking Google Maps availability.');
    try {
      final availability = await _useCase();

      if (availability.isAvailable) {
        debugPrint('MapAvailabilityCubit: Google Maps available.');
        emit(const MapAvailabilityState.available());
      } else {
        debugPrint(
          'MapAvailabilityCubit: Google Maps unavailable - ${availability.reason}',
        );
        emit(
          MapAvailabilityState.unavailable(
            reason: availability.reason ?? MapAvailabilityReason.unknown,
          ),
        );
      }
    } catch (error, stackTrace) {
      debugPrint(
        'MapAvailabilityCubit: failed to check availability - $error',
      );
      debugPrint('MapAvailabilityCubit: $stackTrace');
      emit(
        const MapAvailabilityState.unavailable(
          reason: MapAvailabilityReason.platformError,
        ),
      );
    }
  }
}
