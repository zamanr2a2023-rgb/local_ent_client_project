import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../chat/application/providers/chat_domain_providers.dart';
import '../../../chat/domain/services/chat_thread_id_codec.dart';
import '../../../chat/presentation/screens/shared_chat_thread_screen.dart';
import '../../application/providers/support_domain_providers.dart';
import '../../domain/entities/support_request.dart';
import '../../domain/entities/support_trip_snapshot.dart';

class SupportRequestChatRouteScreen extends ConsumerWidget {
  const SupportRequestChatRouteScreen({
    required this.requestId,
    super.key,
  });

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestAsync = ref.watch(supportRequestStreamProvider(requestId));
    return requestAsync.when(
      data: (request) {
        if (request == null) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.s24),
                child: Text(
                  'Ticket de suporte não encontrado.',
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return SupportRequestChatScreen(request: request);
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.s24),
            child: Text(
              'Não foi possível carregar o ticket de suporte.',
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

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

    final threadId =
        request.chatThreadId ??
        _threadIdCodec.supportRequestThreadId(request.id);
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
                readOnly: request.status == SupportRequestStatus.resolved,
                onSend: request.status == SupportRequestStatus.resolved
                    ? null
                    : (body) async {
                        final clientMessageId = ref
                            .read(firestoreServiceProvider)
                            .generateDocumentId(
                              'chatThreads/$threadId/chatMessages',
                            );
                        await ref.read(sendSupportTicketMessageProvider)(
                          body: body,
                          clientMessageId: clientMessageId,
                          requestId: request.id,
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
          if (request.status != SupportRequestStatus.unknown) ...[
            const SizedBox(height: AppSpacing.s8),
            _TicketStatusText(status: request.status),
          ],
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
          if (request.tripSnapshot != null) ...[
            const SizedBox(height: AppSpacing.s12),
            _TripContext(snapshot: request.tripSnapshot!),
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

class _TicketStatusText extends StatelessWidget {
  const _TicketStatusText({required this.status});

  final SupportRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      SupportRequestStatus.open => 'Aberto',
      SupportRequestStatus.resolved => 'Resolvido',
      SupportRequestStatus.unknown => 'Estado desconhecido',
    };
    final color = switch (status) {
      SupportRequestStatus.open => AppColors.warning,
      SupportRequestStatus.resolved => AppColors.success,
      SupportRequestStatus.unknown => AppColors.textSecondary,
    };
    return Text(label, style: AppTypography.caption.copyWith(color: color));
  }
}

class _TripContext extends StatelessWidget {
  const _TripContext({required this.snapshot});

  final SupportTripSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final rows = <String>[
      if (snapshot.pickupAddress?.trim().isNotEmpty ?? false)
        'Recolha: ${snapshot.pickupAddress}',
      if (snapshot.destinationAddress?.trim().isNotEmpty ?? false)
        'Destino: ${snapshot.destinationAddress}',
      if (snapshot.driverName?.trim().isNotEmpty ?? false)
        'Motorista: ${snapshot.driverName}',
      if (snapshot.vehiclePlate?.trim().isNotEmpty ?? false)
        'Viatura: ${snapshot.vehiclePlate}',
    ];
    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Contexto da viagem', style: AppTypography.caption),
          const SizedBox(height: AppSpacing.s8),
          for (final row in rows) ...[
            Text(row, style: AppTypography.bodySmall),
            if (row != rows.last) const SizedBox(height: AppSpacing.s4),
          ],
        ],
      ),
    );
  }
}
