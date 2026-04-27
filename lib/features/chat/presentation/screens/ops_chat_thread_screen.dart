import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/providers/chat_domain_providers.dart';
import '../../domain/entities/chat_thread_type.dart';
import '../providers/chat_thread_provider.dart';
import 'shared_chat_thread_screen.dart';

class OpsChatThreadScreen extends ConsumerWidget {
  const OpsChatThreadScreen({
    required this.threadId,
    super.key,
  });

  final String threadId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final threadAsync = ref.watch(chatThreadProvider(threadId));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.chatOpsConversationTitle)),
      body: threadAsync.when(
        data: (thread) {
          if (thread == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Text(l10n.chatOpsConversationNotFound),
              ),
            );
          }
          final canReply = thread.type == ChatThreadType.supportClientOps;
          return SharedChatThreadScreen(
            threadId: threadId,
            emptyTitle: l10n.chatOpsConversationEmptyTitle,
            emptyDescription: l10n.chatOpsConversationEmptyDescription,
            readOnly: !canReply,
            onSend: !canReply
                ? null
                : (body) async {
                    final clientMessageId = ref
                        .read(firestoreServiceProvider)
                        .generateDocumentId(
                          'chatThreads/$threadId/chatMessages',
                        );
                    await ref.read(sendSupportChatMessageProvider)(
                      clientId: thread.clientId,
                      body: body,
                      clientMessageId: clientMessageId,
                    );
                  },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Text(l10n.chatOpsConversationLoadError),
          ),
        ),
      ),
    );
  }
}
