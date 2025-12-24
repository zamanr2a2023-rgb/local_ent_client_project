import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/radius.dart';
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
    log(
      'ChatPage: sending message length=${trimmed.length}.',
      name: 'ChatPage',
    );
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
  static const Duration _groupThreshold = Duration(minutes: 5);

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
      separatorBuilder: (context, index) {
        final current = messages[index];
        final next = messages[index + 1];
        final isGroupBreak = _isGroupBreak(current, next);
        return SizedBox(height: isGroupBreak ? AppSpacing.lg : AppSpacing.xs);
      },
      itemBuilder: (context, index) {
        final message = messages[index];
        final previous = index > 0 ? messages[index - 1] : null;
        final isGroupStart =
            previous == null || _isGroupBreak(previous, message);
        return _ChatMessageCard(
          message: message,
          showTimestamp: isGroupStart,
          showSenderLabel: isGroupStart,
        );
      },
    );
  }

  bool _isGroupBreak(ChatMessage previous, ChatMessage current) {
    if (previous.senderId != current.senderId ||
        previous.senderRole != current.senderRole) {
      return true;
    }
    return current.sentAt.difference(previous.sentAt).abs() > _groupThreshold;
  }
}

class _ChatMessageCard extends StatelessWidget {
  const _ChatMessageCard({
    required this.message,
    required this.showTimestamp,
    required this.showSenderLabel,
  });

  final ChatMessage message;
  final bool showTimestamp;
  final bool showSenderLabel;

  @override
  Widget build(BuildContext context) {
    final alignment = _alignmentFor(message.senderRole);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isAdmin = message.senderRole == ChatSenderRole.admin;
    final bubbleColor = _bubbleColor(colorScheme, message.senderRole);
    final borderColor = _borderColor(colorScheme, message.senderRole);
    final metadataStyle = theme.textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final messageStyle = theme.textTheme.bodyMedium?.copyWith(
      fontStyle: isAdmin ? FontStyle.italic : FontStyle.normal,
      color: isAdmin ? colorScheme.onSurfaceVariant : colorScheme.onSurface,
    );

    return Align(
      alignment: alignment,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ConstrainedBox(
            constraints:
                BoxConstraints(maxWidth: constraints.maxWidth * 0.8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: AppRadius.card,
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: _contentAlignment(message.senderRole),
                  children: [
                    if (showSenderLabel)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: Text(
                          _senderLabel(context),
                          style: metadataStyle,
                          textAlign: _textAlign(message.senderRole),
                        ),
                      ),
                    Text(
                      message.text,
                      style: messageStyle,
                      textAlign: _textAlign(message.senderRole),
                    ),
                    if (showTimestamp)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          _formatTime(context, message.sentAt),
                          style: metadataStyle,
                          textAlign: _textAlign(message.senderRole),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Alignment _alignmentFor(ChatSenderRole role) {
    return switch (role) {
      ChatSenderRole.client => Alignment.centerLeft,
      ChatSenderRole.driver => Alignment.centerRight,
      ChatSenderRole.admin => Alignment.center,
    };
  }

  CrossAxisAlignment _contentAlignment(ChatSenderRole role) {
    return switch (role) {
      ChatSenderRole.client => CrossAxisAlignment.start,
      ChatSenderRole.driver => CrossAxisAlignment.end,
      ChatSenderRole.admin => CrossAxisAlignment.center,
    };
  }

  TextAlign _textAlign(ChatSenderRole role) {
    return switch (role) {
      ChatSenderRole.client => TextAlign.left,
      ChatSenderRole.driver => TextAlign.right,
      ChatSenderRole.admin => TextAlign.center,
    };
  }

  Color _bubbleColor(ColorScheme scheme, ChatSenderRole role) {
    return switch (role) {
      ChatSenderRole.client => scheme.surfaceContainerHigh,
      ChatSenderRole.driver => scheme.primaryContainer,
      ChatSenderRole.admin => scheme.surfaceContainerLow,
    };
  }

  Color _borderColor(ColorScheme scheme, ChatSenderRole role) {
    return switch (role) {
      ChatSenderRole.client => scheme.outlineVariant,
      ChatSenderRole.driver => scheme.primary.withValues(alpha: 0.25),
      ChatSenderRole.admin => scheme.outlineVariant,
    };
  }

  String _senderLabel(BuildContext context) {
    return switch (message.senderRole) {
      ChatSenderRole.client => context.l10n.chatSenderClientLabel,
      ChatSenderRole.driver => context.l10n.chatSenderDriverLabel,
      ChatSenderRole.admin => context.l10n.chatSenderAdminLabel,
    };
  }

  String _formatTime(BuildContext context, DateTime time) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.Hm(locale).format(time);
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
