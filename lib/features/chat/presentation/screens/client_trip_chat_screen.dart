import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/providers/chat_domain_providers.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../../domain/services/chat_thread_id_codec.dart';
import 'shared_chat_thread_screen.dart';

class ClientTripChatScreen extends ConsumerWidget {
  const ClientTripChatScreen({super.key});

  static const ChatThreadIdCodec _threadIdCodec = ChatThreadIdCodec();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trip = ref.watch(currentTripProvider);
    if (trip == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Text(
              l10n.chatNoActiveTrip,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final threadId = _threadIdCodec.tripThreadId(trip.id);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.chatTripChatTitle)),
      body: SharedChatThreadScreen(
        threadId: threadId,
        emptyTitle: l10n.chatTripChatEmptyTitle,
        emptyDescription: l10n.chatTripChatEmptyDescription,
        readOnly: false,
        onSend: (body) async {
          final clientMessageId = ref
              .read(firestoreServiceProvider)
              .generateDocumentId('chatThreads/$threadId/chatMessages');
          await ref.read(sendTripChatMessageProvider)(
            tripId: trip.id,
            body: body,
            clientMessageId: clientMessageId,
          );
        },
      ),
    );
  }
}
