import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/providers/screen_awake_service_provider.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_phase.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncWakeLockForCurrentState();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setWakeLock(enabled: false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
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
    ref.listen<Trip?>(
      driverActiveTripControllerProvider.select((state) => state.trip),
      (
        previous,
        next,
      ) {
        final previousShouldEnable = _shouldEnableWakeLockForTrip(previous);
        final nextShouldEnable = _shouldEnableWakeLockForTrip(next);
        if (previousShouldEnable == nextShouldEnable) {
          return;
        }
        developer.log(
          'Atualização de wakelock no ecrã da viagem ativa '
          '(trip=${next?.id}, phase=${_resolveTripPhase(next)?.name ?? 'none'}, '
          'enabled=$nextShouldEnable).',
          name: 'DriverActiveTripWakeLockBinder',
        );
        _setWakeLock(enabled: nextShouldEnable);
      },
    );
    return widget.child;
  }

  void _syncWakeLockForCurrentState() {
    final trip = ref.read(driverActiveTripControllerProvider).trip;
    _setWakeLock(enabled: _shouldEnableWakeLockForTrip(trip));
  }

  TripPhase? _resolveTripPhase(Trip? trip) {
    if (trip == null) {
      return null;
    }
    final phase = ref.read(deriveTripPhaseProvider)(trip);
    return phase;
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
    unawaited(ref.read(screenAwakeServiceProvider).setEnabled(enabled));
  }
}
