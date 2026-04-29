import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../../chat/application/providers/chat_domain_providers.dart';
import '../../../chat/domain/services/chat_thread_id_codec.dart';
import '../../../chat/presentation/screens/shared_chat_thread_screen.dart';
import '../../application/providers/support_domain_providers.dart';
import '../../domain/entities/support_request.dart';

class ClientSupportTicketScreen extends ConsumerStatefulWidget {
  const ClientSupportTicketScreen({super.key});

  @override
  ConsumerState<ClientSupportTicketScreen> createState() =>
      _ClientSupportTicketScreenState();
}

class _ClientSupportTicketScreenState
    extends ConsumerState<ClientSupportTicketScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  static const ChatThreadIdCodec _threadIdCodec = ChatThreadIdCodec();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserProfileProvider).valueOrNull?.uid;
    final threadId = userId == null
        ? null
        : _threadIdCodec.supportThreadId(userId);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Suporte'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Novo ticket'),
              Tab(text: 'Tickets'),
              Tab(text: 'Conversa'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _NewTicketForm(
                formKey: _formKey,
                subjectController: _subjectController,
                messageController: _messageController,
                isSubmitting: _isSubmitting,
                onSubmit: _submitTicket,
              ),
              _buildTicketsTab(userId),
              _buildConversationTab(threadId),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTicketsTab(String? userId) {
    if (userId == null) {
      return const _UnavailableSupportState();
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: _ClientTicketsList(clientId: userId),
    );
  }

  Widget _buildConversationTab(String? threadId) {
    if (threadId == null) {
      return const _UnavailableSupportState();
    }
    return SharedChatThreadScreen(
      threadId: threadId,
      emptyTitle: 'Conversa de suporte',
      emptyDescription: 'As respostas da equipa aparecem aqui.',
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
  }

  Future<void> _submitTicket() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await ref.read(requestSupportTicketProvider)(
        subject: _subjectController.text,
        message: _messageController.text,
      );
      developer.log(
        'Ticket de suporte criado pelo cliente.',
        name: 'ClientSupportTicketScreen',
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ticket de suporte aberto.')),
      );
      _subjectController.clear();
      _messageController.clear();
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao abrir ticket de suporte.',
        name: 'ClientSupportTicketScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível abrir o ticket de suporte.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _NewTicketForm extends StatelessWidget {
  const _NewTicketForm({
    required this.formKey,
    required this.subjectController,
    required this.messageController,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController subjectController;
  final TextEditingController messageController;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s24,
        AppSpacing.s24,
        AppSpacing.s24,
        AppSpacing.s32,
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Abra um ticket de suporte.',
              style: AppTypography.title,
            ),
            const SizedBox(height: AppSpacing.s8),
            const Text(
              'A equipa responde na conversa de suporte.',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s24),
            TextFormField(
              controller: subjectController,
              enabled: !isSubmitting,
              maxLength: 120,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Assunto',
                hintText: 'Ex.: Ajuda com uma viagem',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            TextFormField(
              controller: messageController,
              enabled: !isSubmitting,
              maxLength: 1000,
              minLines: 3,
              maxLines: 5,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                hintText:
                    'Explique o que aconteceu e indique referências úteis.',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final normalized = value?.trim() ?? '';
                if (normalized.isEmpty) {
                  return 'Descreva o pedido de suporte.';
                }
                if (normalized.length < 10) {
                  return 'Inclua mais detalhe para a equipa conseguir ajudar.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.s24),
            AppPrimaryButton(
              label: isSubmitting ? 'A enviar...' : 'Abrir ticket',
              onPressed: isSubmitting ? null : onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableSupportState extends StatelessWidget {
  const _UnavailableSupportState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.s24),
        child: Text(
          'Não foi possível identificar a sessão do cliente.',
          style: AppTypography.body,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ClientTicketsList extends ConsumerWidget {
  const _ClientTicketsList({required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(
      clientSupportRequestsStreamProvider(clientId),
    );
    return ticketsAsync.when(
      data: (tickets) {
        if (tickets.isEmpty) {
          return const _SupportSection(
            title: 'Os seus tickets',
            child: Text(
              'Ainda não tem tickets de suporte.',
              style: AppTypography.body,
            ),
          );
        }
        return _SupportSection(
          title: 'Os seus tickets',
          child: Column(
            children: [
              for (var index = 0; index < tickets.length; index++) ...[
                _ClientTicketTile(ticket: tickets[index]),
                if (index < tickets.length - 1)
                  const SizedBox(height: AppSpacing.s8),
              ],
            ],
          ),
        );
      },
      loading: () => const _SupportSection(
        title: 'Os seus tickets',
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar tickets do cliente.',
          name: 'ClientSupportTicketScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return const _SupportSection(
          title: 'Os seus tickets',
          child: Text(
            'Não foi possível carregar os seus tickets.',
            style: AppTypography.body,
          ),
        );
      },
    );
  }
}

class _SupportSection extends StatelessWidget {
  const _SupportSection({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: AppTypography.title),
        const SizedBox(height: AppSpacing.s12),
        child,
      ],
    );
  }
}

class _ClientTicketTile extends StatelessWidget {
  const _ClientTicketTile({required this.ticket});

  final SupportRequest ticket;

  @override
  Widget build(BuildContext context) {
    final requestedAt = ticket.requestedAt;
    final dateLabel = requestedAt == null
        ? 'Data indisponível'
        : DateFormat('dd/MM/yyyy HH:mm').format(requestedAt.toLocal());
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  ticket.subject?.trim().isNotEmpty ?? false
                      ? ticket.subject!
                      : 'Ticket de suporte',
                  style: AppTypography.body,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              _TicketStatusPill(status: ticket.status),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(dateLabel, style: AppTypography.caption),
          if (ticket.message?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              ticket.message!,
              style: AppTypography.bodySmall,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _TicketStatusPill extends StatelessWidget {
  const _TicketStatusPill({required this.status});

  final SupportRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      SupportRequestStatus.open => AppColors.warning,
      SupportRequestStatus.resolved => AppColors.success,
      SupportRequestStatus.unknown => AppColors.textSecondary,
    };
    final label = switch (status) {
      SupportRequestStatus.open => 'Aberto',
      SupportRequestStatus.resolved => 'Resolvido',
      SupportRequestStatus.unknown => 'Estado desconhecido',
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.s8),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(color: color),
      ),
    );
  }
}
