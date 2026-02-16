import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/is_active_trip_state.dart';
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
    required IsActiveTripState isActiveTripState,
  }) : _watchActiveTripForClient = watchActiveTripForClient,
       _watchTripById = watchTripById,
       _getCurrentUserId = getCurrentUserId,
       _getCurrentTripController = getCurrentTripController,
       _isActiveTripState = isActiveTripState,
       super(const AsyncValue.loading()) {
    WidgetsBinding.instance.addObserver(this);
    _subscribe();
  }

  final WatchActiveTripForClient _watchActiveTripForClient;
  final WatchTripById _watchTripById;
  final GetCurrentUserId _getCurrentUserId;
  final CurrentTripController Function() _getCurrentTripController;
  final IsActiveTripState _isActiveTripState;

  StreamSubscription<Trip?>? _subscription;
  StreamSubscription<Trip?>? _tripDetailsSubscription;
  String? _watchedTripId;

  void _subscribe() {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Sem clientId para observar viagem ativa.',
        name: 'ClientActiveTripController',
      );
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    developer.log(
      'A iniciar observação de viagem ativa do cliente $clientId.',
      name: 'ClientActiveTripController',
    );
    _subscription?.cancel();
    _subscription = _watchActiveTripForClient(clientId).listen(
      _handleActiveTripUpdate,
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

  void _handleActiveTripUpdate(Trip? trip) {
    if (!mounted) {
      return;
    }
    developer.log(
      'Atualização de viagem ativa do cliente: ${trip?.id ?? 'nenhuma'}.',
      name: 'ClientActiveTripController',
    );
    if (trip == null) {
      _clearTripDetailsSubscription();
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    if (!_isActiveTripState(
      trip.state,
      paymentStatus: trip.payment.status,
    )) {
      developer.log(
        'Viagem ${trip.id} já não está ativa. Estado: ${trip.state.name}.',
        name: 'ClientActiveTripController',
      );
      _clearTripDetailsSubscription();
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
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
        developer.log(
          'Erro ao observar detalhes da viagem $tripId: $error',
          name: 'ClientActiveTripController',
          stackTrace: stackTrace,
        );
      },
    );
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
      _clearTripDetailsSubscription();
      _getCurrentTripController().clear();
      state = const AsyncValue.data(null);
      return;
    }
    if (!_isActiveTripState(
      trip.state,
      paymentStatus: trip.payment.status,
    )) {
      developer.log(
        'Viagem ${trip.id} já não está ativa via detalhes. '
        'Estado: ${trip.state.name}.',
        name: 'ClientActiveTripController',
        level: 1000,
      );
      _clearTripDetailsSubscription();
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

  void _clearTripDetailsSubscription() {
    _tripDetailsSubscription?.cancel();
    _tripDetailsSubscription = null;
    _watchedTripId = null;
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
      _subscription?.cancel();
      _subscription = null;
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
    _subscription?.cancel();
    _clearTripDetailsSubscription();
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
        isActiveTripState: ref.watch(isActiveTripStateProvider),
      );
    });
