import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../providers/manager_operational_trips_provider.dart';

class ManagerTripDetailScreen extends ConsumerStatefulWidget {
  const ManagerTripDetailScreen({required this.tripId, super.key});

  final String tripId;

  @override
  ConsumerState<ManagerTripDetailScreen> createState() =>
      _ManagerTripDetailScreenState();
}

class _ManagerTripDetailScreenState
    extends ConsumerState<ManagerTripDetailScreen> {
  late final TextEditingController _supportNoteController;
  late final TextEditingController _supportStatusController;
  bool _didSeedInitialSupportFields = false;
  bool _isSavingSupport = false;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _supportNoteController = TextEditingController();
    _supportStatusController = TextEditingController();
  }

  @override
  void dispose() {
    _supportNoteController.dispose();
    _supportStatusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tripState = ref.watch(managerTripByIdProvider(widget.tripId));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Viagem ${widget.tripId}')),
      body: SafeArea(
        child: tripState.when(
          data: (trip) {
            if (trip == null) {
              return const Center(
                child: Text(
                  'Viagem não encontrada.',
                  style: AppTypography.body,
                ),
              );
            }
            if (!_didSeedInitialSupportFields) {
              _supportNoteController.text = trip.supportNote ?? '';
              _supportStatusController.text = trip.supportStatus ?? '';
              _didSeedInitialSupportFields = true;
            }
            final clientSupport = trip.clientSupport;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.s24),
              children: [
                Text(
                  '${trip.pickup.address} → ${trip.destination.address}',
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s8),
                if (clientSupport != null)
                  Text(
                    'Cliente: ${clientSupport.displayName} ${clientSupport.phone}'
                        .trim(),
                    style: AppTypography.bodySmall,
                  ),
                const SizedBox(height: AppSpacing.s24),
                const Text('Suporte', style: AppTypography.title),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _supportStatusController,
                  decoration: const InputDecoration(
                    labelText: 'Estado de suporte',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: _supportNoteController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Nota interna',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                if (trip.supportUpdatedAt != null)
                  Text(
                    'Última atualização: ${trip.supportUpdatedAt}',
                    style: AppTypography.bodySmall,
                  ),
                if ((trip.supportUpdatedBy ?? '').isNotEmpty)
                  Text(
                    'Atualizado por: ${trip.supportUpdatedBy}',
                    style: AppTypography.bodySmall,
                  ),
                const SizedBox(height: AppSpacing.s16),
                FilledButton(
                  onPressed: _isSavingSupport
                      ? null
                      : () => _saveSupportUpdate(context),
                  child: _isSavingSupport
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar suporte'),
                ),
                const SizedBox(height: AppSpacing.s12),
                OutlinedButton.icon(
                  onPressed: _isCancelling
                      ? null
                      : () => _openCancelDialog(context),
                  icon: const Icon(Icons.cancel_outlined),
                  label: _isCancelling
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Cancelar viagem (suporte)'),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar detalhe da viagem operacional.',
              name: 'ManagerTripDetailScreen',
              error: error,
              stackTrace: stackTrace,
            );
            return const Center(
              child: Text(
                'Falha ao carregar a viagem.',
                style: AppTypography.body,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _saveSupportUpdate(BuildContext context) async {
    final getCurrentUserId = ref.read(getCurrentUserIdProvider);
    final managerId = getCurrentUserId();
    if (managerId == null || managerId.trim().isEmpty) {
      _showSnackBar('Sessão inválida. Reautentique-se.', isError: true);
      return;
    }
    setState(() => _isSavingSupport = true);
    try {
      await ref.read(updateTripSupportProvider)(
        tripId: widget.tripId,
        supportNote: _supportNoteController.text,
        supportStatus: _supportStatusController.text,
        supportUpdatedBy: managerId,
      );
      if (!mounted) {
        return;
      }
      ref.invalidate(managerOperationalTripsProvider);
      ref.invalidate(managerTripByIdProvider(widget.tripId));
      _showSnackBar('Suporte atualizado.', isError: false);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao atualizar suporte da viagem.',
        name: 'ManagerTripDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        _showSnackBar('Falha ao guardar suporte.', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingSupport = false);
      }
    }
  }

  Future<void> _openCancelDialog(BuildContext context) async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancelar viagem'),
          content: TextField(
            controller: reasonController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Motivo obrigatório'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(reasonController.text),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
    reasonController.dispose();
    final trimmedReason = reason?.trim() ?? '';
    if (trimmedReason.isEmpty) {
      return;
    }
    await _cancelTrip(trimmedReason);
  }

  Future<void> _cancelTrip(String reason) async {
    setState(() => _isCancelling = true);
    try {
      await ref.read(cancelTripByManagerSupportProvider)(
        tripId: widget.tripId,
        reason: reason,
      );
      if (!mounted) {
        return;
      }
      ref.invalidate(managerOperationalTripsProvider);
      ref.invalidate(managerTripByIdProvider(widget.tripId));
      _showSnackBar('Cancelamento enviado com sucesso.', isError: false);
    } catch (error, stackTrace) {
      developer.log(
        'Falha no cancelamento por suporte.',
        name: 'ManagerTripDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        _showSnackBar('Falha ao cancelar viagem.', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isCancelling = false);
      }
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : AppColors.brand,
      ),
    );
  }
}
