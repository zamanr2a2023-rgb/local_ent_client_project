import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_status_chip.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../domain/entities/trip.dart';
import '../../domain/use_cases/fetch_trips.dart';
import 'trip_timeline_screen.dart';
import '../tokens/trip_status_presentation.dart';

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
                padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                itemBuilder: (context, index) => _TripCard(
                  trip: state.trips[index],
                ),
                separatorBuilder: (context, index) =>
                    SizedBox(height: AppSpacingSemantics.gapStack),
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
    final statusPresentation =
        const TripStatusPresentationTokens().resolve(trip.status);
    final fareCents = trip.actualFareCents ?? trip.estimatedFareCents;

    return AppCard(
      onTap: () => _openTimeline(context),
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapStack),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tripIdLabel(trip.id),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Row(
              children: [
                Text(
                  l10n.tripStatusLabel,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                SizedBox(width: AppSpacingSemantics.gapCompact),
                AppStatusChip(
                  label: statusPresentation.localizedLabel(l10n),
                  tone: statusPresentation.tone,
                  emphasis: statusPresentation.emphasis.toChipEmphasis(),
                ),
              ],
            ),
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(
              l10n.tripDateLabel(dateText),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (fareCents != null) ...[
              SizedBox(height: AppSpacingSemantics.gapCompact),
              Text(
                l10n.tripFareValue(
                  (fareCents / 100).toStringAsFixed(2),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.openTripDetailsCta,
              onPressed: () => _openTimeline(context),
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.sm,
            ),
          ],
        ),
      ),
    );
  }

  void _openTimeline(BuildContext context) {
    log('TripsListScreen: opening timeline for tripId=${trip.id}.',
        name: 'TripsListScreen');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TripTimelineScreen(trip: trip),
      ),
    );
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
