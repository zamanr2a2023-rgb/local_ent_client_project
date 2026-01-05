import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/use_cases/fetch_reservations.dart';

class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReservationsCubit(
        fetchReservationsUseCase: serviceLocator<FetchReservationsUseCase>(),
      ),
      child: const _ReservationsView(),
    );
  }
}

class _ReservationsView extends StatefulWidget {
  const _ReservationsView();

  @override
  State<_ReservationsView> createState() => _ReservationsViewState();
}

class _ReservationsViewState extends State<_ReservationsView> {
  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionBloc>().state;
    if (sessionState is SessionAuthenticated) {
      context
          .read<ReservationsCubit>()
          .loadReservations(sessionState.profile.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.clientTabReservations)),
      body: BlocBuilder<ReservationsCubit, ReservationsState>(
        builder: (context, state) {
          switch (state.status) {
            case ReservationsStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingReservationsTitle,
                message: l10n.loadingReservationsMessage,
              );
            case ReservationsStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorReservationsTitle,
                message: l10n.errorReservationsMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: state.clientId == null
                      ? null
                      : () => context
                          .read<ReservationsCubit>()
                          .loadReservations(state.clientId!),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case ReservationsStatus.empty:
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyReservationsTitle,
                message: l10n.emptyReservationsMessage,
              );
            case ReservationsStatus.ready:
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemBuilder: (context, index) => _ReservationCard(
                  reservation: state.reservations[index],
                ),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
                itemCount: state.reservations.length,
              );
          }
        },
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateText = MaterialLocalizations.of(context)
        .formatFullDate(reservation.scheduledAt);
    final timeText = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(reservation.scheduledAt));
    final pickupLatitude =
        formatDecimal(context, reservation.pickup.latitude, 4);
    final pickupLongitude =
        formatDecimal(context, reservation.pickup.longitude, 4);
    final dropoffLatitude =
        formatDecimal(context, reservation.dropoff.latitude, 4);
    final dropoffLongitude =
        formatDecimal(context, reservation.dropoff.longitude, 4);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reservationScheduledLabel(dateText, timeText),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.reservationRouteLabel(
                pickupLatitude,
                pickupLongitude,
                dropoffLatitude,
                dropoffLongitude,
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

enum ReservationsStatus { loading, empty, ready, error }

class ReservationsState {
  const ReservationsState({
    required this.status,
    this.reservations = const [],
    this.clientId,
  });

  final ReservationsStatus status;
  final List<Reservation> reservations;
  final String? clientId;

  ReservationsState copyWith({
    ReservationsStatus? status,
    List<Reservation>? reservations,
    String? clientId,
  }) {
    return ReservationsState(
      status: status ?? this.status,
      reservations: reservations ?? this.reservations,
      clientId: clientId ?? this.clientId,
    );
  }
}

class ReservationsCubit extends Cubit<ReservationsState> {
  ReservationsCubit({required FetchReservationsUseCase fetchReservationsUseCase})
      : _fetchReservationsUseCase = fetchReservationsUseCase,
        super(const ReservationsState(status: ReservationsStatus.loading));

  final FetchReservationsUseCase _fetchReservationsUseCase;

  Future<void> loadReservations(String clientId) async {
    log('ReservationsCubit: loading reservations for $clientId.',
        name: 'ReservationsCubit');
    emit(ReservationsState(status: ReservationsStatus.loading, clientId: clientId));
    try {
      final reservations = await _fetchReservationsUseCase.execute(clientId);
      if (reservations.isEmpty) {
        emit(ReservationsState(status: ReservationsStatus.empty, clientId: clientId));
        return;
      }
      emit(
        ReservationsState(
          status: ReservationsStatus.ready,
          reservations: reservations,
          clientId: clientId,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ReservationsCubit: failed to load reservations.',
        name: 'ReservationsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(ReservationsState(status: ReservationsStatus.error, clientId: clientId));
    }
  }
}
