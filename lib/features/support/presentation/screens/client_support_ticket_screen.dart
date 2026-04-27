import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../application/providers/support_domain_providers.dart';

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
  bool _isSubmitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pedido de suporte')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Abra um ticket com a equipa de suporte.',
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s8),
                const Text(
                  'Descreva o problema de forma objetiva. A equipa acompanha cada pedido como um ticket separado.',
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.s24),
                TextFormField(
                  controller: _subjectController,
                  enabled: !_isSubmitting,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Assunto',
                    hintText: 'Ex.: Ajuda com uma viagem',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  controller: _messageController,
                  enabled: !_isSubmitting,
                  maxLength: 1000,
                  minLines: 5,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    hintText:
                        'Explique o que aconteceu e indique referências úteis.',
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
                  label: _isSubmitting ? 'A enviar...' : 'Abrir ticket',
                  onPressed: _isSubmitting ? null : _submitTicket,
                ),
              ],
            ),
          ),
        ),
      ),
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
      await Navigator.of(context).maybePop();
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
