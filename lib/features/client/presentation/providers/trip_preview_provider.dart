import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pricing/application/providers/pricing_domain_providers.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/entities/trip_price_breakdown.dart';
import '../../../pricing/domain/usecases/estimate_trip_price_breakdown.dart';
import '../../../pricing/domain/usecases/get_current_tariff.dart';
import '../../../pricing/domain/usecases/resolve_tariff_multiplier.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/geo_bounds.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_point.dart';
import '../../../trips/domain/usecases/calculate_points_bounds.dart';
import '../../../trips/domain/usecases/calculate_route_bounds.dart';
import '../../../trips/domain/usecases/get_trip_route.dart';
import '../../domain/entities/trip_draft.dart';
import 'trip_draft_provider.dart';

typedef TripPreviewNow = DateTime Function();
typedef TripPreviewScheduleTimer =
    Timer Function(
      Duration duration,
      void Function() callback,
    );

class TripPreviewState {
  static const Object _unset = Object();

  final bool isLoading;
  final String? errorMessage;
  final TripRouteEstimate? route;
  final GeoBounds? routeBounds;
  final Tariff? tariff;
  final int? estimatedTotalMinor;
  final DateTime? pricingReferenceAt;
  final TariffMultiplierSelection? multiplierSelection;
  final TripPriceBreakdown? priceBreakdown;
  final bool isStale;

  const TripPreviewState({
    this.isLoading = false,
    this.errorMessage,
    this.route,
    this.routeBounds,
    this.tariff,
    this.estimatedTotalMinor,
    this.pricingReferenceAt,
    this.multiplierSelection,
    this.priceBreakdown,
    this.isStale = false,
  });

