import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/watch_messages.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_failure_reason.dart';
import '../bloc/chat_state.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    required this.tripId,
  });

  final String tripId;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final ChatBloc _chatBloc;
  late final TextEditingController _messageController;
  late final FocusNode _messageFocusNode;
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _chatBloc = ChatBloc(
      watchMessagesUseCase: serviceLocator<WatchMessagesUseCase>(),
      sendMessageUseCase: serviceLocator<SendMessageUseCase>(),
      getCurrentUserUseCase: serviceLocator<GetCurrentUserUseCase>(),
    )..add(ChatStarted(widget.tripId));
    _messageController = TextEditingController()
      ..addListener(_handleMessageChanged);
    _messageFocusNode = FocusNode();
    log('ChatPage: initialized for tripId=${widget.tripId}.', name: 'ChatPage');
  }

  @override
  void dispose() {
    _messageController
      ..removeListener(_handleMessageChanged)
      ..dispose();
    _messageFocusNode.dispose();
    _chatBloc.close();
    super.dispose();
  }

  void _handleMessageChanged() {
    final trimmed = _messageController.text.trim();
    final canSend = trimmed.isNotEmpty;
    if (canSend != _canSend) {
      setState(() {
        _canSend = canSend;
      });
    }
  }

  void _sendMessage() {
    final trimmed = _messageController.text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _chatBloc.add(MessageSent(tripId: widget.tripId, text: trimmed));
    _messageController.clear();
    _messageFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _chatBloc,
      child: BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.status == ChatStatus.failure &&
                    state.failureReason != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppBanner(
                      title: context.l10n.chatUnavailableTitle,
                      message: _chatFailureMessage(
                        context,
                        state.failureReason,
                      ),
                      variant: AppBannerVariant.error,
                    ),
                  ),
                Expanded(
                  child: _ChatMessagesList(
                    status: state.status,
                    messages: state.messages,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  margin: EdgeInsets.zero,
                  child: Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _messageController,
                          focusNode: _messageFocusNode,
                          hintText: context.l10n.chatMessageHint,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppButton(
                        label: context.l10n.sendMessageAction,
                        isFullWidth: false,
                        onPressed: _canSend ? _sendMessage : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ChatMessagesList extends StatelessWidget {
  const _ChatMessagesList({
    required this.status,
    required this.messages,
  });

  final ChatStatus status;
  final List<ChatMessage> messages;

  @override
  Widget build(BuildContext context) {
    if (status == ChatStatus.loading && messages.isEmpty) {
      return const Center(child: AppLoadingIndicator());
    }

    if (messages.isEmpty) {
      return Center(child: Text(context.l10n.chatEmptyMessage));
    }

    return ListView.separated(
      itemCount: messages.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final message = messages[index];
        return _ChatMessageCard(message: message);
      },
    );
  }
}

class _ChatMessageCard extends StatelessWidget {
  const _ChatMessageCard({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final alignment = switch (message.senderRole) {
      ChatSenderRole.client => Alignment.centerLeft,
      ChatSenderRole.driver => Alignment.centerRight,
      ChatSenderRole.admin => Alignment.center,
    };

    return Align(
      alignment: alignment,
      child: AppCard(
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.senderRole.name.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(message.text),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _formatTime(message.sentAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');
    return '$hours:$minutes';
  }
}

String _chatFailureMessage(
  BuildContext context,
  ChatFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? ChatFailureReason.watchFailed) {
    case ChatFailureReason.watchFailed:
      return l10n.chatWatchFailedMessage;
    case ChatFailureReason.sendFailed:
      return l10n.chatSendFailedMessage;
  }
}
