import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/is_active_trip_state.dart';
import '../../../trips/domain/usecases/watch_active_trip_for_client.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';

class ClientActiveTripController extends StateNotifier<AsyncValue<Trip?>> {
  ClientActiveTripController({
    required WatchActiveTripForClient watchActiveTripForClient,
    required GetCurrentUserId getCurrentUserId,
    required CurrentTripController currentTripController,
    required IsActiveTripState isActiveTripState,
  })  : _watchActiveTripForClient = watchActiveTripForClient,
        _getCurrentUserId = getCurrentUserId,
        _currentTripController = currentTripController,
        _isActiveTripState = isActiveTripState,
        super(const AsyncValue.loading()) {
    _subscribe();
  }

  final WatchActiveTripForClient _watchActiveTripForClient;
  final GetCurrentUserId _getCurrentUserId;
  final CurrentTripController _currentTripController;
  final IsActiveTripState _isActiveTripState;

  StreamSubscription<Trip?>? _subscription;

  void _subscribe() {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Sem clientId para observar viagem ativa.',
        name: 'ClientActiveTripController',
      );
      _currentTripController.clear();
      state = const AsyncValue.data(null);
      return;
    }
    developer.log(
      'A iniciar observação de viagem ativa do cliente $clientId.',
      name: 'ClientActiveTripController',
    );
    _subscription?.cancel();
    _subscription = _watchActiveTripForClient(clientId).listen(
      _handleTripUpdate,
      onError: (error, stackTrace) {
        developer.log(
          'Erro ao observar viagem ativa do cliente: $error',
          name: 'ClientActiveTripController',
          stackTrace: stackTrace,
        );
        state = AsyncValue.error(error, stackTrace);
      },
    );
  }

  void _handleTripUpdate(Trip? trip) {
    if (!mounted) {
      return;
    }
    developer.log(
      'Atualização de viagem ativa do cliente: ${trip?.id ?? 'nenhuma'}.',
      name: 'ClientActiveTripController',
    );
    if (!_currentTripController.mounted) {
      developer.log(
        'CurrentTripController já foi descartado. Ignorar atualização.',
        name: 'ClientActiveTripController',
      );
      return;
    }
    if (trip == null) {
      _currentTripController.clear();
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
      _currentTripController.clear();
      state = const AsyncValue.data(null);
      return;
    }
    _currentTripController.setTrip(trip);
    state = AsyncValue.data(trip);
  }

  @override
  void dispose() {
    developer.log(
      'A terminar observação de viagem ativa do cliente.',
      name: 'ClientActiveTripController',
    );
    _subscription?.cancel();
    super.dispose();
  }
}

final clientActiveTripProvider = StateNotifierProvider.autoDispose<
    ClientActiveTripController, AsyncValue<Trip?>>((ref) {
  ref.watch(authStatusProvider);
  return ClientActiveTripController(
    watchActiveTripForClient: ref.watch(watchActiveTripForClientProvider),
    getCurrentUserId: ref.watch(getCurrentUserIdProvider),
    currentTripController: ref.read(currentTripProvider.notifier),
    isActiveTripState: ref.watch(isActiveTripStateProvider),
  );
});
