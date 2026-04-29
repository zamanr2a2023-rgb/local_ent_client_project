import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../chat/application/providers/chat_domain_providers.dart';
import '../../../chat/domain/services/chat_thread_id_codec.dart';
import '../../../chat/presentation/screens/shared_chat_thread_screen.dart';
import '../../domain/entities/support_request.dart';

class SupportRequestChatScreen extends ConsumerWidget {
  const SupportRequestChatScreen({
    required this.request,
    super.key,
  });

  final SupportRequest request;

  static const ChatThreadIdCodec _threadIdCodec = ChatThreadIdCodec();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientId = request.userId?.trim();
    if (clientId == null || clientId.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.s24),
            child: Text(
              'Este ticket não tem utilizador associado para abrir conversa.',
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final threadId = _threadIdCodec.supportThreadId(clientId);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Resposta ao ticket')),
      body: SafeArea(
        child: Column(
          children: [
            _TicketContext(request: request),
            Expanded(
              child: SharedChatThreadScreen(
                threadId: threadId,
                emptyTitle: 'Conversa de suporte',
                emptyDescription:
                    'Envie a primeira resposta para iniciar a conversa.',
                readOnly: false,
                onSend: (body) async {
                  final clientMessageId = ref
                      .read(firestoreServiceProvider)
                      .generateDocumentId(
                        'chatThreads/$threadId/chatMessages',
                      );
                  await ref.read(sendSupportChatMessageProvider)(
                    body: body,
                    clientMessageId: clientMessageId,
                    clientId: clientId,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketContext extends StatelessWidget {
  const _TicketContext({required this.request});

  final SupportRequest request;

  @override
  Widget build(BuildContext context) {
    final subject = request.subject?.trim();
    final message = request.message?.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_title, style: AppTypography.title),
          if (subject != null && subject.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(subject, style: AppTypography.body),
          ],
          if (message != null && message.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              message,
              style: AppTypography.bodySmall,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  String get _title {
    final displayName = request.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    final email = request.email?.trim();
    if (email != null && email.isNotEmpty) {
      return email;
    }
    return 'Ticket de suporte';
  }
}
