import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/crash_reporting_service.dart';
import '../../../../core/services/providers/crash_reporting_service_provider.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_sender_role.dart';
import '../../domain/entities/chat_thread.dart';
import '../../domain/entities/chat_thread_status.dart';
import '../providers/chat_thread_provider.dart';

class SharedChatThreadScreen extends ConsumerStatefulWidget {
  const SharedChatThreadScreen({
    required this.threadId,
    required this.emptyTitle,
    required this.emptyDescription,
    required this.readOnly,
    this.onSend,
    super.key,
  });

  final String threadId;
  final String emptyTitle;
  final String emptyDescription;
  final bool readOnly;
  final Future<void> Function(String body)? onSend;

  @override
  ConsumerState<SharedChatThreadScreen> createState() =>
      _SharedChatThreadScreenState();
}

class _SharedChatThreadScreenState
    extends ConsumerState<SharedChatThreadScreen> {
  final TextEditingController _messageController = TextEditingController();
  final Set<String> _reportedErrorKeys = <String>{};
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final threadAsync = ref.watch(chatThreadProvider(widget.threadId));
    final messagesAsync = ref.watch(chatMessagesProvider(widget.threadId));
    _reportAsyncErrorIfNeeded(source: 'thread_load', state: threadAsync);
    _reportAsyncErrorIfNeeded(source: 'messages_load', state: messagesAsync);
    return Column(
      children: [
        Expanded(
          child: messagesAsync.when(
            data: (messages) => _MessagesBody(
              thread: threadAsync.valueOrNull,
              messages: messages,
              emptyTitle: widget.emptyTitle,
              emptyDescription: widget.emptyDescription,
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Text(AppLocalizations.of(context).chatMessagesLoadError),
              ),
            ),
          ),
        ),
        _Composer(
          controller: _messageController,
          readOnly:
              widget.readOnly ||
              threadAsync.valueOrNull?.status == ChatThreadStatus.closed,
          isSending: _isSending,
          onSend: widget.onSend == null ? null : _handleSend,
        ),
      ],
    );
  }

  Future<void> _handleSend() async {
    final body = _messageController.text.trim();
    if (body.isEmpty || widget.onSend == null) {
      return;
    }
    setState(() => _isSending = true);
    try {
      await widget.onSend!(body);
      _messageController.clear();
    } catch (error, stackTrace) {
      _reportError(
        source: 'send_message',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).chatSendMessageFailedError,
              ),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _reportAsyncErrorIfNeeded({
    required String source,
    required AsyncValue<Object?> state,
  }) {
    final error = state.error;
    final stackTrace = state.stackTrace;
    if (error == null || stackTrace == null) {
      return;
    }
    _reportError(
      source: source,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void _reportError({
    required String source,
    required Object error,
    required StackTrace stackTrace,
  }) {
    final errorKey = '$source|${error.runtimeType}|$error';
    if (_reportedErrorKeys.contains(errorKey)) {
      return;
    }
    _reportedErrorKeys.add(errorKey);
    final crashReporting = ref.read(crashReportingServiceProvider);
    unawaited(
      _recordChatError(
        crashReporting: crashReporting,
        source: source,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  Future<void> _recordChatError({
    required CrashReportingService crashReporting,
    required String source,
    required Object error,
    required StackTrace stackTrace,
  }) async {
    await crashReporting.setCustomKey('chat_thread_id', widget.threadId);
    await crashReporting.setCustomKey('chat_error_source', source);
    await crashReporting.setCustomKey('chat_read_only', widget.readOnly);
    await crashReporting.log(
      'Falha no chat ($source) para thread ${widget.threadId}.',
    );
    await crashReporting.recordError(
      error,
      stackTrace,
      reason: 'chat_$source',
    );
  }
}

class _MessagesBody extends StatelessWidget {
  const _MessagesBody({
    required this.thread,
    required this.messages,
    required this.emptyTitle,
    required this.emptyDescription,
  });

  final ChatThread? thread;
  final List<ChatMessage> messages;
  final String emptyTitle;
  final String emptyDescription;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emptyTitle, style: AppTypography.title),
              const SizedBox(height: AppSpacing.s8),
              Text(
                emptyDescription,
                style: AppTypography.body,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      reverse: false,
      padding: const EdgeInsets.all(AppSpacing.s16),
      itemBuilder: (context, index) {
        final message = messages[index];
        return _MessageCard(message: message);
      },
      separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.s12),
      itemCount: messages.length,
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timestamp = message.createdAt == null
        ? l10n.chatMessageTimestampNow
        : DateFormat('dd/MM HH:mm').format(message.createdAt!.toLocal());
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_roleLabel(l10n, message.senderRole)} · ${message.senderDisplayName}',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(message.body, style: AppTypography.body),
          const SizedBox(height: AppSpacing.s8),
          Text(timestamp, style: AppTypography.caption),
        ],
      ),
    );
  }

  String _roleLabel(AppLocalizations l10n, ChatSenderRole role) {
    switch (role) {
      case ChatSenderRole.client:
        return l10n.chatSenderRoleClient;
      case ChatSenderRole.driver:
        return l10n.chatSenderRoleDriver;
      case ChatSenderRole.admin:
        return l10n.chatSenderRoleAdmin;
      case ChatSenderRole.manager:
        return l10n.chatSenderRoleManager;
      case ChatSenderRole.ops:
        return l10n.chatSenderRoleOps;
      case ChatSenderRole.system:
        return l10n.chatSenderRoleSystem;
      case ChatSenderRole.unknown:
        return l10n.chatSenderRoleUnknown;
    }
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.readOnly,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool readOnly;
  final bool isSending;
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          children: [
            if (readOnly)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                  child: Text(
                    AppLocalizations.of(context).chatClosedNotice,
                    style: AppTypography.caption,
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: !readOnly && !isSending,
                    maxLength: 1000,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context).chatComposerHint,
                      border: const OutlineInputBorder(),
                      counterText: '',
                    ),
                    minLines: 1,
                    maxLines: 4,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                FilledButton(
                  onPressed: readOnly || isSending ? null : onSend,
                  child: isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppLocalizations.of(context).chatSendAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
