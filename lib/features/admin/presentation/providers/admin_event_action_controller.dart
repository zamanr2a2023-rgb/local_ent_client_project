import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../events/domain/entities/scheduled_event_draft.dart';
import '../../../events/domain/entities/scheduled_event_status.dart';
import '../../../events/domain/entities/scheduled_event_target_type.dart';
import '../../../events/application/providers/events_domain_providers.dart';
import '../../../events/domain/usecases/create_scheduled_event.dart';

class AdminEventActionState {
  const AdminEventActionState({
    required this.isLoading,
    required this.isSuccess,
    required this.errorMessage,
  });

  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  AdminEventActionState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
  }) {
    return AdminEventActionState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
    );
  }
}

class AdminEventActionController extends StateNotifier<AdminEventActionState> {
  AdminEventActionController(
    this._createScheduledEvent,
    this._getCurrentUserId,
  ) : super(
        const AdminEventActionState(
          isLoading: false,
          isSuccess: false,
          errorMessage: null,
        ),
      );

  final CreateScheduledEvent _createScheduledEvent;
  final GetCurrentUserId _getCurrentUserId;

  Future<void> createEvent({
    required ScheduledEventTargetType targetType,
    required List<String> targetIds,
    required String title,
    required String message,
    required DateTime scheduledAt,
    required List<int> reminderOffsetsMinutes,
  }) async {
    final adminId = _getCurrentUserId();
    if (adminId == null || adminId.isEmpty) {
      developer.log(
        'Admin autenticado indisponível para criar evento.',
        name: 'AdminEventActionController',
      );
      state = state.copyWith(
        errorMessage: 'Não foi possível obter o administrador autenticado.',
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      isSuccess: false,
      errorMessage: null,
    );
    developer.log(
      'A criar evento administrativo para ${targetType.name} com ${targetIds.length} motoristas.',
      name: 'AdminEventActionController',
    );
    try {
      await _createScheduledEvent(
        ScheduledEventDraft(
          targetType: targetType,
          targetIds: targetIds,
          title: title,
          message: message,
          scheduledAt: scheduledAt,
          reminderOffsetsMinutes: reminderOffsetsMinutes,
          createdByAdminId: adminId,
          status: ScheduledEventStatus.scheduled,
        ),
      );
      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao criar evento: $error',
        name: 'AdminEventActionController',
        stackTrace: stackTrace,
      );
      final message = error is ArgumentError ? error.message?.toString() : null;
      state = state.copyWith(
        isLoading: false,
        errorMessage: message ?? 'Não foi possível criar o evento.',
      );
    }
  }

  void reset() {
    state = state.copyWith(isSuccess: false, errorMessage: null);
  }
}

final adminEventActionControllerProvider =
    StateNotifierProvider<AdminEventActionController, AdminEventActionState>((
      ref,
    ) {
      return AdminEventActionController(
        ref.watch(createScheduledEventProvider),
        ref.watch(getCurrentUserIdProvider),
      );
    });
