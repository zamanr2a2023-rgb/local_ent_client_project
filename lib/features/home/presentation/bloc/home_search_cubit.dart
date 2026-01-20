import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../location/domain/entities/place_search_result.dart';
import '../../../location/domain/usecases/get_place_name.dart';
import '../../../location/domain/usecases/search_places.dart';
import '../../../trips/domain/entities/geo_point.dart';

class HomeSearchState {
  const HomeSearchState({
    this.pickupQuery = '',
    this.destinationQuery = '',
    this.pickupSuggestions = const [],
    this.destinationSuggestions = const [],
    this.isPickupSuggestionsLoading = false,
    this.isDestinationSuggestionsLoading = false,
  });

  final String pickupQuery;
  final String destinationQuery;
  final List<PlaceSearchResult> pickupSuggestions;
  final List<PlaceSearchResult> destinationSuggestions;
  final bool isPickupSuggestionsLoading;
  final bool isDestinationSuggestionsLoading;

  HomeSearchState copyWith({
    String? pickupQuery,
    String? destinationQuery,
    List<PlaceSearchResult>? pickupSuggestions,
    List<PlaceSearchResult>? destinationSuggestions,
    bool? isPickupSuggestionsLoading,
    bool? isDestinationSuggestionsLoading,
  }) {
    return HomeSearchState(
      pickupQuery: pickupQuery ?? this.pickupQuery,
      destinationQuery: destinationQuery ?? this.destinationQuery,
      pickupSuggestions: pickupSuggestions ?? this.pickupSuggestions,
      destinationSuggestions:
          destinationSuggestions ?? this.destinationSuggestions,
      isPickupSuggestionsLoading:
          isPickupSuggestionsLoading ?? this.isPickupSuggestionsLoading,
      isDestinationSuggestionsLoading:
          isDestinationSuggestionsLoading ??
          this.isDestinationSuggestionsLoading,
    );
  }
}

class HomeSearchCubit extends Cubit<HomeSearchState> {
  HomeSearchCubit({
    required SearchPlacesUseCase searchPlacesUseCase,
    required GetPlaceNameUseCase getPlaceNameUseCase,
  }) : _searchPlacesUseCase = searchPlacesUseCase,
       _getPlaceNameUseCase = getPlaceNameUseCase,
        super(const HomeSearchState());

  static const Duration _debounceDuration = Duration(milliseconds: 200);
  static const Duration _reverseGeocodeDebounce = Duration(milliseconds: 250);

  final SearchPlacesUseCase _searchPlacesUseCase;
  final GetPlaceNameUseCase _getPlaceNameUseCase;
  Timer? _pickupDebounce;
  Timer? _destinationDebounce;
  Timer? _pickupReverseGeocodeDebounce;
  Timer? _destinationReverseGeocodeDebounce;
  GeoPoint? _pendingPickupPoint;
  GeoPoint? _lastResolvedPickupPoint;
  GeoPoint? _pendingDestinationPoint;
  GeoPoint? _lastResolvedDestinationPoint;
  int _pickupSearchSequence = 0;
  int _destinationSearchSequence = 0;
  int _pickupReverseGeocodeSequence = 0;
  int _destinationReverseGeocodeSequence = 0;

  void updatePickupQuery({required String query, required String locale}) {
    final trimmed = query.trim();
    final sequence = ++_pickupSearchSequence;
    _pickupDebounce?.cancel();
    emit(
      state.copyWith(
        pickupQuery: query,
        isPickupSuggestionsLoading: trimmed.isNotEmpty,
        pickupSuggestions: const [],
      ),
    );

    if (trimmed.isEmpty) {
      emit(
        state.copyWith(
          pickupSuggestions: const [],
          isPickupSuggestionsLoading: false,
        ),
      );
      return;
    }

    _pickupDebounce = Timer(_debounceDuration, () async {
      await _searchSuggestions(
        query: trimmed,
        locale: locale,
        isPickup: true,
        sequence: sequence,
      );
    });
  }

  void updateDestinationQuery({required String query, required String locale}) {
    final trimmed = query.trim();
    final sequence = ++_destinationSearchSequence;
    _destinationDebounce?.cancel();
    emit(
      state.copyWith(
        destinationQuery: query,
        isDestinationSuggestionsLoading: trimmed.isNotEmpty,
        destinationSuggestions: const [],
      ),
    );

    if (trimmed.isEmpty) {
      emit(
        state.copyWith(
          destinationSuggestions: const [],
          isDestinationSuggestionsLoading: false,
        ),
      );
      return;
    }

    _destinationDebounce = Timer(_debounceDuration, () async {
      await _searchSuggestions(
        query: trimmed,
        locale: locale,
        isPickup: false,
        sequence: sequence,
      );
    });
  }

  void applyPickupSelection(PlaceSearchResult suggestion) {
    emit(
      state.copyWith(
        pickupQuery: suggestion.label,
        pickupSuggestions: const [],
        isPickupSuggestionsLoading: false,
      ),
    );
  }

