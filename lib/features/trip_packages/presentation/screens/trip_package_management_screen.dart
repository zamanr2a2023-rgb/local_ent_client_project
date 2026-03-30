import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_availability.dart';
import '../../domain/entities/trip_package_departure_status.dart';
import '../../domain/entities/trip_package_draft.dart';
import '../../domain/entities/trip_package_meeting_point_status.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_form_sheet.dart';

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
                  child: _TripPackageManagementCard(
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
      ),
    );
  }

  Future<void> _savePackage(TripPackageDraft draft) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      await ref.read(tripPackageRepositoryProvider).savePackage(draft);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveSuccessLabel)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar o template do pacote.',
        name: 'TripPackageManagementScreen',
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
      successMessage: 'Pacote arquivado com sucesso.',
      failureLogName: 'TripPackageManagementScreen.archivePackage',
      failureMessage: 'Nao foi possivel arquivar o pacote.',
    );
  }

  Future<void> _deletePackage(String packageId) async {
    final confirmed = await _confirmAction(
      title: 'Eliminar pacote',
      body:
          'Esta operacao so sera aceite se o pacote nao tiver reservas nem saidas futuras.',
    );
    if (!confirmed) {
      return;
    }
    await _runRepositoryAction(
      action: () => ref
          .read(tripPackageRepositoryProvider)
          .deletePackage(
            packageId,
          ),
      successMessage: 'Pacote eliminado com sucesso.',
      failureLogName: 'TripPackageManagementScreen.deletePackage',
      failureMessage: 'Nao foi possivel eliminar o pacote.',
    );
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

  Future<void> _runRepositoryAction({
    required Future<void> Function() action,
    required String successMessage,
    required String failureLogName,
    required String failureMessage,
  }) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      await action();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (error, stackTrace) {
      developer.log(
        failureMessage,
        name: failureLogName,
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureMessage)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}

class _TripPackageManagementCard extends ConsumerWidget {
  const _TripPackageManagementCard({
    required this.package,
    required this.isSubmitting,
    required this.onEdit,
    required this.onToggleActive,
    required this.onArchive,
    required this.onDelete,
    required this.onCancelDeparture,
    required this.onPublishMeetingPoint,
  });

  final TripPackage package;
  final bool isSubmitting;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onArchive;
  final VoidCallback onDelete;
  final ValueChanged<String> onCancelDeparture;
  final ValueChanged<String> onPublishMeetingPoint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final departuresAsync = ref.watch(
      managementTripPackageDeparturesProvider(package.id),
    );
    final locale = Localizations.localeOf(context).toString();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.s12),
              child: Image.network(
                package.photoUrl,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: <Widget>[
                Expanded(child: Text(package.name, style: AppTypography.title)),
                Chip(
                  label: Text(
                    package.isArchived
                        ? 'Arquivado'
                        : package.isActive
                        ? 'Ativo'
                        : 'Desativado',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(package.destinationLabel, style: AppTypography.label),
            const SizedBox(height: AppSpacing.s8),
            Text(package.description, style: AppTypography.bodySmall),
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: <Widget>[
                _InfoTag(
                  label: euroCurrencyFormatter.formatMoney(
                    package.pricePerSeat,
                    locale: locale,
                  ),
                ),
                _InfoTag(label: '${package.defaultSeatsTotal} vagas'),
                _InfoTag(
                  label:
                      'Minimo ${package.defaultMinimumConfirmedSeats} pessoas',
                ),
                _InfoTag(
                  label: package.timeZone == 'Atlantic/Cape_Verde'
                      ? 'Timezone Cabo Verde'
                      : package.timeZone,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: <Widget>[
                OutlinedButton(
                  onPressed: isSubmitting ? null : onEdit,
                  child: const Text('Editar'),
                ),
                OutlinedButton(
                  onPressed: isSubmitting ? null : onToggleActive,
                  child: Text(package.isActive ? 'Desativar' : 'Ativar'),
                ),
                OutlinedButton(
                  onPressed: isSubmitting ? null : onArchive,
                  child: const Text('Arquivar'),
                ),
                OutlinedButton(
                  onPressed: isSubmitting ? null : onDelete,
                  child: const Text('Eliminar'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            Text('Saidas futuras', style: AppTypography.title),
            const SizedBox(height: AppSpacing.s8),
            departuresAsync.when(
              data: (departures) {
                if (departures.isEmpty) {
                  return const Text(
                    'Sem saidas materializadas.',
                    style: AppTypography.bodySmall,
                  );
                }
                return Column(
                  children: departures
                      .map(
                        (departure) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.s12,
                          ),
                          child: _ManagementDepartureTile(
                            departure: departure,
                            onCancel: isSubmitting
                                ? null
                                : () => onCancelDeparture(departure.id),
                            onPublishMeetingPoint: isSubmitting
                                ? null
                                : () => onPublishMeetingPoint(departure.id),
                          ),
                        ),
                      )
                      .toList(growable: false),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.s12),
                child: LinearProgressIndicator(),
              ),
              error: (error, stackTrace) => const Text(
                'Nao foi possivel carregar as saidas.',
                style: AppTypography.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagementDepartureTile extends StatelessWidget {
  const _ManagementDepartureTile({
    required this.departure,
    required this.onCancel,
    required this.onPublishMeetingPoint,
  });

  final TripPackageDeparture departure;
  final VoidCallback? onCancel;
  final VoidCallback? onPublishMeetingPoint;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final availability = departure.availabilityAt(DateTime.now());
    final meetingPointLabel = switch (departure.meetingPointStatus) {
      TripPackageMeetingPointStatus.pending => 'Por publicar',
      TripPackageMeetingPointStatus.published =>
        departure.meetingPoint?.label ?? 'Publicado',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        color: AppColors.brandContainer,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  DateFormat(
                    'dd/MM/yyyy HH:mm',
                    locale,
                  ).format(departure.startsAt.toLocal()),
                  style: AppTypography.title,
                ),
              ),
              Chip(
                label: Text(
                  '${_statusLabel(departure.status)} · ${_availabilityLabel(availability)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '${departure.seatsBooked}/${departure.seatsTotal} lugares reservados',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'Minimo: ${departure.minimumConfirmedSeats} · Ponto de encontro: $meetingPointLabel',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.s8),
            child: LinearProgressIndicator(
              value: departure.occupancyRatio.clamp(0, 1),
              minHeight: 8,
              backgroundColor: AppColors.surface,
              valueColor: AlwaysStoppedAnimation<Color>(
                availability == TripPackageDepartureAvailability.soldOut
                    ? AppColors.error
                    : AppColors.brand,
              ),
            ),
          ),
          if (departure.isSubjectToConfirmation) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            const Text(
              'Saida sujeita a confirmacao.',
              style: AppTypography.caption,
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              OutlinedButton(
                onPressed:
                    departure.status == TripPackageDepartureStatus.cancelled
                    ? null
                    : onCancel,
                child: const Text('Cancelar saida'),
              ),
              OutlinedButton(
                onPressed:
                    departure.meetingPointStatus ==
                        TripPackageMeetingPointStatus.published
                    ? null
                    : onPublishMeetingPoint,
                child: const Text('Publicar ponto de encontro'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusLabel(TripPackageDepartureStatus status) {
    return switch (status) {
      TripPackageDepartureStatus.scheduled => 'Agendada',
      TripPackageDepartureStatus.cancelled => 'Cancelada',
      TripPackageDepartureStatus.completed => 'Concluida',
    };
  }

  String _availabilityLabel(TripPackageDepartureAvailability availability) {
    return switch (availability) {
      TripPackageDepartureAvailability.open => 'Disponivel',
      TripPackageDepartureAvailability.soldOut => 'Esgotado',
      TripPackageDepartureAvailability.closed => 'Fechado',
    };
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.brandContainer,
        borderRadius: BorderRadius.circular(AppSpacing.s24),
      ),
      child: Text(label, style: AppTypography.caption),
    );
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
