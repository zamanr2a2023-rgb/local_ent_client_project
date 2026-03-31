import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_delete_result.dart';
import '../../domain/entities/trip_package_draft.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_form_sheet.dart';
import '../widgets/trip_package_management_card.dart';

class TripPackageManagementScreen extends ConsumerStatefulWidget {
  const TripPackageManagementScreen({super.key});

  @override
  ConsumerState<TripPackageManagementScreen> createState() =>
      _TripPackageManagementScreenState();
}

class _TripPackageManagementScreenState
    extends ConsumerState<TripPackageManagementScreen> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final packagesAsync = ref.watch(managementTripPackagesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.tripPackageManagementTitle),
        actions: <Widget>[
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: packagesAsync.when(
          data: (packages) => ListView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            children: <Widget>[
              Text(
                l10n.tripPackageManagementHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                'Gerir templates, vagas, minimos de confirmacao e saidas futuras partilhadas.',
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                label: 'Criar pacote',
                onPressed: _isSubmitting ? null : () => _openForm(),
              ),
              const SizedBox(height: AppSpacing.s16),
              if (packages.isEmpty)
                Text(
                  'Ainda nao existem pacotes configurados.',
                  style: AppTypography.body,
                ),
              ...packages.map(
                (package) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: TripPackageManagementCard(
                    package: package,
                    isSubmitting: _isSubmitting,
                    onEdit: () => _openForm(package: package),
                    onToggleActive: () => _toggleActive(package),
                    onArchive: () => _archivePackage(package.id),
                    onDelete: () => _deletePackage(package.id),
                    onCancelDeparture: _cancelDeparture,
                    onPublishMeetingPoint: _publishMeetingPoint,
                  ),
                ),
              ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _TripPackageErrorState(
            message: l10n.tripPackageManagementLoadError,
            onRetry: () => ref.invalidate(managementTripPackagesProvider),
          ),
        ),
      ),
    );
  }

  Future<void> _openForm({TripPackage? package}) async {
    final actorId = ref.read(getCurrentUserIdProvider)() ?? '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => TripPackageFormSheet(
        actorId: actorId,
        package: package,
        isSubmitting: _isSubmitting,
        onSubmit: _savePackage,
        onDelete: package == null ? null : () => _deletePackage(package.id),
      ),
    );
  }

  Future<void> _savePackage(TripPackageDraft draft) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      developer.log(
        'A guardar o template do pacote ${draft.id ?? 'novo'}.',
        name: 'TripPackageManagementScreen.savePackage',
      );
      await ref.read(tripPackageRepositoryProvider).savePackage(draft);
      if (!mounted) {
        return;
      }
      developer.log(
        'Template do pacote guardado com sucesso.',
        name: 'TripPackageManagementScreen.savePackage',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveSuccessLabel)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar o template do pacote.',
        name: 'TripPackageManagementScreen.savePackage',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveErrorLabel)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _toggleActive(TripPackage package) {
    return _savePackage(
      _draftFromPackage(package, isActive: !package.isActive),
    );
  }

  Future<void> _archivePackage(String packageId) async {
    final confirmed = await _confirmAction(
      title: 'Arquivar pacote',
      body:
          'O pacote deixa de aparecer na operacao ativa e fica apenas para consulta administrativa.',
    );
    if (!confirmed) {
      return;
    }
    await _runRepositoryAction(
      action: () => ref
          .read(tripPackageRepositoryProvider)
          .archivePackage(
            packageId,
          ),
      actionLogMessage: 'A arquivar o pacote $packageId.',
      successMessage: 'Pacote arquivado com sucesso.',
      failureLogName: 'TripPackageManagementScreen.archivePackage',
      failureMessage: 'Nao foi possivel arquivar o pacote.',
    );
  }

  Future<bool> _deletePackage(String packageId) async {
    final confirmed = await _confirmAction(
      title: 'Eliminar pacote',
      body: _buildDeleteConfirmationBody(),
    );
    if (!confirmed) {
      return false;
    }
    setState(() {
      _isSubmitting = true;
    });
    try {
      developer.log(
        'A eliminar o pacote $packageId com reconciliacao de historico.',
        name: 'TripPackageManagementScreen.deletePackage',
      );
      final result = await ref
          .read(tripPackageRepositoryProvider)
          .deletePackage(packageId);
      if (!mounted) {
        return true;
      }
      final successMessage = _buildDeleteSuccessMessage(result);
      developer.log(
        successMessage,
        name: 'TripPackageManagementScreen.deletePackage',
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Nao foi possivel eliminar o pacote.',
        name: 'TripPackageManagementScreen.deletePackage',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return false;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nao foi possivel eliminar o pacote.')),
      );
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _cancelDeparture(String departureId) async {
    final confirmed = await _confirmAction(
      title: 'Cancelar saida',
      body:
          'A saida sera cancelada e os clientes afetados deverao receber notificacao e reembolso.',
    );
    if (!confirmed) {
      return;
    }
    await _runRepositoryAction(
      action: () => ref
          .read(tripPackageRepositoryProvider)
          .cancelDeparture(
            departureId,
          ),
      actionLogMessage: 'A cancelar a saida $departureId.',
      successMessage: 'Saida cancelada com sucesso.',
      failureLogName: 'TripPackageManagementScreen.cancelDeparture',
      failureMessage: 'Nao foi possivel cancelar a saida.',
    );
  }

  Future<void> _publishMeetingPoint(String departureId) async {
    final label = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Publicar ponto de encontro'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Descricao do ponto de encontro',
            ),
            autofocus: true,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Publicar'),
            ),
          ],
        );
      },
    );
    if (label == null || label.trim().isEmpty) {
      return;
    }
    await _runRepositoryAction(
      action: () => ref
          .read(tripPackageRepositoryProvider)
          .publishDepartureMeetingPoint(
            departureId: departureId,
            label: label.trim(),
          ),
      actionLogMessage:
          'A publicar o ponto de encontro para a saida $departureId.',
      successMessage: 'Ponto de encontro publicado.',
      failureLogName:
          'TripPackageManagementScreen.publishDepartureMeetingPoint',
      failureMessage: 'Nao foi possivel publicar o ponto de encontro.',
    );
  }

  TripPackageDraft _draftFromPackage(
    TripPackage package, {
    required bool isActive,
  }) {
    return TripPackageDraft(
      id: package.id,
      actorId: ref.read(getCurrentUserIdProvider)() ?? '',
      name: package.name,
      photoUrl: package.photoUrl,
      destinationLabel: package.destinationLabel,
      description: package.description,
      experience: package.experience,
      activities: package.activities,
      includesText: package.includesText,
      excludesText: package.excludesText,
      recommendationsText: package.recommendationsText,
      bookingAdvice: package.bookingAdvice,
      timeZone: package.timeZone,
      operatingWeekdays: package.operatingWeekdays,
      slotDefinitions: package.slotDefinitions,
      pricePerSeat: package.pricePerSeat,
      defaultSeatsTotal: package.defaultSeatsTotal,
      defaultMinimumConfirmedSeats: package.defaultMinimumConfirmedSeats,
      minimumConfirmedSeatsDeadlineOffsetMinutes:
          package.minimumConfirmedSeatsDeadlineOffsetMinutes,
      defaultReminderOffsetMinutes: package.defaultReminderOffsetMinutes,
      meetingPointMode: package.meetingPointMode,
      fixedMeetingPoint: package.fixedMeetingPoint,
      isActive: isActive,
      snapshotVersion: package.snapshotVersion,
      archivedAt: package.archivedAt,
    );
  }

  Future<bool> _confirmAction({
    required String title,
    required String body,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  String _buildDeleteConfirmationBody() {
    return 'O template sera eliminado do catalogo. '
        'As saidas futuras serao canceladas e as reservas futuras afetadas '
        'serao reembolsadas automaticamente. '
        'O historico associado, incluindo viagens ligadas, sera preservado.';
  }

  String _buildDeleteSuccessMessage(TripPackageDeleteResult result) {
    final details = <String>[
      if (result.cancelledDeparturesCount > 0)
        _describeCount(
          count: result.cancelledDeparturesCount,
          singular: 'saida futura cancelada',
          plural: 'saidas futuras canceladas',
        ),
      if (result.refundedBookingsCount > 0)
        _describeCount(
          count: result.refundedBookingsCount,
          singular: 'reserva reembolsada',
          plural: 'reservas reembolsadas',
        ),
    ];
    if (details.isEmpty) {
      return 'Pacote eliminado com sucesso.';
    }
    return 'Pacote eliminado. ${details.join(' e ')}.';
  }

  String _describeCount({
    required int count,
    required String singular,
    required String plural,
  }) {
    final noun = count == 1 ? singular : plural;
    return '$count $noun';
  }

  Future<bool> _runRepositoryAction({
    required Future<void> Function() action,
    required String actionLogMessage,
    required String successMessage,
    required String failureLogName,
    required String failureMessage,
  }) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      developer.log(
        actionLogMessage,
        name: failureLogName,
      );
      await action();
      if (!mounted) {
        return true;
      }
      developer.log(
        successMessage,
        name: failureLogName,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
      return true;
    } catch (error, stackTrace) {
      developer.log(
        failureMessage,
        name: failureLogName,
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return false;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureMessage)),
      );
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}

class _TripPackageErrorState extends StatelessWidget {
  const _TripPackageErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).retryActionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