  void applyDestinationSelection(PlaceSearchResult suggestion) {
    emit(
      state.copyWith(
        destinationQuery: suggestion.label,
        destinationSuggestions: const [],
        isDestinationSuggestionsLoading: false,
      ),
    );
  }

  void setPickupQuery(String query) {
    emit(
      state.copyWith(
        pickupQuery: query,
        pickupSuggestions: const [],
        isPickupSuggestionsLoading: false,
      ),
    );
  }

  void setDestinationQuery(String query) {
    emit(
      state.copyWith(
        destinationQuery: query,
        destinationSuggestions: const [],
        isDestinationSuggestionsLoading: false,
      ),
    );
  }

  void resolvePickupLabelFromPoint({
    required GeoPoint point,
    required String locale,
    void Function(String?)? onResolved,
  }) {
    log(
      'HomeSearchCubit: scheduling pickup reverse geocode '
      'lat=${point.latitude} lng=${point.longitude} locale=$locale.',
      name: 'HomeSearchCubit',
    );
    _pendingPickupPoint = point;
    final sequence = ++_pickupReverseGeocodeSequence;
    _pickupReverseGeocodeDebounce?.cancel();
    emit(
      state.copyWith(
        pickupQuery: '',
        pickupSuggestions: const [],
        isPickupSuggestionsLoading: false,
      ),
    );

    _pickupReverseGeocodeDebounce = Timer(_reverseGeocodeDebounce, () async {
      final pendingPoint = _pendingPickupPoint;
      if (pendingPoint == null) {
        return;
      }
      if (sequence != _pickupReverseGeocodeSequence) {
        log(
          'HomeSearchCubit: dropping stale pickup debounce sequence=$sequence current=$_pickupReverseGeocodeSequence.',
          name: 'HomeSearchCubit',
        );
        return;
      }
      if (_isSamePoint(_lastResolvedPickupPoint, pendingPoint) &&
          state.pickupQuery.isNotEmpty) {
        return;
      }
      try {
        log(
          'HomeSearchCubit: pickup reverse geocode debounce fired '
          'sequence=$sequence lat=${pendingPoint.latitude} lng=${pendingPoint.longitude}.',
          name: 'HomeSearchCubit',
        );
        log(
          'HomeSearchCubit: resolving pickup label '
          'lat=${pendingPoint.latitude} lng=${pendingPoint.longitude}.',
          name: 'HomeSearchCubit',
        );
        final label = await _getPlaceNameUseCase.execute(
          latitude: pendingPoint.latitude,
          longitude: pendingPoint.longitude,
          locale: locale,
        );
        if (sequence != _pickupReverseGeocodeSequence) {
          log(
            'HomeSearchCubit: dropping stale pickup geocode response '
            'sequence=$sequence current=$_pickupReverseGeocodeSequence.',
            name: 'HomeSearchCubit',
          );
          return;
        }
        final resolvedLabel = label?.trim() ?? '';
        log(
          'HomeSearchCubit: pickup reverse geocode result '
          'sequence=$sequence label="$resolvedLabel".',
          name: 'HomeSearchCubit',
        );
        if (resolvedLabel.isEmpty) {
          log(
            'HomeSearchCubit: pickup label unavailable for '
            'lat=${pendingPoint.latitude} lng=${pendingPoint.longitude}.',
            name: 'HomeSearchCubit',
          );
          emit(state.copyWith(pickupQuery: ''));
          onResolved?.call('');
          return;
        }
        emit(state.copyWith(pickupQuery: resolvedLabel));
        _lastResolvedPickupPoint = pendingPoint;
        onResolved?.call(resolvedLabel);
        log(
          'HomeSearchCubit: pickup label resolved "$resolvedLabel".',
          name: 'HomeSearchCubit',
        );
      } catch (error, stackTrace) {
        log(
          'HomeSearchCubit: pickup label resolution failed.',
          name: 'HomeSearchCubit',
          error: error,
          stackTrace: stackTrace,
        );
        emit(state.copyWith(pickupQuery: ''));
        onResolved?.call('');
      }
    });
  }

