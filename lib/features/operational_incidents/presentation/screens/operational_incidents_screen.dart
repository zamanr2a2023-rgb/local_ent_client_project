import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../application/providers/operational_incident_domain_providers.dart';
import '../../domain/entities/operational_distance_evidence.dart';
import '../../domain/entities/operational_incident.dart';
import '../../domain/entities/operational_monitoring_enums.dart';
import '../../domain/entities/operational_reposition_candidate.dart';
import '../formatters/operational_incident_trip_reference_presenter.dart';
import '../providers/operational_incident_providers.dart';
import '../providers/operational_monitoring_config_providers.dart';
import '../widgets/operational_incident_status_badge.dart';
import '../widgets/operational_reposition_approval_sheet.dart';

class OperationalIncidentsScreen extends ConsumerStatefulWidget {
  const OperationalIncidentsScreen({
    this.isManagerView = false,
    super.key,
  });

  final bool isManagerView;

  @override
  ConsumerState<OperationalIncidentsScreen> createState() =>
      _OperationalIncidentsScreenState();
}

class _OperationalIncidentsScreenState
    extends ConsumerState<OperationalIncidentsScreen> {
  bool _isSubmittingApproval = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final incidentsAsync = ref.watch(operationalIncidentsProvider);
    final candidatesAsync = ref.watch(operationalRepositionCandidatesProvider);
    final canReview = ref.watch(operationalIncidentCanReviewProvider);
    final canManageConfig = ref.watch(
      operationalMonitoringConfigCanManageProvider,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.operationalIncidentsTitle),
        actions: <Widget>[
          if (canManageConfig)
            IconButton(
              tooltip: l10n.operationalMonitoringSettingsTitle,
              onPressed: _openOperationalMonitoringSettings,
              icon: const Icon(Icons.tune_outlined),
            ),
          if (canReview)
            IconButton(
              tooltip: l10n.operationalIncidentApproveRepositionTitle,
              onPressed: _isSubmittingApproval
                  ? null
                  : () => _handleApproveReposition(candidatesAsync.valueOrNull),
              icon: const Icon(Icons.alt_route_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: incidentsAsync.when(
          data: (incidents) {
            if (incidents.isEmpty) {
              return Center(
                child: Text(
                  l10n.operationalIncidentsEmptyState,
                  style: AppTypography.body,
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.s24),
              itemCount: incidents.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.s12),
              itemBuilder: (context, index) {
                final incident = incidents[index];
                return _OperationalIncidentCard(
                  incident: incident,
                  onTap: () => _openIncidentDetail(incident.id),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar incidentes operacionais.',
              name: 'OperationalIncidentsScreen',
              error: error,
              stackTrace: stackTrace,
            );
            return Center(
              child: Text(
                l10n.operationalIncidentsLoadError,
                style: AppTypography.body,
              ),
            );
          },
        ),
      ),
    );
  }

  void _openIncidentDetail(String incidentId) {
    Navigator.of(context).pushNamed(
      widget.isManagerView
          ? AppRoutes.managerOperationalIncidentDetail(incidentId)
          : AppRoutes.adminOperationalIncidentDetail(incidentId),
    );
  }

  void _openOperationalMonitoringSettings() {
    Navigator.of(context).pushNamed(
      widget.isManagerView
          ? AppRoutes.managerOperationalMonitoringSettings
          : AppRoutes.adminOperationalMonitoringSettings,
    );
  }

  Future<void> _handleApproveReposition(
    List<OperationalRepositionCandidate>? candidates,
  ) async {
    final l10n = AppLocalizations.of(context);
    final availableCandidates =
        candidates ?? const <OperationalRepositionCandidate>[];
    if (availableCandidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalIncidentNoCandidates)),
      );
      return;
    }
    final draft = await showOperationalRepositionApprovalSheet(
      context: context,
      candidates: availableCandidates,
    );
    if (draft == null) {
      return;
    }
    setState(() {
      _isSubmittingApproval = true;
    });
    try {
      await ref.read(approveOperationalRepositionProvider)(draft);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalIncidentApproveSuccess)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao aprovar reposicionamento operacional.',
        name: 'OperationalIncidentsScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalIncidentApproveError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingApproval = false;
        });
      }
    }
  }
}

class _OperationalIncidentCard extends StatelessWidget {
  const _OperationalIncidentCard({
    required this.incident,
    required this.onTap,
  });

  static const OperationalIncidentTripReferencePresenter
  _tripReferencePresenter = OperationalIncidentTripReferencePresenter();

