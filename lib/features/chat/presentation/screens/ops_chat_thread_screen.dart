import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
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
    final threadAsync = ref.watch(chatThreadProvider(threadId));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Conversa')),
      body: threadAsync.when(
        data: (thread) {
          if (thread == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.s24),
                child: Text('Conversa não encontrada.'),
              ),
            );
          }
          final canReply = thread.type == ChatThreadType.supportClientOps;
          return SharedChatThreadScreen(
            threadId: threadId,
            emptyTitle: 'Conversa operacional',
            emptyDescription: 'Ainda não existem mensagens.',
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
        error: (error, stackTrace) => const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.s24),
            child: Text('Não foi possível carregar a conversa.'),
          ),
        ),
      ),
    );
  }
}
