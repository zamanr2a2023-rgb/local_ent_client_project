import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../application/providers/chat_domain_providers.dart';
import '../../domain/services/chat_thread_id_codec.dart';
import 'shared_chat_thread_screen.dart';

class ClientSupportChatScreen extends ConsumerWidget {
  const ClientSupportChatScreen({super.key});

  static const ChatThreadIdCodec _threadIdCodec = ChatThreadIdCodec();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(currentUserProfileProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.chatSupportTitle)),
      body: profileAsync.when(
        data: (profile) {
          final clientId = profile?.uid.trim() ?? '';
          if (clientId.isEmpty) {
            return const _ChatUnavailableState();
          }
          final threadId = _threadIdCodec.supportThreadId(clientId);
          return SharedChatThreadScreen(
            threadId: threadId,
            emptyTitle: l10n.chatSupportEmptyTitle,
            emptyDescription: l10n.chatSupportEmptyDescription,
            readOnly: false,
            onSend: (body) async {
              final clientMessageId = ref
                  .read(firestoreServiceProvider)
                  .generateDocumentId('chatThreads/$threadId/chatMessages');
              await ref.read(sendSupportChatMessageProvider)(
                body: body,
                clientMessageId: clientMessageId,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => const _ChatUnavailableState(),
      ),
    );
  }
}

class _ChatUnavailableState extends StatelessWidget {
  const _ChatUnavailableState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Text(
          AppLocalizations.of(context).chatUnavailableError,
          style: AppTypography.body,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
