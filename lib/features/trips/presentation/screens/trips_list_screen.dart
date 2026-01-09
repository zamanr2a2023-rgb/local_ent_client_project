import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_status.dart';
import '../../domain/use_cases/fetch_trips.dart';

enum TripsListScope { client, driver }

class TripsListScreen extends StatelessWidget {
  const TripsListScreen({super.key, required this.scope});

  final TripsListScope scope;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TripsListCubit(
        fetchTripsUseCase: serviceLocator<FetchTripsUseCase>(),
      ),
      child: _TripsListView(scope: scope),
    );
  }
}

class _TripsListView extends StatefulWidget {
  const _TripsListView({required this.scope});

  final TripsListScope scope;

  @override
  State<_TripsListView> createState() => _TripsListViewState();
}

class _TripsListViewState extends State<_TripsListView> {
  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionBloc>().state;
    if (sessionState is SessionAuthenticated) {
      context.read<TripsListCubit>().loadTrips(
            userId: sessionState.profile.id,
            scope: widget.scope,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = widget.scope == TripsListScope.client
        ? l10n.clientTabTrips
        : l10n.driverTabHistory;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: BlocBuilder<TripsListCubit, TripsListState>(
        builder: (context, state) {
          switch (state.status) {
            case TripsListStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingTripsTitle,
                message: l10n.loadingTripsMessage,
              );
            case TripsListStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorTripsTitle,
                message: l10n.errorTripsMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: state.userId == null
                      ? null
                      : () => context.read<TripsListCubit>().loadTrips(
                            userId: state.userId!,
                            scope: widget.scope,
                          ),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case TripsListStatus.empty:
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyTripsTitle,
                message: l10n.emptyTripsMessage,
              );
            case TripsListStatus.ready:
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
                itemBuilder: (context, index) => _TripCard(
                  trip: state.trips[index],
                ),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacingSemantics.gap.stack),
                itemCount: state.trips.length,
              );
          }
        },
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateText = MaterialLocalizations.of(context)
        .formatShortDate(trip.requestedAt);
    final statusText = _statusLabel(context, trip.status);
    final fareCents = trip.actualFareCents ?? trip.estimatedFareCents;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacingSemantics.gap.stack),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tripIdLabel(trip.id),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacingSemantics.gap.compact),
            Text(
              l10n.tripStatusLabelValue(statusText),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacingSemantics.gap.compact),
            Text(
              l10n.tripDateLabel(dateText),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (fareCents != null) ...[
              const SizedBox(height: AppSpacingSemantics.gap.compact),
              Text(
                l10n.tripFareValue(
                  (fareCents / 100).toStringAsFixed(2),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _statusLabel(BuildContext context, TripStatus status) {
    final l10n = context.l10n;
    switch (status) {
      case TripStatus.requested:
        return l10n.tripStatusRequested;
      case TripStatus.assigned:
        return l10n.tripStatusAssigned;
      case TripStatus.accepted:
        return l10n.tripStatusAccepted;
      case TripStatus.arrived:
        return l10n.tripStatusArrived;
      case TripStatus.enRoute:
        return l10n.tripStatusArriving;
      case TripStatus.inTrip:
        return l10n.tripStatusInProgress;
      case TripStatus.atDestination:
        return l10n.tripStatusAtDestination;
      case TripStatus.extensionWindow:
        return l10n.tripStatusExtensionWindow;
      case TripStatus.finalized:
        return l10n.tripStatusFinalized;
      case TripStatus.charged:
        return l10n.tripStatusCharged;
      case TripStatus.declined:
        return l10n.tripStatusDeclined;
      case TripStatus.cancelledByClient:
        return l10n.tripStatusCancelledClient;
      case TripStatus.cancelledByDriver:
        return l10n.tripStatusCancelledDriver;
      case TripStatus.noShow:
        return l10n.tripStatusNoShow;
    }
  }
}

enum TripsListStatus { loading, empty, ready, error }

class TripsListState {
  const TripsListState({
    required this.status,
    this.trips = const [],
    this.userId,
  });

  final TripsListStatus status;
  final List<Trip> trips;
  final String? userId;

  TripsListState copyWith({
    TripsListStatus? status,
    List<Trip>? trips,
    String? userId,
  }) {
    return TripsListState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
      userId: userId ?? this.userId,
    );
  }
}

class TripsListCubit extends Cubit<TripsListState> {
  TripsListCubit({required FetchTripsUseCase fetchTripsUseCase})
      : _fetchTripsUseCase = fetchTripsUseCase,
        super(const TripsListState(status: TripsListStatus.loading));

  final FetchTripsUseCase _fetchTripsUseCase;

  Future<void> loadTrips({
    required String userId,
    required TripsListScope scope,
  }) async {
    log('TripsListCubit: loading trips for $userId.',
        name: 'TripsListCubit');
    emit(TripsListState(status: TripsListStatus.loading, userId: userId));
    try {
      final trips = await _fetchTripsUseCase.execute(
        riderId: scope == TripsListScope.client ? userId : null,
        driverId: scope == TripsListScope.driver ? userId : null,
      );
      if (trips.isEmpty) {
        emit(TripsListState(status: TripsListStatus.empty, userId: userId));
        return;
      }
      emit(
        TripsListState(
          status: TripsListStatus.ready,
          trips: trips,
          userId: userId,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'TripsListCubit: failed to load trips.',
        name: 'TripsListCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(TripsListState(status: TripsListStatus.error, userId: userId));
    }
  }
}
