import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/providers/chat_domain_providers.dart';
import '../../../driver/presentation/providers/driver_active_trip_controller.dart';
import '../../domain/services/chat_thread_id_codec.dart';
import 'shared_chat_thread_screen.dart';

class DriverTripChatScreen extends ConsumerWidget {
  const DriverTripChatScreen({super.key});

  static const ChatThreadIdCodec _threadIdCodec = ChatThreadIdCodec();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeTrip = ref.watch(driverActiveTripControllerProvider).trip;
    if (activeTrip == null) {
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
    final threadId = _threadIdCodec.tripThreadId(activeTrip.id);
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
            tripId: activeTrip.id,
            body: body,
            clientMessageId: clientMessageId,
          );
        },
      ),
    );
  }
}