  TripPreviewState copyWith({
    bool? isLoading,
    Object? errorMessage = _unset,
    Object? route = _unset,
    Object? routeBounds = _unset,
    Object? tariff = _unset,
    Object? estimatedTotalMinor = _unset,
    Object? pricingReferenceAt = _unset,
    Object? multiplierSelection = _unset,
    Object? priceBreakdown = _unset,
    bool? isStale,
  }) {
    return TripPreviewState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
      route: identical(route, _unset)
          ? this.route
          : route as TripRouteEstimate?,
      routeBounds: identical(routeBounds, _unset)
          ? this.routeBounds
          : routeBounds as GeoBounds?,
      tariff: identical(tariff, _unset) ? this.tariff : tariff as Tariff?,
      estimatedTotalMinor: identical(estimatedTotalMinor, _unset)
          ? this.estimatedTotalMinor
          : estimatedTotalMinor as int?,
      pricingReferenceAt: identical(pricingReferenceAt, _unset)
          ? this.pricingReferenceAt
          : pricingReferenceAt as DateTime?,
      multiplierSelection: identical(multiplierSelection, _unset)
          ? this.multiplierSelection
          : multiplierSelection as TariffMultiplierSelection?,
      priceBreakdown: identical(priceBreakdown, _unset)
          ? this.priceBreakdown
          : priceBreakdown as TripPriceBreakdown?,
      isStale: isStale ?? this.isStale,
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
    required EstimateTripPriceBreakdown estimateTripPriceBreakdown,
    required ResolveTariffMultiplier resolveTariffMultiplier,
    required CalculateRouteBounds calculateRouteBounds,
    required CalculatePointsBounds calculatePointsBounds,
    required TripDraft? draft,
    TripPreviewNow? now,
    TripPreviewScheduleTimer? scheduleTimer,
  }) : _isConfigured = true,
       _now = now ?? DateTime.now,
       _scheduleTimer = scheduleTimer ?? _defaultScheduleTimer,
       super(const TripPreviewState()) {
    _getTripRoute = getTripRoute;
    _getCurrentTariff = getCurrentTariff;
    _estimateTripPriceBreakdown = estimateTripPriceBreakdown;
    _resolveTariffMultiplier = resolveTariffMultiplier;
    _calculateRouteBounds = calculateRouteBounds;
    _calculatePointsBounds = calculatePointsBounds;
    unawaited(loadPreview(draft));
  }

  TripPreviewController._unconfigured()
    : _isConfigured = false,
      _now = DateTime.now,
      _scheduleTimer = _defaultScheduleTimer,
      super(
        const TripPreviewState(
          isLoading: false,
          errorMessage: 'Pré-visualização indisponível. Tenta novamente.',
        ),
      );

  static const Duration staleThreshold = Duration(seconds: 120);

  final bool _isConfigured;
  final TripPreviewNow _now;
  final TripPreviewScheduleTimer _scheduleTimer;
  late final GetTripRoute _getTripRoute;
  late final GetCurrentTariff _getCurrentTariff;
  late final EstimateTripPriceBreakdown _estimateTripPriceBreakdown;
  late final ResolveTariffMultiplier _resolveTariffMultiplier;
  late final CalculateRouteBounds _calculateRouteBounds;
  late final CalculatePointsBounds _calculatePointsBounds;
  Timer? _staleTimer;

  Future<void> recalculate(TripDraft? draft) async {
    developer.log(
      'Recalcular pré-visualização manualmente.',
      name: 'TripPreviewController',
    );
    await loadPreview(draft);
  }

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
      _staleTimer?.cancel();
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
        pricingReferenceAt: null,
        multiplierSelection: null,
        priceBreakdown: null,
        isStale: false,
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
      final referenceAt = _now();
      final multiplierSelection = _resolveTariffMultiplier(
        rules: tariff.multiplierRules,
        tripStart: referenceAt,
        transportTypeId: draft.transportType!.id,
        transportMultiplier: draft.transportType!.multiplier,
      );
      final distanceMeters = (route.distanceKm * 1000).round();
      final priceBreakdown = _estimateTripPriceBreakdown(
        tariff: tariff,
        distanceMeters: distanceMeters,
        durationMinutes: route.durationMinutes,
        distanceKm: route.distanceKm,
        multiplierSelection: multiplierSelection,
      );

      state = state.copyWith(
        isLoading: false,
        route: route,
        routeBounds: routeBounds,
        tariff: tariff,
        estimatedTotalMinor: priceBreakdown.totalMinor,
        pricingReferenceAt: referenceAt,
        multiplierSelection: multiplierSelection,
        priceBreakdown: priceBreakdown,
        isStale: false,
      );
      _scheduleStaleMark(referenceAt);
      developer.log(
        'Pré-visualização pronta '
        '(distKm=${route.distanceKm.toStringAsFixed(2)}, '
        'durMin=${route.durationMinutes}, '
        'multiplierId=${multiplierSelection.id}, '
        'timeRange=${multiplierSelection.timeRangeRuleId ?? 'none'}, '
        'holiday=${multiplierSelection.holidayRuleId ?? 'none'}, '
        'multiplier=${multiplierSelection.multiplier.toStringAsFixed(6)}, '
        'subtotalMinor=${priceBreakdown.subtotalMinor}, '
        'totalMinor=${priceBreakdown.totalMinor}, '
        'referenceAt=${referenceAt.toIso8601String()}, '
        'evaluationTimeZone=${multiplierSelection.evaluationTimeZone}).',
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

  @override
  void dispose() {
    _staleTimer?.cancel();
    super.dispose();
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

  void _scheduleStaleMark(DateTime referenceAt) {
    _staleTimer?.cancel();
    final elapsed = _now().difference(referenceAt);
    final delay = staleThreshold - elapsed;
    if (delay <= Duration.zero) {
      _markStale(referenceAt);
      return;
    }
    _staleTimer = _scheduleTimer(delay, () => _markStale(referenceAt));
  }

  void _markStale(DateTime referenceAt) {
    if (state.pricingReferenceAt != referenceAt || state.route == null) {
      return;
    }
    if (_now().difference(referenceAt) < staleThreshold) {
      return;
    }
    if (state.isStale) {
      return;
    }
    state = state.copyWith(isStale: true);
    developer.log(
      'Estimativa marcada como desatualizada '
      '(referenceAt=${referenceAt.toIso8601String()}).',
      name: 'TripPreviewController',
    );
  }

  static Timer _defaultScheduleTimer(
    Duration duration,
    void Function() callback,
  ) {
    return Timer(duration, callback);
  }
}

final tripPreviewProvider =
    StateNotifierProvider.autoDispose<TripPreviewController, TripPreviewState>(
      (ref) {
        final draft = ref.watch(tripDraftProvider);
        final controller = TripPreviewController.configured(
          getTripRoute: ref.watch(getTripRouteProvider),
          getCurrentTariff: ref.watch(getCurrentTariffProvider),
          estimateTripPriceBreakdown: ref.watch(
            estimateTripPriceBreakdownProvider,
          ),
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
      },
    );
