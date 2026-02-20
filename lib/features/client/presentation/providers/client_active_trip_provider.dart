import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_phase.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/derive_trip_phase.dart';
import '../../../trips/domain/usecases/watch_active_trip_for_client.dart';
import '../../../trips/domain/usecases/watch_trip_by_id.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';

class ClientActiveTripController extends StateNotifier<AsyncValue<Trip?>>
    with WidgetsBindingObserver {
  ClientActiveTripController({
    required WatchActiveTripForClient watchActiveTripForClient,
    required WatchTripById watchTripById,
    required GetCurrentUserId getCurrentUserId,
    required CurrentTripController Function() getCurrentTripController,
    required DeriveTripPhase deriveTripPhase,
  }) : _watchActiveTripForClient = watchActiveTripForClient,
       _watchTripById = watchTripById,
       _getCurrentUserId = getCurrentUserId,
       _getCurrentTripController = getCurrentTripController,
       _deriveTripPhase = deriveTripPhase,
       super(const AsyncValue.loading()) {
    WidgetsBinding.instance.addObserver(this);
    _subscribe();
  }

  final WatchActiveTripForClient _watchActiveTripForClient;
  final WatchTripById _watchTripById;
  final GetCurrentUserId _getCurrentUserId;
  final CurrentTripController Function() _getCurrentTripController;
  final DeriveTripPhase _deriveTripPhase;

  StreamSubscription<Trip?>? _activeTripDiscoverySubscription;
  StreamSubscription<Trip?>? _tripDetailsSubscription;
  String? _watchedTripId;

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
    final knownTripId = _getKnownTripId();
    if (knownTripId != null) {
      developer.log(
        'Viagem conhecida $knownTripId. A ligar diretamente ao documento.',
        name: 'ClientActiveTripController',
        level: 1000,
      );
      _stopActiveTripDiscovery();
      _ensureTripDetailsSubscription(knownTripId);
      return;
    }
    _startActiveTripDiscovery(clientId);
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
            developer.log(
              'Erro ao observar viagem ativa do cliente: $error',
              name: 'ClientActiveTripController',
              stackTrace: stackTrace,
            );
            state = AsyncValue.error(error, stackTrace);
          },
        );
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
      _clearTripDetailsSubscription(clearWatchedTripId: true);
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    _stopActiveTripDiscovery();
    _ensureTripDetailsSubscription(trip.id);
    _applyTripSnapshot(trip);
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
      'A limpar estado em cache e retomar discovery por query.',
      name: 'ClientActiveTripController',
      stackTrace: stackTrace,
      level: 1000,
    );
    _clearTripDetailsSubscription(clearWatchedTripId: true);
    _getCurrentTripController().clear();
    state = AsyncValue.error(error, stackTrace);
    _restartActiveTripDiscovery();
  }

  void _handleTripDetailsUpdate(Trip? trip) {
    if (!mounted) {
      return;
    }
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
      _clearTripDetailsSubscription(clearWatchedTripId: true);
      _restartActiveTripDiscovery();
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    _applyTripSnapshot(trip);
  }

  void _applyTripSnapshot(Trip trip) {
    _getCurrentTripController().setTrip(trip);
    state = AsyncValue.data(trip);
  }

  void _clearTripDetailsSubscription({bool clearWatchedTripId = false}) {
    _tripDetailsSubscription?.cancel();
    _tripDetailsSubscription = null;
    if (clearWatchedTripId) {
      _watchedTripId = null;
    }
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
      );
    });
