import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_draft.dart';
import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/domain/usecases/cancel_reservation.dart';
import '../../../trips/domain/usecases/create_reservation.dart';
import '../../../trips/domain/usecases/update_reservation.dart';

enum ReservationActionFailure { missingData, failed }

class ReservationActionState {
  const ReservationActionState({
    required this.isSubmitting,
    required this.failure,
  });

  final bool isSubmitting;
  final ReservationActionFailure? failure;

  ReservationActionState copyWith({
    bool? isSubmitting,
    ReservationActionFailure? failure,
  }) {
    return ReservationActionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: failure,
    );
  }
}

class ReservationActionController
    extends StateNotifier<ReservationActionState> {
  ReservationActionController(
    this._createReservation,
    this._updateReservation,
    this._cancelReservation,
    this._getCurrentUserId,
  ) : super(
        const ReservationActionState(
          isSubmitting: false,
          failure: null,
        ),
      );

  final CreateReservation _createReservation;
  final UpdateReservation _updateReservation;
  final CancelReservation _cancelReservation;
  final GetCurrentUserId _getCurrentUserId;

  Future<Reservation?> create(ReservationDraft? draft) async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para criar reserva.',
        name: 'ReservationActionController',
      );
      state = state.copyWith(failure: ReservationActionFailure.missingData);
      return null;
    }
    if (draft == null ||
        draft.pickup == null ||
        draft.destination == null ||
        draft.transportType == null) {
      developer.log(
        'Rascunho incompleto para criar reserva.',
        name: 'ReservationActionController',
      );
      state = state.copyWith(failure: ReservationActionFailure.missingData);
      return null;
    }
    state = state.copyWith(isSubmitting: true, failure: null);
    try {
      final reservation = await _createReservation(
        clientId: clientId,
        draft: draft,
      );
      state = state.copyWith(isSubmitting: false);
      return reservation;
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao criar reserva: $error',
        name: 'ReservationActionController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: ReservationActionFailure.failed,
      );
      return null;
    }
  }

  Future<void> update(Reservation reservation) async {
    state = state.copyWith(isSubmitting: true, failure: null);
    try {
      await _updateReservation(reservation);
      state = state.copyWith(isSubmitting: false);
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao atualizar reserva: $error',
        name: 'ReservationActionController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: ReservationActionFailure.failed,
      );
    }
  }

  Future<Reservation?> cancel(Reservation reservation) async {
    state = state.copyWith(isSubmitting: true, failure: null);
    try {
      final updated = await _cancelReservation(reservation);
      state = state.copyWith(isSubmitting: false);
      return updated;
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao cancelar reserva: $error',
        name: 'ReservationActionController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSubmitting: false,
        failure: ReservationActionFailure.failed,
      );
      return null;
    }
  }
}

final reservationActionProvider =
    StateNotifierProvider.autoDispose<
      ReservationActionController,
      ReservationActionState
    >((ref) {
      return ReservationActionController(
        ref.watch(createReservationProvider),
        ref.watch(updateReservationProvider),
        ref.watch(cancelReservationProvider),
        ref.watch(getCurrentUserIdProvider),
      );
    });
