import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_phase.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/derive_trip_phase.dart';
import '../../../trips/domain/usecases/watch_active_trip_for_client.dart';
import '../../../trips/domain/usecases/watch_trip_by_id.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../../../trips/presentation/providers/trip_completion_handoff_provider.dart';

class ClientActiveTripController extends StateNotifier<AsyncValue<Trip?>>
    with WidgetsBindingObserver {
  ClientActiveTripController({
    required WatchActiveTripForClient watchActiveTripForClient,
    required WatchTripById watchTripById,
    required GetCurrentUserId getCurrentUserId,
    required CurrentTripController Function() getCurrentTripController,
    required DeriveTripPhase deriveTripPhase,
    required void Function(Trip trip, {required String source})
    preserveCompletionHandoff,
  }) : _watchActiveTripForClient = watchActiveTripForClient,
       _watchTripById = watchTripById,
       _getCurrentUserId = getCurrentUserId,
       _getCurrentTripController = getCurrentTripController,
       _deriveTripPhase = deriveTripPhase,
       _preserveCompletionHandoff = preserveCompletionHandoff,
       super(const AsyncValue.loading()) {
    WidgetsBinding.instance.addObserver(this);
    _subscribe();
  }

  final WatchActiveTripForClient _watchActiveTripForClient;
  final WatchTripById _watchTripById;
  final GetCurrentUserId _getCurrentUserId;
  final CurrentTripController Function() _getCurrentTripController;
  final DeriveTripPhase _deriveTripPhase;
  final void Function(Trip trip, {required String source})
  _preserveCompletionHandoff;

  StreamSubscription<Trip?>? _activeTripDiscoverySubscription;
  StreamSubscription<Trip?>? _tripDetailsSubscription;
  Timer? _tripDetailsWatchdogTimer;
  String? _watchedTripId;
  DateTime? _lastTripDetailsEventAt;
  static const Duration _tripDetailsWatchdogInterval = Duration(seconds: 20);
  static const Duration _tripDetailsStaleThreshold = Duration(seconds: 35);

  void _subscribe() {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Sem clientId para observar viagem ativa.',
        name: 'ClientActiveTripController',
      );
      _stopActiveTripDiscovery();
      _clearTripDetailsSubscription(clearWatchedTripId: true);
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    developer.log(
      'A iniciar observação de viagem ativa do cliente $clientId.',
      name: 'ClientActiveTripController',
    );
    _startActiveTripDiscovery(clientId);
    final knownTripId = _getKnownTripId();
    if (knownTripId != null) {
      developer.log(
        'Viagem conhecida $knownTripId. A ligar ao documento e manter '
        'discovery ativa para recuperação automática.',
        name: 'ClientActiveTripController',
        level: 1000,
      );
      _ensureTripDetailsSubscription(knownTripId);
      return;
    }
  }

  String? _getKnownTripId() {
    return _watchedTripId ??
        state.valueOrNull?.id ??
        _getCurrentTripController().state?.id;
  }

  void _startActiveTripDiscovery(String clientId) {
    _activeTripDiscoverySubscription?.cancel();
    _activeTripDiscoverySubscription = _watchActiveTripForClient(clientId)
        .listen(
          _handleActiveTripDiscoveryUpdate,
          onError: (Object error, StackTrace stackTrace) {
            _handleActiveTripDiscoveryError(
              error: error,
              stackTrace: stackTrace,
            );
          },
          onDone: _handleActiveTripDiscoveryDone,
        );
  }

  void _handleActiveTripDiscoveryError({
    required Object error,
    required StackTrace stackTrace,
  }) {
    if (!mounted) {
      return;
    }
    if (_isNonRecoverableDiscoveryError(error)) {
      developer.log(
        'CRITICAL: falha não recuperável no stream de discovery da viagem '
        'ativa: $error. A parar re-subscrições automáticas até correção da '
        'query.',
        name: 'ClientActiveTripController',
        stackTrace: stackTrace,
        level: 1000,
      );
      state = AsyncValue.error(error, stackTrace);
      _stopActiveTripDiscovery();
      return;
    }
    developer.log(
      'CRITICAL: falha no stream de discovery da viagem ativa: $error. '
      'A reestabelecer listener.',
      name: 'ClientActiveTripController',
      stackTrace: stackTrace,
      level: 1000,
    );
    state = AsyncValue.error(error, stackTrace);
    _stopActiveTripDiscovery();
    _restartActiveTripDiscovery();
  }

  void _handleActiveTripDiscoveryDone() {
    if (!mounted) {
      return;
    }
    developer.log(
      'CRITICAL: stream de discovery concluído inesperadamente. '
      'A reativar subscrição.',
      name: 'ClientActiveTripController',
      level: 1000,
    );
    _stopActiveTripDiscovery();
    _restartActiveTripDiscovery();
  }

  void _handleActiveTripDiscoveryUpdate(Trip? trip) {
    if (!mounted) {
      return;
    }
    developer.log(
      'Descoberta de viagem ativa do cliente: ${trip?.id ?? 'nenhuma'}.',
      name: 'ClientActiveTripController',
    );
    if (trip == null) {
      if (_tripDetailsSubscription != null) {
        final staleFor = _tripDetailsStreamStaleness();
        if (staleFor >= _tripDetailsStaleThreshold) {
          developer.log(
            'CRITICAL: discovery sem viagem ativa e stream detalhado sem '
            'eventos há ${staleFor.inSeconds}s. '
            'A recuperar listener detalhado.',
            name: 'ClientActiveTripController',
            level: 1000,
          );
          _recoverTripDetailsSubscription(
            reason: 'discovery_without_trip',
            fallbackTripId: _watchedTripId,
          );
          return;
        }
        developer.log(
          'Discovery sem viagem ativa, mas listener detalhado permanece ativo. '
          'A manter estado atual.',
          name: 'ClientActiveTripController',
          level: 1000,
        );
        return;
      }
      _clearTripDetailsSubscription(clearWatchedTripId: true);
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    if (_deriveTripPhase(trip) == TripPhase.finalized) {
      developer.log(
        'Viagem ${trip.id} já não está ativa. Estado: ${trip.state.name}.',
        name: 'ClientActiveTripController',
      );
      _preserveCompletionIfEligible(trip, source: 'discovery_finalized');
      _clearTripDetailsSubscription(clearWatchedTripId: true);
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    _ensureTripDetailsSubscription(trip.id);
    _applyTripSnapshot(trip, source: 'discovery');
  }

  void _ensureTripDetailsSubscription(String tripId) {
    if (_watchedTripId == tripId && _tripDetailsSubscription != null) {
      return;
    }
    _watchedTripId = tripId;
    developer.log(
      'A observar atualizações detalhadas da viagem $tripId.',
      name: 'ClientActiveTripController',
      level: 1000,
    );
    _tripDetailsSubscription?.cancel();
    _tripDetailsSubscription = _watchTripById(tripId).listen(
      _handleTripDetailsUpdate,
      onError: (Object error, StackTrace stackTrace) {
        _handleTripDetailsError(
          tripId: tripId,
          error: error,
          stackTrace: stackTrace,
        );
      },
      onDone: () => _handleTripDetailsDone(tripId),
    );
    _lastTripDetailsEventAt = DateTime.now();
    _startTripDetailsWatchdog();
  }

  void _handleTripDetailsDone(String tripId) {
    if (!mounted || _watchedTripId != tripId) {
      return;
    }
    developer.log(
      'CRITICAL: stream detalhado da viagem $tripId terminou '
      'inesperadamente. A recuperar listener.',
      name: 'ClientActiveTripController',
      level: 1000,
    );
    _recoverTripDetailsSubscription(
      reason: 'details_stream_done',
      fallbackTripId: tripId,
    );
  }

  void _handleTripDetailsError({
    required String tripId,
    required Object error,
    required StackTrace stackTrace,
  }) {
    if (!mounted) {
      return;
    }
    developer.log(
      'CRITICAL: falha ao observar detalhes da viagem $tripId: $error. '
      'A reestabelecer listener detalhado e manter o último estado conhecido.',
      name: 'ClientActiveTripController',
      stackTrace: stackTrace,
      level: 1000,
    );
    state = AsyncValue.error(error, stackTrace);
    _recoverTripDetailsSubscription(
      reason: 'details_stream_error',
      fallbackTripId: tripId,
    );
    _restartActiveTripDiscovery();
  }

  void _recoverTripDetailsSubscription({
    required String reason,
    String? fallbackTripId,
  }) {
    final tripId = _watchedTripId ?? fallbackTripId ?? _getKnownTripId();
    if (tripId == null || tripId.isEmpty) {
      developer.log(
        'Recuperação de detalhes ignorada ($reason): sem tripId conhecido.',
        name: 'ClientActiveTripController',
        level: 1000,
      );
      _clearTripDetailsSubscription(clearWatchedTripId: true);
      return;
    }
    developer.log(
      'A recuperar stream detalhado da viagem $tripId (motivo: $reason).',
      name: 'ClientActiveTripController',
      level: 1000,
    );
    _clearTripDetailsSubscription();
    _ensureTripDetailsSubscription(tripId);
  }

  void _handleTripDetailsUpdate(Trip? trip) {
    if (!mounted) {
      return;
    }
    _lastTripDetailsEventAt = DateTime.now();
    if (trip == null) {
      developer.log(
        'Snapshot detalhado vazio para a viagem. A limpar estado.',
        name: 'ClientActiveTripController',
        level: 1000,
      );
      _clearTripDetailsSubscription(clearWatchedTripId: true);
      _restartActiveTripDiscovery();
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    if (_deriveTripPhase(trip) == TripPhase.finalized) {
      developer.log(
        'Viagem ${trip.id} já não está ativa via detalhes. '
        'Estado: ${trip.state.name}.',
        name: 'ClientActiveTripController',
        level: 1000,
      );
      _preserveCompletionIfEligible(trip, source: 'details_finalized');
      _clearTripDetailsSubscription(clearWatchedTripId: true);
      _restartActiveTripDiscovery();
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    _applyTripSnapshot(trip, source: 'details');
  }

  void _preserveCompletionIfEligible(Trip trip, {required String source}) {
    if (!_shouldOpenCompletion(trip.state)) {
      return;
    }
    _preserveCompletionHandoff(trip, source: source);
  }

  bool _shouldOpenCompletion(TripState state) {
    return state == TripState.completed ||
        state == TripState.chargeApplied ||
        state == TripState.cancelledByClient ||
        state == TripState.cancelledByDriver;
  }

  void _applyTripSnapshot(Trip trip, {required String source}) {
    final currentTrip = _getCurrentTripController().state;
    if (currentTrip != null &&
        _isIncomingSnapshotOlder(incoming: trip, current: currentTrip)) {
      developer.log(
        'Snapshot $source ignorado por regressão temporal para ${trip.id}. '
        'Estado atual=${currentTrip.state.name} '
        '(${_formatTripVersion(currentTrip)}), '
        'recebido=${trip.state.name} (${_formatTripVersion(trip)}).',
        name: 'ClientActiveTripController',
        level: 1000,
      );
      return;
    }
    if (currentTrip?.id != trip.id || currentTrip?.state != trip.state) {
      developer.log(
        'CRITICAL: estado da viagem atualizado via $source '
        '(trip=${trip.id}, estado=${trip.state.name}).',
        name: 'ClientActiveTripController',
        level: 1000,
      );
    }
    _getCurrentTripController().setTrip(trip);
    state = AsyncValue.data(trip);
  }

  bool _isIncomingSnapshotOlder({
    required Trip incoming,
    required Trip current,
  }) {
    if (incoming.id != current.id) {
      return false;
    }
    final incomingVersion = _tripVersion(incoming);
    final currentVersion = _tripVersion(current);
    if (incomingVersion != null && currentVersion != null) {
      if (incomingVersion.isBefore(currentVersion)) {
        return true;
      }
      if (incomingVersion.isAtSameMomentAs(currentVersion)) {
        return _tripStateSequence(incoming.state) <
            _tripStateSequence(current.state);
      }
      return false;
    }
    if (incomingVersion == null && currentVersion != null) {
      return _tripStateSequence(incoming.state) <
          _tripStateSequence(current.state);
    }
    return false;
  }

  DateTime? _tripVersion(Trip trip) {
    return trip.statusEnteredAt ?? trip.timestamps.updatedAt;
  }

  String _formatTripVersion(Trip trip) {
    final version = _tripVersion(trip);
    if (version == null) {
      return 'sem-timestamp';
    }
    return version.toIso8601String();
  }

  int _tripStateSequence(TripState state) {
    switch (state) {
      case TripState.requested:
        return 0;
      case TripState.driverAssignedWaitingAcceptance:
        return 1;
      case TripState.driverDeclined:
        return 2;
      case TripState.driverAccepted:
        return 3;
      case TripState.driverEnRoute:
        return 4;
      case TripState.driverArrived:
        return 5;
      case TripState.inTrip:
        return 6;
      case TripState.arrivedDestination:
        return 7;
      case TripState.extensionWindow:
        return 8;
      case TripState.completed:
        return 9;
      case TripState.chargeApplied:
        return 10;
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return 11;
    }
  }

  void _clearTripDetailsSubscription({bool clearWatchedTripId = false}) {
    _tripDetailsSubscription?.cancel();
    _tripDetailsSubscription = null;
    _stopTripDetailsWatchdog();
    _lastTripDetailsEventAt = null;
    if (clearWatchedTripId) {
      _watchedTripId = null;
    }
  }

  void _startTripDetailsWatchdog() {
    _tripDetailsWatchdogTimer?.cancel();
    _tripDetailsWatchdogTimer = Timer.periodic(
      _tripDetailsWatchdogInterval,
      (_) {
        if (!mounted) {
          return;
        }
        if (_tripDetailsSubscription == null) {
          return;
        }
        final staleFor = _tripDetailsStreamStaleness();
        if (staleFor < _tripDetailsStaleThreshold) {
          return;
        }
        final tripId = _watchedTripId ?? _getKnownTripId();
        developer.log(
          'CRITICAL: stream detalhado da viagem $tripId sem eventos há '
          '${staleFor.inSeconds}s. A reestabelecer listener.',
          name: 'ClientActiveTripController',
          level: 1000,
        );
        _recoverTripDetailsSubscription(
          reason: 'details_watchdog_stale',
          fallbackTripId: tripId,
        );
      },
    );
  }

  Duration _tripDetailsStreamStaleness() {
    final lastEventAt = _lastTripDetailsEventAt;
    if (lastEventAt == null) {
      _lastTripDetailsEventAt = DateTime.now();
      return Duration.zero;
    }
    return DateTime.now().difference(lastEventAt);
  }

  void _stopTripDetailsWatchdog() {
    _tripDetailsWatchdogTimer?.cancel();
    _tripDetailsWatchdogTimer = null;
  }

  void _stopActiveTripDiscovery() {
    _activeTripDiscoverySubscription?.cancel();
    _activeTripDiscoverySubscription = null;
  }

  void _restartActiveTripDiscovery() {
    if (_activeTripDiscoverySubscription != null) {
      return;
    }
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      return;
    }
    developer.log(
      'Sem viagem ativa em detalhes. A reativar discovery por query.',
      name: 'ClientActiveTripController',
      level: 1000,
    );
    _startActiveTripDiscovery(clientId);
  }

  bool _isNonRecoverableDiscoveryError(Object error) {
    final normalized = error.toString().toLowerCase();
    return normalized.contains('failed-precondition') &&
        normalized.contains('requires an index');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      developer.log(
        'App resumed. A retomar listeners de viagem ativa do cliente.',
        name: 'ClientActiveTripController',
      );
      _subscribe();
      return;
    }
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      developer.log(
        'App em background. A desligar listeners de viagem ativa do cliente.',
        name: 'ClientActiveTripController',
      );
      _stopActiveTripDiscovery();
      _clearTripDetailsSubscription();
    }
  }

  @override
  void dispose() {
    developer.log(
      'A terminar observação de viagem ativa do cliente.',
      name: 'ClientActiveTripController',
    );
    WidgetsBinding.instance.removeObserver(this);
    _stopActiveTripDiscovery();
    _clearTripDetailsSubscription(clearWatchedTripId: true);
    super.dispose();
  }
}

final clientActiveTripProvider =
    StateNotifierProvider.autoDispose<
      ClientActiveTripController,
      AsyncValue<Trip?>
    >((ref) {
      ref.watch(authStatusProvider);
      return ClientActiveTripController(
        watchActiveTripForClient: ref.watch(watchActiveTripForClientProvider),
        watchTripById: ref.watch(watchTripByIdProvider),
        getCurrentUserId: ref.watch(getCurrentUserIdProvider),
        getCurrentTripController: () => ref.read(currentTripProvider.notifier),
        deriveTripPhase: ref.watch(deriveTripPhaseProvider),
        preserveCompletionHandoff: (trip, {required source}) => ref
            .read(tripCompletionHandoffProvider.notifier)
            .preserve(trip, source: source),
      );
    });
