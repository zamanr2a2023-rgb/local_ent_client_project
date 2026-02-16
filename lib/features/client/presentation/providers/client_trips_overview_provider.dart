import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/domain/entities/client_trip_filter.dart';
import '../../../trips/domain/entities/client_trip_overview.dart';
import '../../../trips/domain/entities/client_trip_status.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/build_client_trip_overview.dart';
import '../../../trips/domain/usecases/get_client_trips.dart';

class ClientTripsOverviewState {
  const ClientTripsOverviewState({
    required this.isLoading,
    required this.sections,
    required this.statusFilter,
    required this.dateRange,
    required this.errorMessage,
  });

  final bool isLoading;
  final List<ClientTripSection> sections;
  final ClientTripStatus? statusFilter;
  final TripDateRange? dateRange;
  final String? errorMessage;

  ClientTripsOverviewState copyWith({
    bool? isLoading,
    List<ClientTripSection>? sections,
    ClientTripStatus? statusFilter,
    TripDateRange? dateRange,
    String? errorMessage,
    bool clearStatusFilter = false,
    bool clearDateRange = false,
  }) {
    return ClientTripsOverviewState(
      isLoading: isLoading ?? this.isLoading,
      sections: sections ?? this.sections,
      statusFilter: clearStatusFilter
          ? null
          : statusFilter ?? this.statusFilter,
      dateRange: clearDateRange ? null : dateRange ?? this.dateRange,
      errorMessage: errorMessage,
    );
  }
}

class ClientTripsOverviewController
    extends StateNotifier<ClientTripsOverviewState> {
  ClientTripsOverviewController(
    this._getClientTrips,
    this._buildOverview,
    this._getCurrentUserId,
  ) : super(
        const ClientTripsOverviewState(
          isLoading: false,
          sections: <ClientTripSection>[],
          statusFilter: null,
          dateRange: null,
          errorMessage: null,
        ),
      );

  final GetClientTrips _getClientTrips;
  final BuildClientTripOverview _buildOverview;
  final GetCurrentUserId _getCurrentUserId;

  Future<void> load() async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para viagens.',
        name: 'ClientTripsOverviewController',
      );
      state = state.copyWith(
        errorMessage: 'Não foi possível obter o cliente autenticado.',
      );
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    developer.log(
      'A carregar viagens do cliente.',
      name: 'ClientTripsOverviewController',
    );
    try {
      final trips = await _getClientTrips(
        clientId: clientId,
        filter: ClientTripFilter(
          status: state.statusFilter,
          dateRange: state.dateRange,
        ),
      );
      final overview = _buildOverview(trips);
      final sectionSummary = overview
          .map((section) => '${section.status.name}:${section.trips.length}')
          .join(', ');
      developer.log(
        'Viagens carregadas por secção: $sectionSummary.',
        name: 'ClientTripsOverviewController',
      );
      state = state.copyWith(
        isLoading: false,
        sections: overview,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar viagens: $error',
        name: 'ClientTripsOverviewController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível carregar as viagens.',
      );
    }
  }

  Future<void> updateStatus(ClientTripStatus? status) async {
    developer.log(
      'A atualizar filtro de estado para $status.',
      name: 'ClientTripsOverviewController',
    );
    state = state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
      errorMessage: null,
    );
    await load();
  }

  Future<void> updateDateRange(TripDateRange? range) async {
    developer.log(
      'A atualizar intervalo de datas para ${range?.start} - ${range?.end}.',
      name: 'ClientTripsOverviewController',
    );
    state = state.copyWith(dateRange: range, errorMessage: null);
    await load();
  }

  Future<void> clearDateRange() async {
    developer.log(
      'A limpar intervalo de datas.',
      name: 'ClientTripsOverviewController',
    );
    state = state.copyWith(clearDateRange: true, errorMessage: null);
    await load();
  }
}

final clientTripsOverviewProvider =
    StateNotifierProvider.autoDispose<
      ClientTripsOverviewController,
      ClientTripsOverviewState
    >((ref) {
      return ClientTripsOverviewController(
        ref.watch(getClientTripsProvider),
        ref.watch(buildClientTripOverviewProvider),
        ref.watch(getCurrentUserIdProvider),
      )..load();
    });
