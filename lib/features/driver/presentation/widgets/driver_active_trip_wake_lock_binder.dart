import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/screen_awake_service.dart';
import '../../../../core/services/providers/screen_awake_service_provider.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_phase.dart';
import '../../../trips/domain/usecases/derive_trip_phase.dart';
import '../providers/driver_active_trip_controller.dart';

class DriverActiveTripWakeLockBinder extends ConsumerStatefulWidget {
  const DriverActiveTripWakeLockBinder({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  ConsumerState<DriverActiveTripWakeLockBinder> createState() =>
      _DriverActiveTripWakeLockBinderState();
}

class _DriverActiveTripWakeLockBinderState
    extends ConsumerState<DriverActiveTripWakeLockBinder>
    with WidgetsBindingObserver {
  late final ScreenAwakeService _screenAwakeService;
  late final DeriveTripPhase _deriveTripPhase;
  Trip? _latestTrip;
  bool? _lastWakeLockEnabled;

  @override
  void initState() {
    super.initState();
    _screenAwakeService = ref.read(screenAwakeServiceProvider);
    _deriveTripPhase = ref.read(deriveTripPhaseProvider);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _syncWakeLockForCurrentState();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_screenAwakeService.setEnabled(false));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) {
      return;
    }
    if (state == AppLifecycleState.resumed) {
      developer.log(
        'App resumed. A reaplicar wakelock da viagem ativa do motorista.',
        name: 'DriverActiveTripWakeLockBinder',
      );
      _syncWakeLockForCurrentState();
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      developer.log(
        'App em background. A desativar wakelock da viagem ativa do motorista.',
        name: 'DriverActiveTripWakeLockBinder',
      );
      _setWakeLock(enabled: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(
      driverActiveTripControllerProvider.select((state) => state.trip),
    );
    _latestTrip = trip;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _applyWakeLockForTrip(trip);
    });
    return widget.child;
  }

  void _syncWakeLockForCurrentState() {
    if (!mounted) {
      return;
    }
    _applyWakeLockForTrip(_latestTrip);
  }

  TripPhase? _resolveTripPhase(Trip? trip) {
    if (trip == null) {
      return null;
    }
    return _deriveTripPhase(trip);
  }

  bool _shouldKeepScreenAwake(Trip? trip) {
    final phase = _resolveTripPhase(trip);
    return phase == TripPhase.inProgress ||
        phase == TripPhase.postTripPendingPayment;
  }

  bool _shouldEnableWakeLockForTrip(Trip? trip) {
    return _isWakeLockLifecycleEligible() && _shouldKeepScreenAwake(trip);
  }

  bool _isWakeLockLifecycleEligible() {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    return lifecycleState != AppLifecycleState.paused &&
        lifecycleState != AppLifecycleState.hidden &&
        lifecycleState != AppLifecycleState.detached;
  }

  void _setWakeLock({required bool enabled}) {
    if (!mounted) {
      return;
    }
    unawaited(_screenAwakeService.setEnabled(enabled));
  }

  void _applyWakeLockForTrip(Trip? trip) {
    final shouldEnable = _shouldEnableWakeLockForTrip(trip);
    if (_lastWakeLockEnabled == shouldEnable) {
      return;
    }
    _lastWakeLockEnabled = shouldEnable;
    developer.log(
      'Atualização de wakelock no ecrã da viagem ativa '
      '(trip=${trip?.id}, phase=${_resolveTripPhase(trip)?.name ?? 'none'}, '
      'enabled=$shouldEnable).',
      name: 'DriverActiveTripWakeLockBinder',
    );
    _setWakeLock(enabled: shouldEnable);
  }
}