  final OperationalIncident incident;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final startedAtLabel = DateFormat.yMMMd(
      locale,
    ).add_Hm().format(incident.startedAt.toLocal());
    final duration = DateTime.now().difference(incident.startedAt);
    final kmEvidence = _kmEvidenceForList(incident);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          incident.driverName?.trim().isNotEmpty ?? false
                              ? incident.driverName!
                              : incident.driverId,
                          style: AppTypography.title,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          _incidentTypeLabel(l10n, incident),
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  OperationalIncidentStatusBadge(status: incident.status),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: AppSpacing.s12,
                runSpacing: AppSpacing.s8,
                children: <Widget>[
                  _MetaText(
                    label: l10n.operationalIncidentCurrentStateLabel,
                    value: _stateLabel(l10n, incident.currentState),
                  ),
                  _MetaText(
                    label: l10n.operationalIncidentTripContextLabel,
                    value: _tripReferencePresenter.present(
                      tripId: incident.tripId,
                      noTripLabel: l10n.operationalIncidentNoTripLabel,
                    ),
                  ),
                  _MetaText(
                    label: l10n.operationalIncidentStartedAtLabel,
                    value: startedAtLabel,
                  ),
                  _MetaText(
                    label: l10n.operationalIncidentDurationLabel,
                    value: _formatDuration(l10n, duration),
                  ),
                  _MetaText(
                    label: l10n.operationalIncidentCurrentLocationLabel,
                    value: _formatLocation(incident),
                  ),
                  _MetaText(
                    label: l10n.operationalIncidentKmSummaryLabel,
                    value: _formatKmEvidence(context, kmEvidence),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  OperationalDistanceEvidence _kmEvidenceForList(OperationalIncident incident) {
    if (incident.noTripEvidence.hasAnyValue) {
      return incident.noTripEvidence;
    }
    if (incident.postDropoffEvidence.hasAnyValue) {
      return incident.postDropoffEvidence;
    }
    if (incident.tripEvidence.hasAnyValue) {
      return incident.tripEvidence;
    }
    return incident.totalEvidence;
  }

  String _incidentTypeLabel(
    AppLocalizations l10n,
    OperationalIncident incident,
  ) {
    switch (incident.incidentType) {
      case OperationalIncidentType.activeTripRouteDeviation:
        return l10n.operationalIncidentTypeActiveTrip;
      case OperationalIncidentType.postDropoffUnauthorizedMovement:
        if (incident.subreason == 'abandoned_return_to_base') {
          return l10n.operationalIncidentSubreasonAbandonedReturn;
        }
        if (incident.subreason == 'no_trip_unauthorized_operational_movement') {
          return l10n.operationalIncidentSubreasonNoTripMovement;
        }
        return l10n.operationalIncidentTypeUnauthorizedMovement;
    }
  }

  String _stateLabel(AppLocalizations l10n, OperationalState state) {
    switch (state) {
      case OperationalState.onActiveTrip:
        return l10n.operationalStateOnActiveTrip;
      case OperationalState.postDropoffWaiting:
        return l10n.operationalStatePostDropoffWaiting;
      case OperationalState.returningToBase:
        return l10n.operationalStateReturningToBase;
      case OperationalState.atBase:
        return l10n.operationalStateAtBase;
      case OperationalState.approvedReposition:
        return l10n.operationalStateApprovedReposition;
      case OperationalState.operationalIdle:
        return l10n.operationalStateOperationalIdle;
      case OperationalState.offDuty:
        return l10n.operationalStateOffDuty;
    }
  }

  String _formatDuration(AppLocalizations l10n, Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours <= 0) {
      return l10n.operationalIncidentDurationMinutes(minutes);
    }
    return l10n.operationalIncidentDurationHoursMinutes(hours, minutes);
  }

  String _formatLocation(OperationalIncident incident) {
    return '${incident.latestCoordinates.latitude.toStringAsFixed(5)}, '
        '${incident.latestCoordinates.longitude.toStringAsFixed(5)}';
  }

  String _formatKmEvidence(
    BuildContext context,
    OperationalDistanceEvidence evidence,
  ) {
    final locale = AppLocalizations.of(context).localeName;
    final formatter = NumberFormat('#,##0.0#', locale);
    final expected = evidence.expectedKm;
    final actual = evidence.actualKm;
    final variance = evidence.varianceKm;
    if (expected == null && actual == null && variance == null) {
      return '—';
    }
    final parts = <String>[
      if (expected != null) formatter.format(expected),
      if (actual != null) formatter.format(actual),
    ];
    final summary = parts.isEmpty ? '—' : '${parts.join(' / ')} km';
    if (variance == null) {
      return summary;
    }
    final variancePrefix = variance > 0 ? '+' : '';
    return '$summary · $variancePrefix${formatter.format(variance)} km';
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.s4),
          Text(value, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}