  void resolveDestinationLabelFromPoint({
    required GeoPoint point,
    required String locale,
    void Function(String?)? onResolved,
  }) {
    log(
      'HomeSearchCubit: scheduling destination reverse geocode '
      'lat=${point.latitude} lng=${point.longitude} locale=$locale.',
      name: 'HomeSearchCubit',
    );
    _pendingDestinationPoint = point;
    final sequence = ++_destinationReverseGeocodeSequence;
    _destinationReverseGeocodeDebounce?.cancel();
    emit(
      state.copyWith(
        destinationQuery: '',
        destinationSuggestions: const [],
        isDestinationSuggestionsLoading: false,
      ),
    );

    _destinationReverseGeocodeDebounce = Timer(
      _reverseGeocodeDebounce,
      () async {
        final pendingPoint = _pendingDestinationPoint;
        if (pendingPoint == null) {
          return;
        }
        if (sequence != _destinationReverseGeocodeSequence) {
          log(
            'HomeSearchCubit: dropping stale destination debounce '
            'sequence=$sequence current=$_destinationReverseGeocodeSequence.',
            name: 'HomeSearchCubit',
          );
          return;
        }
        if (_isSamePoint(_lastResolvedDestinationPoint, pendingPoint) &&
            state.destinationQuery.isNotEmpty) {
          return;
        }
        try {
          log(
            'HomeSearchCubit: destination reverse geocode debounce fired '
            'sequence=$sequence lat=${pendingPoint.latitude} lng=${pendingPoint.longitude}.',
            name: 'HomeSearchCubit',
          );
          log(
            'HomeSearchCubit: resolving destination label '
            'lat=${pendingPoint.latitude} lng=${pendingPoint.longitude}.',
            name: 'HomeSearchCubit',
          );
          final label = await _getPlaceNameUseCase.execute(
            latitude: pendingPoint.latitude,
            longitude: pendingPoint.longitude,
            locale: locale,
          );
          if (sequence != _destinationReverseGeocodeSequence) {
            log(
              'HomeSearchCubit: dropping stale destination geocode response '
              'sequence=$sequence current=$_destinationReverseGeocodeSequence.',
              name: 'HomeSearchCubit',
            );
            return;
          }
          final resolvedLabel = label?.trim() ?? '';
          log(
            'HomeSearchCubit: destination reverse geocode result '
            'sequence=$sequence label="$resolvedLabel".',
            name: 'HomeSearchCubit',
          );
          if (resolvedLabel.isEmpty) {
            log(
              'HomeSearchCubit: destination label unavailable for '
              'lat=${pendingPoint.latitude} lng=${pendingPoint.longitude}.',
              name: 'HomeSearchCubit',
            );
            emit(state.copyWith(destinationQuery: ''));
            onResolved?.call('');
            return;
          }
          emit(state.copyWith(destinationQuery: resolvedLabel));
          _lastResolvedDestinationPoint = pendingPoint;
          onResolved?.call(resolvedLabel);
          log(
            'HomeSearchCubit: destination label resolved "$resolvedLabel".',
            name: 'HomeSearchCubit',
          );
        } catch (error, stackTrace) {
          log(
            'HomeSearchCubit: destination label resolution failed.',
            name: 'HomeSearchCubit',
            error: error,
            stackTrace: stackTrace,
          );
          emit(state.copyWith(destinationQuery: ''));
          onResolved?.call('');
        }
      },
    );
  }

  bool _isSamePoint(GeoPoint? first, GeoPoint? second) {
    if (first == null || second == null) {
      return false;
    }
    return first.latitude == second.latitude &&
        first.longitude == second.longitude;
  }

  Future<void> _searchSuggestions({
    required String query,
    required String locale,
    required bool isPickup,
    required int sequence,
  }) async {
    try {
      log(
        'HomeSearchCubit: searching ${isPickup ? 'pickup' : 'destination'} '
        'query="$query".',
        name: 'HomeSearchCubit',
      );
      final results = await _searchPlacesUseCase.execute(
        query: query,
        locale: locale,
      );
      final currentSequence =
          isPickup ? _pickupSearchSequence : _destinationSearchSequence;
      if (sequence != currentSequence) {
        log(
          'HomeSearchCubit: dropping stale '
          '${isPickup ? 'pickup' : 'destination'} search response '
          'sequence=$sequence current=$currentSequence.',
          name: 'HomeSearchCubit',
        );
        return;
      }
      emit(
        state.copyWith(
          pickupSuggestions: isPickup ? results : state.pickupSuggestions,
          destinationSuggestions:
              isPickup ? state.destinationSuggestions : results,
          isPickupSuggestionsLoading:
              isPickup ? false : state.isPickupSuggestionsLoading,
          isDestinationSuggestionsLoading:
              isPickup ? state.isDestinationSuggestionsLoading : false,
        ),
      );
      log(
        'HomeSearchCubit: ${isPickup ? 'pickup' : 'destination'} suggestions '
        'count=${results.length}.',
        name: 'HomeSearchCubit',
      );
    } catch (error, stackTrace) {
      log(
        'HomeSearchCubit: search failed.',
        name: 'HomeSearchCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          isPickupSuggestionsLoading:
              isPickup ? false : state.isPickupSuggestionsLoading,
          isDestinationSuggestionsLoading:
              isPickup ? state.isDestinationSuggestionsLoading : false,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _pickupDebounce?.cancel();
    _destinationDebounce?.cancel();
    _pickupReverseGeocodeDebounce?.cancel();
    _destinationReverseGeocodeDebounce?.cancel();
    return super.close();
  }
}
