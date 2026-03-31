import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_availability.dart';
import '../../domain/entities/trip_package_departure_status.dart';
import '../../domain/entities/trip_package_meeting_point_status.dart';
import '../providers/trip_package_providers.dart';
import 'trip_package_cover_image.dart';
import 'trip_package_info_tag.dart';

enum _TripPackageAction {
  toggleActive,
  archive,
  delete,
}

enum _TripPackageDepartureAction {
  cancel,
  publishMeetingPoint,
}

class TripPackageManagementCard extends ConsumerWidget {
  const TripPackageManagementCard({
    required this.package,
    required this.isSubmitting,
    required this.onEdit,
    required this.onToggleActive,
    required this.onArchive,
    required this.onDelete,
    required this.onCancelDeparture,
    required this.onPublishMeetingPoint,
    super.key,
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
            Stack(
              children: <Widget>[
                TripPackageCoverImage(
                  imageUrl: package.photoUrl,
                  height: 160,
                  width: double.infinity,
                ),
                Positioned(
                  top: AppSpacing.s12,
                  left: AppSpacing.s12,
                  child: _StatusBadge(
                    label: package.isArchived
                        ? 'Arquivado'
                        : package.isActive
                        ? 'Ativo'
                        : 'Desativado',
                  ),
                ),
                Positioned(
                  top: AppSpacing.s8,
                  right: AppSpacing.s8,
                  child: PopupMenuButton<_TripPackageAction>(
                    key: ValueKey<String>(
                      'trip_package_package_actions_${package.id}',
                    ),
                    padding: EdgeInsets.zero,
                    onSelected: (value) => _handlePackageAction(value),
                    icon: const _PackageCoverActionsIcon(),
                    itemBuilder: (context) =>
                        <PopupMenuEntry<_TripPackageAction>>[
                          PopupMenuItem<_TripPackageAction>(
                            value: _TripPackageAction.toggleActive,
                            child: Text(
                              package.isActive ? 'Desativar' : 'Ativar',
                            ),
                          ),
                          const PopupMenuItem<_TripPackageAction>(
                            value: _TripPackageAction.archive,
                            child: Text('Arquivar'),
                          ),
                          const PopupMenuItem<_TripPackageAction>(
                            value: _TripPackageAction.delete,
                            child: Text('Eliminar'),
                          ),
                        ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            Text(package.name, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s4),
            Text(package.destinationLabel, style: AppTypography.label),
            const SizedBox(height: AppSpacing.s8),
            Text(
              package.description,
              style: AppTypography.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: <Widget>[
                TripPackageInfoTag(
                  label: euroCurrencyFormatter.formatMoney(
                    package.pricePerSeat,
                    locale: locale,
                  ),
                ),
                TripPackageInfoTag(label: '${package.defaultSeatsTotal} vagas'),
                TripPackageInfoTag(
                  label:
                      'Minimo ${package.defaultMinimumConfirmedSeats} pessoas',
                ),
                TripPackageInfoTag(
                  label: package.timeZone == 'Atlantic/Cape_Verde'
                      ? 'Timezone Cabo Verde'
                      : package.timeZone,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            departuresAsync.when(
              data: (departures) {
                final sortedDepartures = _sortDepartures(departures);
                final previewDepartures = sortedDepartures.take(2).toList();
                final openCount = sortedDepartures
                    .where(
                      (departure) =>
                          departure.availabilityAt(DateTime.now()) ==
                          TripPackageDepartureAvailability.open,
                    )
                    .length;
                final pendingMeetingPointsCount = sortedDepartures
                    .where(
                      (departure) =>
                          departure.meetingPointStatus ==
                          TripPackageMeetingPointStatus.pending,
                    )
                    .length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _ManagementSummaryPanel(
                      departuresCount: sortedDepartures.length,
                      openCount: openCount,
                      pendingMeetingPointsCount: pendingMeetingPointsCount,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: FilledButton(
                            onPressed: isSubmitting ? null : onEdit,
                            child: const Text('Editar pacote'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: OutlinedButton(
                            key: ValueKey<String>(
                              'trip_package_manage_departures_${package.id}',
                            ),
                            onPressed: isSubmitting || sortedDepartures.isEmpty
                                ? null
                                : () => _openDepartureManagementSheet(
                                    context,
                                    sortedDepartures,
                                  ),
                            child: Text(
                              sortedDepartures.isEmpty
                                  ? 'Sem saidas'
                                  : _manageDeparturesLabel(
                                      sortedDepartures.length,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (previewDepartures.isEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.s16),
                      const Text(
                        'Sem saidas materializadas.',
                        style: AppTypography.bodySmall,
                      ),
                    ] else ...<Widget>[
                      const SizedBox(height: AppSpacing.s16),
                      Text('Proximas saidas', style: AppTypography.title),
                      const SizedBox(height: AppSpacing.s8),
                      ...previewDepartures.map(
                        (departure) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.s8,
                          ),
                          child: _TripPackageDeparturePreviewTile(
                            departure: departure,
                          ),
                        ),
                      ),
                      if (sortedDepartures.length > previewDepartures.length)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: isSubmitting
                                ? null
                                : () => _openDepartureManagementSheet(
                                    context,
                                    sortedDepartures,
                                  ),
                            child: Text(
                              'Ver mais ${sortedDepartures.length - previewDepartures.length}',
                            ),
                          ),
                        ),
                    ],
                  ],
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

  void _handlePackageAction(_TripPackageAction action) {
    switch (action) {
      case _TripPackageAction.toggleActive:
        onToggleActive();
        return;
      case _TripPackageAction.archive:
        onArchive();
        return;
      case _TripPackageAction.delete:
        onDelete();
        return;
    }
  }

  List<TripPackageDeparture> _sortDepartures(
    List<TripPackageDeparture> departures,
  ) {
    final sortedDepartures = List<TripPackageDeparture>.of(departures);
    sortedDepartures.sort(
      (first, second) => first.startsAt.compareTo(second.startsAt),
    );
    return sortedDepartures;
  }

  String _manageDeparturesLabel(int count) {
    final noun = count == 1 ? 'saida' : 'saidas';
    return 'Gerir $count $noun';
  }

  Future<void> _openDepartureManagementSheet(
    BuildContext context,
    List<TripPackageDeparture> departures,
  ) {
    developer.log(
      'A abrir a gestao de saidas do pacote ${package.id}.',
      name: 'TripPackageManagementCard',
    );
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.s24),
        ),
      ),
      builder: (context) {
        return _TripPackageDepartureManagementSheet(
          packageName: package.name,
          departures: departures,
          isSubmitting: isSubmitting,
          onCancelDeparture: onCancelDeparture,
          onPublishMeetingPoint: onPublishMeetingPoint,
        );
      },
    );
  }
}

class _ManagementSummaryPanel extends StatelessWidget {
  const _ManagementSummaryPanel({
    required this.departuresCount,
    required this.openCount,
    required this.pendingMeetingPointsCount,
  });

  final int departuresCount;
  final int openCount;
  final int pendingMeetingPointsCount;

  @override
  Widget build(BuildContext context) {
    final departuresNoun = departuresCount == 1 ? 'saida' : 'saidas';
    final openNoun = openCount == 1 ? 'aberta' : 'abertas';
    final meetingPointNoun = pendingMeetingPointsCount == 1
        ? 'ponto por publicar'
        : 'pontos por publicar';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Resumo operacional', style: AppTypography.label),
          const SizedBox(height: AppSpacing.s4),
          Text(
            '$departuresCount $departuresNoun futuras · $openCount $openNoun · $pendingMeetingPointsCount $meetingPointNoun',
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TripPackageDeparturePreviewTile extends StatelessWidget {
  const _TripPackageDeparturePreviewTile({
    required this.departure,
  });

  final TripPackageDeparture departure;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final availability = departure.availabilityAt(DateTime.now());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            DateFormat(
              'dd/MM/yyyy · HH:mm',
              locale,
            ).format(departure.startsAt.toLocal()),
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s8),
          _StatusBadge(
            label:
                '${_statusLabel(departure.status)} · ${_availabilityLabel(availability)}',
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '${departure.seatsBooked}/${departure.seatsTotal} lugares reservados',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'Ponto de encontro: ${_meetingPointLabel(departure)}',
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

class _TripPackageDepartureManagementSheet extends StatelessWidget {
  const _TripPackageDepartureManagementSheet({
    required this.packageName,
    required this.departures,
    required this.isSubmitting,
    required this.onCancelDeparture,
    required this.onPublishMeetingPoint,
  });

  final String packageName;
  final List<TripPackageDeparture> departures;
  final bool isSubmitting;
  final ValueChanged<String> onCancelDeparture;
  final ValueChanged<String> onPublishMeetingPoint;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (context, controller) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s24,
            AppSpacing.s16,
            AppSpacing.s24,
            AppSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: AppSpacing.s40,
                  height: AppSpacing.s4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppSpacing.s24),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(packageName, style: AppTypography.headline),
              const SizedBox(height: AppSpacing.s4),
              Text(
                '${departures.length} saidas futuras para gerir.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: AppSpacing.s16),
              Expanded(
                child: ListView.separated(
                  key: const Key('trip_package_departure_management_sheet'),
                  controller: controller,
                  itemCount: departures.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.s12),
                  itemBuilder: (context, index) {
                    final departure = departures[index];
                    return _ManagedTripPackageDepartureTile(
                      departure: departure,
                      isSubmitting: isSubmitting,
                      onCancel: () => onCancelDeparture(departure.id),
                      onPublishMeetingPoint: () =>
                          onPublishMeetingPoint(departure.id),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ManagedTripPackageDepartureTile extends StatelessWidget {
  const _ManagedTripPackageDepartureTile({
    required this.departure,
    required this.isSubmitting,
    required this.onCancel,
    required this.onPublishMeetingPoint,
  });

  final TripPackageDeparture departure;
  final bool isSubmitting;
  final VoidCallback onCancel;
  final VoidCallback onPublishMeetingPoint;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final availability = departure.availabilityAt(DateTime.now());
    final canCancel =
        departure.status != TripPackageDepartureStatus.cancelled &&
        !isSubmitting;
    final canPublishMeetingPoint =
        departure.meetingPointStatus == TripPackageMeetingPointStatus.pending &&
        !isSubmitting;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.brandContainer,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            DateFormat(
              'dd/MM/yyyy · HH:mm',
              locale,
            ).format(departure.startsAt.toLocal()),
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            departure.slotLabel,
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              _StatusBadge(
                label:
                    '${_statusLabel(departure.status)} · ${_availabilityLabel(availability)}',
              ),
              if (canCancel || canPublishMeetingPoint)
                PopupMenuButton<_TripPackageDepartureAction>(
                  onSelected: (value) {
                    switch (value) {
                      case _TripPackageDepartureAction.cancel:
                        onCancel();
                        return;
                      case _TripPackageDepartureAction.publishMeetingPoint:
                        onPublishMeetingPoint();
                        return;
                    }
                  },
                  itemBuilder: (context) =>
                      <PopupMenuEntry<_TripPackageDepartureAction>>[
                        if (canPublishMeetingPoint)
                          const PopupMenuItem<_TripPackageDepartureAction>(
                            value:
                                _TripPackageDepartureAction.publishMeetingPoint,
                            child: Text('Publicar ponto de encontro'),
                          ),
                        if (canCancel)
                          const PopupMenuItem<_TripPackageDepartureAction>(
                            value: _TripPackageDepartureAction.cancel,
                            child: Text('Cancelar saida'),
                          ),
                      ],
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
            'Minimo: ${departure.minimumConfirmedSeats} · Ponto de encontro: ${_meetingPointLabel(departure)}',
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
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s24),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(label, style: AppTypography.caption),
    );
  }
}

class _PackageCoverActionsIcon extends StatelessWidget {
  const _PackageCoverActionsIcon();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: const SizedBox(
        width: 40,
        height: 40,
        child: Icon(
          Icons.more_horiz_rounded,
          color: AppColors.textPrimary,
          size: 20,
        ),
      ),
    );
  }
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

String _meetingPointLabel(TripPackageDeparture departure) {
  return switch (departure.meetingPointStatus) {
    TripPackageMeetingPointStatus.pending => 'Por publicar',
    TripPackageMeetingPointStatus.published =>
      departure.meetingPoint?.label ?? 'Publicado',
  };
}
