import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import 'reservation_form_sheet.dart';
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
                action: AppButton(
                  label: l10n.createReservationCta,
                  onPressed: state.clientId == null
                      ? null
                      : () => _openCreateReservation(
                            context,
                            state.clientId!,
                          ),
                  isFullWidth: true,
                ),
              );
            case ReservationsStatus.ready:
              return ListView.separated(
                padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return AppButton(
                      label: l10n.createReservationCta,
                      onPressed: state.clientId == null
                          ? null
                          : () => _openCreateReservation(
                                context,
                                state.clientId!,
                              ),
                      isFullWidth: true,
                    );
                  }
                  return _ReservationCard(
                    reservation: state.reservations[index - 1],
                    onEdit: () => _openEditReservation(
                      context,
                      state.clientId,
                      state.reservations[index - 1],
                    ),
                  );
                },
                separatorBuilder: (context, index) =>
                    SizedBox(height: AppSpacingSemantics.gapStack),
                itemCount: state.reservations.length + 1,
              );
          }
        },
      ),
    );
  }

  Future<void> _openCreateReservation(
    BuildContext context,
    String clientId,
  ) async {
    log('ReservationsScreen: opening create sheet.',
        name: 'ReservationsScreen');
    final reservation = await showModalBottomSheet<Reservation>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ReservationFormSheet(clientId: clientId),
    );
    if (!context.mounted || reservation == null) {
      return;
    }
    context.read<ReservationsCubit>().loadReservations(clientId);
  }

  Future<void> _openEditReservation(
    BuildContext context,
    String? clientId,
    Reservation reservation,
  ) async {
    if (clientId == null) {
      return;
    }
    log('ReservationsScreen: opening edit sheet for ${reservation.id}.',
        name: 'ReservationsScreen');
    final result = await showModalBottomSheet<Reservation>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ReservationFormSheet(
        clientId: clientId,
        reservation: reservation,
      ),
    );
    if (!context.mounted || result == null) {
      return;
    }
    context.read<ReservationsCubit>().loadReservations(clientId);
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.reservation,
    required this.onEdit,
  });

  final Reservation reservation;
  final VoidCallback onEdit;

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
    final statusText = _statusLabel(context, reservation.status);

    final isEditable = reservation.status == ReservationStatus.scheduled;

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapStack),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reservationScheduledLabel(dateText, timeText),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(
              statusText,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (reservation.status == ReservationStatus.failed)
              Padding(
                padding: EdgeInsets.only(top: AppSpacingSemantics.gapCompact),
                child: Text(
                  l10n.reservationFailedMessage,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              ),
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(
              l10n.reservationRouteLabel(
                pickupLatitude,
                pickupLongitude,
                dropoffLatitude,
                dropoffLongitude,
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.editReservationCta,
              onPressed: isEditable ? onEdit : null,
              isFullWidth: true,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.sm,
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(BuildContext context, ReservationStatus status) {
    final l10n = context.l10n;
    switch (status) {
      case ReservationStatus.scheduled:
        return l10n.reservationStatusScheduled;
      case ReservationStatus.dispatched:
        return l10n.reservationStatusDispatched;
      case ReservationStatus.completed:
        return l10n.reservationStatusCompleted;
      case ReservationStatus.failed:
        return l10n.reservationStatusFailed;
    }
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
