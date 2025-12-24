import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/entities/user_account.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/watch_messages.dart';
import 'chat_event.dart';
import 'chat_failure_reason.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required WatchMessagesUseCase watchMessagesUseCase,
    required SendMessageUseCase sendMessageUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
  })  : _watchMessagesUseCase = watchMessagesUseCase,
        _sendMessageUseCase = sendMessageUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase,
        super(const ChatState.initial()) {
    on<ChatStarted>(_onChatStarted);
    on<MessageSent>(_onMessageSent);
    on<ChatMessagesUpdated>(_onChatMessagesUpdated);
    on<ChatFailed>(_onChatFailed);
  }

  final WatchMessagesUseCase _watchMessagesUseCase;
  final SendMessageUseCase _sendMessageUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  StreamSubscription<List<ChatMessage>>? _messagesSubscription;

  Future<void> _onChatStarted(
    ChatStarted event,
    Emitter<ChatState> emit,
  ) async {
    log('ChatBloc: starting chat for tripId=${event.tripId}.', name: 'ChatBloc');
    emit(
      state.copyWith(
        status: ChatStatus.loading,
        messages: const [],
        tripId: event.tripId,
        failureReason: null,
      ),
    );
    await _messagesSubscription?.cancel();
    _messagesSubscription = _watchMessagesUseCase.execute(event.tripId).listen(
      (messages) => add(ChatMessagesUpdated(messages)),
      onError: (error, stackTrace) {
        log(
          'ChatBloc: failed to watch messages for tripId=${event.tripId}.',
          name: 'ChatBloc',
          error: error,
          stackTrace: stackTrace,
        );
        add(const ChatFailed(ChatFailureReason.watchFailed));
      },
    );
  }

  Future<void> _onMessageSent(
    MessageSent event,
    Emitter<ChatState> emit,
  ) async {
    final trimmed = event.text.trim();
    if (trimmed.isEmpty) {
      log('ChatBloc: ignoring empty message.', name: 'ChatBloc');
      return;
    }

    final account = _getCurrentUserUseCase.execute();
    final senderRole = _resolveSenderRole(account?.role);
    final senderId = account?.id ?? 'anonymous';
    if (account == null) {
      log(
        'ChatBloc: missing authenticated user, using senderId=$senderId.',
        name: 'ChatBloc',
      );
    }

    final message = ChatMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      tripId: event.tripId,
      senderId: senderId,
      senderRole: senderRole,
      text: trimmed,
      sentAt: DateTime.now(),
    );

    log(
      'ChatBloc: sending message ${message.id} for tripId=${event.tripId}.',
      name: 'ChatBloc',
    );

    try {
      await _sendMessageUseCase.execute(message);
    } catch (error, stackTrace) {
      log(
        'ChatBloc: failed to send message.',
        name: 'ChatBloc',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: ChatStatus.failure,
          failureReason: ChatFailureReason.sendFailed,
        ),
      );
    }
  }

  void _onChatMessagesUpdated(
    ChatMessagesUpdated event,
    Emitter<ChatState> emit,
  ) {
    log('ChatBloc: received ${event.messages.length} messages.',
        name: 'ChatBloc');
    emit(
      state.copyWith(
        status: ChatStatus.success,
        messages: event.messages,
        failureReason: null,
      ),
    );
  }

  void _onChatFailed(ChatFailed event, Emitter<ChatState> emit) {
    emit(
      state.copyWith(
        status: ChatStatus.failure,
        failureReason: event.reason,
      ),
    );
  }

  ChatSenderRole _resolveSenderRole(UserRole? role) {
    switch (role) {
      case UserRole.client:
        return ChatSenderRole.client;
      case UserRole.driver:
        return ChatSenderRole.driver;
      case UserRole.dispatcher:
      case UserRole.admin:
      case UserRole.superAdmin:
        return ChatSenderRole.admin;
      case null:
        return ChatSenderRole.admin;
    }
  }

  @override
  Future<void> close() async {
    log('ChatBloc: closing subscriptions.', name: 'ChatBloc');
    await _messagesSubscription?.cancel();
    return super.close();
  }
}
