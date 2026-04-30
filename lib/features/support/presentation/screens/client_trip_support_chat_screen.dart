import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../chat/application/providers/chat_domain_providers.dart';
import '../../../chat/presentation/screens/shared_chat_thread_screen.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';

class ClientTripSupportChatScreen extends ConsumerStatefulWidget {
  const ClientTripSupportChatScreen({super.key});

  @override
  ConsumerState<ClientTripSupportChatScreen> createState() =>
      _ClientTripSupportChatScreenState();
}

class _ClientTripSupportChatScreenState
    extends ConsumerState<ClientTripSupportChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  String? _requestId;
  String? _threadId;
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(currentTripProvider);
    if (trip == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.s24),
            child: Text(
              'Sem viagem ativa para contactar o suporte.',
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final threadId = _threadId;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Suporte da viagem')),
      body: SafeArea(
        child: Column(
          children: [
            _TripSupportContext(
              pickup: trip.pickup.address,
              destination: trip.destination.address,
              driver: trip.participants.driverSummary?.displayName,
              vehicle: trip.participants.vehicleSummary?.plate,
            ),
            Expanded(
              child: threadId == null
                  ? const _PendingTicketState()
                  : SharedChatThreadScreen(
                      threadId: threadId,
                      emptyTitle: 'Suporte da viagem',
                      emptyDescription:
                          'A equipa de suporte responde nesta conversa.',
                      readOnly: false,
                      onSend: (body) => _sendMessage(body, trip.id),
                    ),
            ),
            if (threadId == null)
              _InitialComposer(
                controller: _messageController,
                isSending: _isSending,
                onSend: () => _sendInitialMessage(trip.id),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendInitialMessage(String tripId) async {
    await _sendMessage(_messageController.text, tripId);
    _messageController.clear();
  }

  Future<void> _sendMessage(String body, String tripId) async {
    final normalizedBody = body.trim();
    if (normalizedBody.isEmpty || _isSending) {
      return;
    }
    setState(() => _isSending = true);
    try {
      final clientMessageId = ref
          .read(firestoreServiceProvider)
          .generateDocumentId('chatThreads/support_pending/chatMessages');
      final result = await ref.read(sendSupportTicketMessageProvider)(
        body: normalizedBody,
        clientMessageId: clientMessageId,
        requestId: _requestId,
        tripId: _requestId == null ? tripId : null,
      );
      developer.log(
        'Mensagem de suporte da viagem enviada. requestId=${result.requestId}.',
        name: 'ClientTripSupportChatScreen',
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _requestId = result.requestId;
        _threadId = result.threadId;
      });
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao enviar mensagem de suporte da viagem.',
        name: 'ClientTripSupportChatScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível enviar a mensagem ao suporte.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }
}

class _TripSupportContext extends StatelessWidget {
  const _TripSupportContext({
    required this.pickup,
    required this.destination,
    required this.driver,
    required this.vehicle,
  });

  final String pickup;
  final String destination;
  final String? driver;
  final String? vehicle;

  @override
  Widget build(BuildContext context) {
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
          const Text(
            'Ticket ligado à viagem atual',
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text('Recolha: $pickup', style: AppTypography.bodySmall),
          const SizedBox(height: AppSpacing.s4),
          Text('Destino: $destination', style: AppTypography.bodySmall),
          if (driver?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: AppSpacing.s4),
            Text('Motorista: $driver', style: AppTypography.bodySmall),
          ],
          if (vehicle?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: AppSpacing.s4),
            Text('Viatura: $vehicle', style: AppTypography.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _PendingTicketState extends StatelessWidget {
  const _PendingTicketState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.s24),
        child: Text(
          'Escreva a primeira mensagem para abrir um ticket com o suporte.',
          style: AppTypography.body,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _InitialComposer extends StatelessWidget {
  const _InitialComposer({
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;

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
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isSending,
                maxLength: 1000,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Escrever mensagem para o suporte',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            FilledButton(
              onPressed: isSending ? null : onSend,
              child: isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Enviar'),
            ),
          ],
        ),
      ),
    );
  }
}
