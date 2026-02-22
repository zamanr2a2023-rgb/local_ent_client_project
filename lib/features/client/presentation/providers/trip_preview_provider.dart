import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/application/providers/pricing_domain_providers.dart';
import '../../../pricing/domain/usecases/estimate_trip_price.dart';
import '../../../pricing/domain/usecases/get_current_tariff.dart';
import '../../../pricing/domain/usecases/resolve_tariff_multiplier.dart';
import '../../../trips/domain/entities/geo_bounds.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_point.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/calculate_points_bounds.dart';
import '../../../trips/domain/usecases/calculate_route_bounds.dart';
import '../../../trips/domain/usecases/get_trip_route.dart';
import '../../domain/entities/trip_draft.dart';
import 'trip_draft_provider.dart';

class TripPreviewState {
  final bool isLoading;
  final String? errorMessage;
  final TripRouteEstimate? route;
  final GeoBounds? routeBounds;
  final Tariff? tariff;
  final int? estimatedTotalMinor;

  const TripPreviewState({
    this.isLoading = false,
    this.errorMessage,
    this.route,
    this.routeBounds,
    this.tariff,
    this.estimatedTotalMinor,
  });

  TripPreviewState copyWith({
    bool? isLoading,
    String? errorMessage,
    TripRouteEstimate? route,
    GeoBounds? routeBounds,
    Tariff? tariff,
    int? estimatedTotalMinor,
  }) {
    return TripPreviewState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      route: route ?? this.route,
      routeBounds: routeBounds ?? this.routeBounds,
      tariff: tariff ?? this.tariff,
      estimatedTotalMinor: estimatedTotalMinor ?? this.estimatedTotalMinor,
    );
  }
}

class TripPreviewController extends StateNotifier<TripPreviewState> {
  factory TripPreviewController() {
    developer.log(
      'TripPreviewController criado sem dependências.',
      name: 'TripPreviewController',
    );
    return TripPreviewController._unconfigured();
  }

  TripPreviewController.configured({
    required GetTripRoute getTripRoute,
    required GetCurrentTariff getCurrentTariff,
    required EstimateTripPrice estimateTripPrice,
    required ResolveTariffMultiplier resolveTariffMultiplier,
    required CalculateRouteBounds calculateRouteBounds,
    required CalculatePointsBounds calculatePointsBounds,
    required TripDraft? draft,
  }) : _isConfigured = true,
       super(const TripPreviewState()) {
    _getTripRoute = getTripRoute;
    _getCurrentTariff = getCurrentTariff;
    _estimateTripPrice = estimateTripPrice;
    _resolveTariffMultiplier = resolveTariffMultiplier;
    _calculateRouteBounds = calculateRouteBounds;
    _calculatePointsBounds = calculatePointsBounds;
    unawaited(loadPreview(draft));
  }

  TripPreviewController._unconfigured()
    : _isConfigured = false,
      super(
        const TripPreviewState(
          isLoading: false,
          errorMessage: 'Pré-visualização indisponível. Tenta novamente.',
        ),
      );

  final bool _isConfigured;
  late final GetTripRoute _getTripRoute;
  late final GetCurrentTariff _getCurrentTariff;
  late final EstimateTripPrice _estimateTripPrice;
  late final ResolveTariffMultiplier _resolveTariffMultiplier;
  late final CalculateRouteBounds _calculateRouteBounds;
  late final CalculatePointsBounds _calculatePointsBounds;

  Future<void> loadPreview(TripDraft? draft) async {
    if (!_isConfigured) {
      developer.log(
        'TripPreviewController sem dependências, a ignorar pedido.',
        name: 'TripPreviewController',
      );
      return;
    }
    if (draft == null ||
        draft.pickupLatitude == null ||
        draft.pickupLongitude == null ||
        draft.transportType == null) {
      developer.log(
        'Dados incompletos para a pré-visualização da viagem.',
        name: 'TripPreviewController',
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Confirma a recolha e o tipo de transporte para continuar.',
        route: null,
        routeBounds: null,
        tariff: null,
        estimatedTotalMinor: null,
      );
      return;
    }
    if (!_isInForeground()) {
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    developer.log(
      'A carregar pré-visualização da viagem.',
      name: 'TripPreviewController',
    );
    try {
      final route = await _getTripRoute(
        origin: TripRoutePoint(
          latitude: draft.pickupLatitude!,
          longitude: draft.pickupLongitude!,
        ),
        destination: TripRoutePoint(
          latitude: draft.destinationLatitude,
          longitude: draft.destinationLongitude,
        ),
      );
      final routeBounds = _resolveRouteBounds(route, draft);
      final tariff = await _getCurrentTariff();
      final multiplierSelection = _resolveTariffMultiplier(
        rules: tariff.multiplierRules,
        tripStart: DateTime.now(),
        transportMultiplier: draft.transportType!.multiplier,
      );
      final distanceMeters = (route.distanceKm * 1000).round();
      final estimatedTotalMinor = _estimateTripPrice(
        tariff: tariff,
        distanceMeters: distanceMeters,
        durationMinutes: route.durationMinutes,
        multiplierSelection: multiplierSelection,
      );
      state = state.copyWith(
        isLoading: false,
        route: route,
        routeBounds: routeBounds,
        tariff: tariff,
        estimatedTotalMinor: estimatedTotalMinor,
      );
      developer.log(
        'Pré-visualização da viagem pronta.',
        name: 'TripPreviewController',
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar pré-visualização: $error',
        name: 'TripPreviewController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível calcular a viagem. Tenta novamente.',
        routeBounds: null,
      );
    }
  }

  bool _isInForeground() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  GeoBounds _resolveRouteBounds(
    TripRouteEstimate route,
    TripDraft draft,
  ) {
    if (route.polylinePoints.isNotEmpty) {
      return _calculateRouteBounds(route);
    }
    developer.log(
      'Rota sem polilinha, a ajustar limites com recolha e destino.',
      name: 'TripPreviewController',
    );
    return _calculatePointsBounds(
      [
        TripRoutePoint(
          latitude: draft.pickupLatitude!,
          longitude: draft.pickupLongitude!,
        ),
        TripRoutePoint(
          latitude: draft.destinationLatitude,
          longitude: draft.destinationLongitude,
        ),
      ],
    );
  }
}

final tripPreviewProvider =
    StateNotifierProvider.autoDispose<TripPreviewController, TripPreviewState>((
      ref,
    ) {
      final draft = ref.watch(tripDraftProvider);
      final controller = TripPreviewController.configured(
        getTripRoute: ref.watch(getTripRouteProvider),
        getCurrentTariff: ref.watch(getCurrentTariffProvider),
        estimateTripPrice: ref.watch(estimateTripPriceProvider),
        resolveTariffMultiplier: ref.watch(resolveTariffMultiplierProvider),
        calculateRouteBounds: ref.watch(calculateRouteBoundsProvider),
        calculatePointsBounds: ref.watch(calculatePointsBoundsProvider),
        draft: draft,
      );
      ref.listen<TripDraft?>(tripDraftProvider, (previous, next) {
        if (previous != next) {
          unawaited(controller.loadPreview(next));
        }
      });
      return controller;
    });
