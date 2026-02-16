import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/domain/entities/reservation_overview.dart';
import '../../../trips/domain/exceptions/reservation_fetch_exceptions.dart';
import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/domain/usecases/build_reservation_overview.dart';
import '../../../trips/domain/usecases/get_client_reservations.dart';

class ReservationOverviewState {
  const ReservationOverviewState({
    required this.isLoading,
    required this.upcoming,
    required this.past,
    required this.errorMessage,
  });

  final bool isLoading;
  final List<ReservationOverview> upcoming;
  final List<ReservationOverview> past;
  final String? errorMessage;

  ReservationOverviewState copyWith({
    bool? isLoading,
    List<ReservationOverview>? upcoming,
    List<ReservationOverview>? past,
    String? errorMessage,
  }) {
    return ReservationOverviewState(
      isLoading: isLoading ?? this.isLoading,
      upcoming: upcoming ?? this.upcoming,
      past: past ?? this.past,
      errorMessage: errorMessage,
    );
  }
}

class ReservationOverviewController
    extends StateNotifier<ReservationOverviewState> {
  ReservationOverviewController(
    this._getClientReservations,
    this._buildOverview,
    this._getCurrentUserId,
  ) : super(
        const ReservationOverviewState(
          isLoading: false,
          upcoming: <ReservationOverview>[],
          past: <ReservationOverview>[],
          errorMessage: null,
        ),
      );

  final GetClientReservations _getClientReservations;
  final BuildReservationOverview _buildOverview;
  final GetCurrentUserId _getCurrentUserId;

  Future<void> load() async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para reservas.',
        name: 'ReservationOverviewController',
      );
      state = state.copyWith(
        errorMessage: 'Não foi possível obter o cliente autenticado.',
      );
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    developer.log(
      'A carregar reservas do cliente.',
      name: 'ReservationOverviewController',
    );
    try {
      final reservations = await _getClientReservations(clientId);
      final overview = _buildOverview(reservations);
      developer.log(
        'Reservas carregadas: próximas ${overview.upcoming.length}, passadas ${overview.past.length}.',
        name: 'ReservationOverviewController',
      );
      state = state.copyWith(
        isLoading: false,
        upcoming: overview.upcoming,
        past: overview.past,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar reservas: $error',
        name: 'ReservationOverviewController',
        stackTrace: stackTrace,
      );
      final message = switch (error) {
        ReservationAccessDeniedException() =>
          'Não tem permissões para ver as reservas. Contacte o suporte.',
        ReservationFetchFailedException() =>
          'Não foi possível carregar as reservas.',
        _ => 'Não foi possível carregar as reservas.',
      };
      state = state.copyWith(
        isLoading: false,
        errorMessage: message,
      );
    }
  }
}

final reservationOverviewProvider =
    StateNotifierProvider.autoDispose<
      ReservationOverviewController,
      ReservationOverviewState
    >((ref) {
      return ReservationOverviewController(
        ref.watch(getClientReservationsProvider),
        ref.watch(buildReservationOverviewProvider),
        ref.watch(getCurrentUserIdProvider),
      )..load();
    });
