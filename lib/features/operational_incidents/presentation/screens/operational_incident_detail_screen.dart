import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/ui/components/app_bottom_sheet.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../application/providers/operational_incident_domain_providers.dart';
import '../../domain/entities/operational_incident.dart';
import '../../domain/entities/operational_incident_event.dart';
import '../../domain/entities/operational_movement_approval.dart';
import '../../domain/entities/operational_monitoring_enums.dart';
import '../formatters/operational_incident_trip_reference_presenter.dart';
import '../providers/operational_incident_providers.dart';
import '../widgets/operational_incident_evidence_card.dart';
import '../widgets/operational_incident_map_card.dart';
import '../widgets/operational_incident_review_sheet.dart';
import '../widgets/operational_incident_status_badge.dart';

class OperationalIncidentDetailScreen extends ConsumerStatefulWidget {
  const OperationalIncidentDetailScreen({
    required this.incidentId,
    this.isManagerView = false,
    super.key,
  });

  final String incidentId;
  final bool isManagerView;

  @override
  ConsumerState<OperationalIncidentDetailScreen> createState() =>
      _OperationalIncidentDetailScreenState();
}

class _OperationalIncidentDetailScreenState
    extends ConsumerState<OperationalIncidentDetailScreen> {
  bool _isSubmittingAction = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final incidentAsync = ref.watch(
      operationalIncidentProvider(widget.incidentId),
    );
    final eventsAsync = ref.watch(
      operationalIncidentEventsProvider(widget.incidentId),
    );
    final approvalAsync = ref.watch(
      operationalIncidentApprovalProvider(widget.incidentId),
    );
    final canReview = ref.watch(operationalIncidentCanReviewProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.operationalIncidentDetailTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.operationalIncidentInfoAction,
            onPressed: _showIncidentInfoSheet,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: incidentAsync.when(
          data: (incident) {
            if (incident == null) {
              return Center(
                child: Text(
                  l10n.operationalIncidentNotFound,
                  style: AppTypography.body,
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _HeaderSection(incident: incident),
                  const SizedBox(height: AppSpacing.s16),
                  OperationalIncidentMapCard(
                    expectedPolyline: incident.expectedPolyline,
                    actualPathSamples: incident.actualPathSamples,
                    origin: incident.originCoordinates,
                    latest: incident.latestCoordinates,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  _TimelineSection(incident: incident),
                  if (_hasDecisionNotes(incident)) ...<Widget>[
                    const SizedBox(height: AppSpacing.s16),
                    _DecisionNotesSection(incident: incident),
                  ],
                  const SizedBox(height: AppSpacing.s16),
                  OperationalIncidentEvidenceCard(
                    title: l10n.operationalIncidentTripEvidenceTitle,
                    evidence: incident.tripEvidence,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  OperationalIncidentEvidenceCard(
                    title: l10n.operationalIncidentPostDropoffEvidenceTitle,
                    evidence: incident.postDropoffEvidence,
                  ),
                  if (incident.noTripEvidence.hasAnyValue) ...<Widget>[
                    const SizedBox(height: AppSpacing.s12),
                    OperationalIncidentEvidenceCard(
                      title: l10n.operationalIncidentNoTripEvidenceTitle,
                      evidence: incident.noTripEvidence,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s12),
                  OperationalIncidentEvidenceCard(
                    title: l10n.operationalIncidentTotalEvidenceTitle,
                    evidence: incident.totalEvidence,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  approvalAsync.when(
                    data: (approval) => _ApprovalSection(approval: approval),
                    loading: () => const SizedBox.shrink(),
                    error: (error, stackTrace) {
                      developer.log(
                        'Falha ao carregar aprovação operacional.',
                        name: 'OperationalIncidentDetailScreen',
                        error: error,
                        stackTrace: stackTrace,
                      );
                      return const SizedBox.shrink();
                    },
                  ),
                  if (canReview) ...<Widget>[
                    const SizedBox(height: AppSpacing.s16),
                    _ReviewActionsSection(
                      isLoading: _isSubmittingAction,
                      onAcknowledge: () => _handleReviewAction(
                        incident,
                        OperationalIncidentReviewAction.acknowledge,
                      ),
                      onApprove: () => _handleReviewAction(
                        incident,
                        OperationalIncidentReviewAction.approveException,
                      ),
                      onDismiss: () => _handleReviewAction(
                        incident,
                        OperationalIncidentReviewAction.dismiss,
                      ),
                      onConfirm: () => _handleReviewAction(
                        incident,
                        OperationalIncidentReviewAction.confirm,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s16),
                  _EventsSection(eventsAsync: eventsAsync),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar detalhe do incidente operacional.',
              name: 'OperationalIncidentDetailScreen',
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

  Future<void> _handleReviewAction(
    OperationalIncident incident,
    OperationalIncidentReviewAction action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final request = await showOperationalIncidentReviewSheet(
      context: context,
      incident: incident,
      action: action,
    );
    if (request == null) {
      return;
    }
    setState(() {
      _isSubmittingAction = true;
    });
    try {
      await ref.read(reviewOperationalIncidentProvider)(request);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalIncidentReviewSuccess)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao rever incidente operacional.',
        name: 'OperationalIncidentDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalIncidentReviewError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingAction = false;
        });
      }
    }
  }

  bool _hasDecisionNotes(OperationalIncident incident) {
    final resolutionReason = incident.resolutionReason?.trim();
    final reviewNote = incident.reviewNote?.trim();
    return (resolutionReason != null && resolutionReason.isNotEmpty) ||
        (reviewNote != null && reviewNote.isNotEmpty);
  }

  Future<void> _showIncidentInfoSheet() {
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet.show(
      context: context,
      title: l10n.operationalIncidentInfoTitle,
      description: l10n.operationalIncidentInfoDescription,
      primaryActionLabel: l10n.operationalIncidentInfoDismissAction,
      onPrimaryAction: () => Navigator.of(context).pop(),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.incident});

  static const OperationalIncidentTripReferencePresenter
  _tripReferencePresenter = OperationalIncidentTripReferencePresenter();

  final OperationalIncident incident;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatter = DateFormat.yMMMd(l10n.localeName).add_Hm();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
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
              _HeaderValue(
                label: l10n.operationalIncidentCurrentStateLabel,
                value: _stateLabel(l10n, incident.currentState),
              ),
              _HeaderValue(
                label: l10n.operationalIncidentVehicleLabel,
                value: _vehicleLabel(l10n, incident),
              ),
              _HeaderValue(
                label: l10n.operationalIncidentTripContextLabel,
                value: _tripContextLabel(l10n, incident),
              ),
              _HeaderValue(
                label: l10n.operationalIncidentOperationalWindowLabel,
                value: _windowTypeLabel(l10n, incident.operationalWindowType),
              ),
              _HeaderValue(
                label: l10n.operationalIncidentCurrentLocationLabel,
                value: formatter.format(incident.latestCoordinates.recordedAt),
              ),
              _HeaderValue(
                label: l10n.operationalIncidentCoordinatesLabel,
                value: _coordinatesLabel(incident),
              ),
            ],
          ),
        ],
      ),
    );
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

  String _vehicleLabel(AppLocalizations l10n, OperationalIncident incident) {
    final plate = incident.vehiclePlate?.trim();
    if (plate != null && plate.isNotEmpty) {
      return plate;
    }
    return l10n.operationalIncidentNoVehicleLabel;
  }

  String _tripContextLabel(
    AppLocalizations l10n,
    OperationalIncident incident,
  ) {
    return _tripReferencePresenter.present(
      tripId: incident.tripId,
      noTripLabel: l10n.operationalIncidentNoTripLabel,
    );
  }

  String _windowTypeLabel(
    AppLocalizations l10n,
    OperationalWindowType type,
  ) {
    switch (type) {
      case OperationalWindowType.activeTrip:
        return l10n.operationalIncidentWindowActiveTrip;
      case OperationalWindowType.postDropoff:
        return l10n.operationalIncidentWindowPostDropoff;
      case OperationalWindowType.noTripOperational:
        return l10n.operationalIncidentWindowNoTripOperational;
    }
  }

  String _coordinatesLabel(OperationalIncident incident) {
    return '${incident.latestCoordinates.latitude.toStringAsFixed(5)}, '
        '${incident.latestCoordinates.longitude.toStringAsFixed(5)}';
  }
}

class _HeaderValue extends StatelessWidget {
  const _HeaderValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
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

class _TimelineSection extends StatelessWidget {
  const _TimelineSection({required this.incident});

  final OperationalIncident incident;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final formatter = DateFormat.yMMMd(locale).add_Hm();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.operationalIncidentTimelineTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          _TimelineRow(
            label: l10n.operationalIncidentStartedAtLabel,
            value: formatter.format(incident.startedAt.toLocal()),
          ),
          _TimelineRow(
            label: l10n.operationalIncidentTripStartedAtLabel,
            value: _optionalDate(
              formatter,
              incident.tripStartedAt,
              fallbackLabel: l10n.operationalIncidentNoDataLabel,
            ),
          ),
          _TimelineRow(
            label: l10n.operationalIncidentDropoffAtLabel,
            value: _optionalDate(
              formatter,
              incident.dropoffAt,
              fallbackLabel: l10n.operationalIncidentNoDataLabel,
            ),
          ),
          _TimelineRow(
            label: l10n.operationalIncidentPostDropoffWindowLabel,
            value: _optionalDate(
              formatter,
              incident.postDropoffWindowStartedAt,
              fallbackLabel: l10n.operationalIncidentNoDataLabel,
            ),
          ),
          _TimelineRow(
            label: l10n.operationalIncidentResolvedAtLabel,
            value: _optionalDate(
              formatter,
              incident.resolvedAt,
              fallbackLabel: l10n.operationalIncidentOpenLabel,
            ),
          ),
        ],
      ),
    );
  }

  String _optionalDate(
    DateFormat formatter,
    DateTime? value, {
    required String fallbackLabel,
  }) {
    if (value == null) {
      return fallbackLabel;
    }
    return formatter.format(value.toLocal());
  }
}

class _DecisionNotesSection extends StatelessWidget {
  const _DecisionNotesSection({required this.incident});

  final OperationalIncident incident;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resolutionReason = incident.resolutionReason?.trim();
    final reviewNote = incident.reviewNote?.trim();
    final hasResolutionReason =
        resolutionReason != null && resolutionReason.isNotEmpty;
    final hasReviewNote = reviewNote != null && reviewNote.isNotEmpty;
    final resolutionReasonValue = resolutionReason ?? '';
    final resolutionReasonText = hasResolutionReason
        ? _resolutionReasonLabel(l10n, resolutionReasonValue)
        : '';
    final reviewNoteText = reviewNote ?? '';
    if (!hasResolutionReason && !hasReviewNote) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.operationalIncidentDecisionNotesTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          if (hasResolutionReason)
            _TimelineRow(
              label: l10n.operationalIncidentResolutionReasonLabel,
              value: resolutionReasonText,
            ),
          if (hasReviewNote)
            _TimelineRow(
              label: l10n.operationalIncidentReviewNoteLabel,
              value: reviewNoteText,
            ),
        ],
      ),
    );
  }

  String _resolutionReasonLabel(AppLocalizations l10n, String value) {
    switch (value) {
      case 'dismissed_by_reviewer':
        return l10n.operationalIncidentResolutionDismissedByReviewer;
      case 'confirmed_by_reviewer':
        return l10n.operationalIncidentResolutionConfirmedByReviewer;
      case 'approved_exception':
        return l10n.operationalIncidentResolutionApprovedException;
      case 'returned_to_compliant_path':
        return l10n.operationalIncidentResolutionReturnedToCompliantPath;
      case 'entered_waiting_zone':
        return l10n.operationalIncidentResolutionEnteredWaitingZone;
      case 'entered_base':
        return l10n.operationalIncidentResolutionEnteredBase;
      case 'entered_service_geofence':
        return l10n.operationalIncidentResolutionEnteredServiceGeofence;
      case 'next_assignment_started':
        return l10n.operationalIncidentResolutionNextAssignmentStarted;
      case 'approval_became_active':
        return l10n.operationalIncidentResolutionApprovalBecameActive;
      case 'went_off_duty':
        return l10n.operationalIncidentResolutionWentOffDuty;
      case 'monitoring_suppressed_due_to_stale_telemetry':
        return l10n.operationalIncidentResolutionStaleTelemetry;
      default:
        return _humanizeTechnicalLabel(value);
    }
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: Text(label, style: AppTypography.bodySmall)),
          const SizedBox(width: AppSpacing.s12),
          Flexible(
            child: Text(
              value,
              style: AppTypography.bodySmall,
              textAlign: TextAlign.right,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalSection extends StatelessWidget {
  const _ApprovalSection({required this.approval});

  final OperationalMovementApproval? approval;

  @override
  Widget build(BuildContext context) {
    if (approval == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final formatter = DateFormat.yMMMd(l10n.localeName).add_Hm();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.operationalIncidentLinkedApprovalTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          _TimelineRow(
            label: l10n.operationalIncidentReasonFieldLabel,
            value: approval!.reason,
          ),
          _TimelineRow(
            label: l10n.operationalIncidentExpiryFieldLabel,
            value: formatter.format(approval!.expiresAt.toLocal()),
          ),
          _TimelineRow(
            label: l10n.operationalIncidentStatusLabel,
            value: _approvalStatusLabel(l10n, approval!.status),
          ),
        ],
      ),
    );
  }

  String _approvalStatusLabel(
    AppLocalizations l10n,
    OperationalApprovalStatus status,
  ) {
    switch (status) {
      case OperationalApprovalStatus.active:
        return l10n.operationalIncidentApprovalStatusActive;
      case OperationalApprovalStatus.expired:
        return l10n.operationalIncidentApprovalStatusExpired;
      case OperationalApprovalStatus.completed:
        return l10n.operationalIncidentApprovalStatusCompleted;
      case OperationalApprovalStatus.revoked:
        return l10n.operationalIncidentApprovalStatusRevoked;
    }
  }
}

class _ReviewActionsSection extends StatelessWidget {
  const _ReviewActionsSection({
    required this.isLoading,
    required this.onAcknowledge,
    required this.onApprove,
    required this.onDismiss,
    required this.onConfirm,
  });

  final bool isLoading;
  final VoidCallback onAcknowledge;
  final VoidCallback onApprove;
  final VoidCallback onDismiss;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.operationalIncidentReviewActionsTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s12,
            children: <Widget>[
              OutlinedButton(
                onPressed: isLoading ? null : onAcknowledge,
                child: Text(l10n.operationalIncidentAcknowledgeAction),
              ),
              FilledButton(
                onPressed: isLoading ? null : onApprove,
                child: Text(l10n.operationalIncidentApproveAction),
              ),
              OutlinedButton(
                onPressed: isLoading ? null : onDismiss,
                child: Text(l10n.operationalIncidentDismissAction),
              ),
              FilledButton.tonal(
                onPressed: isLoading ? null : onConfirm,
                child: Text(l10n.operationalIncidentConfirmAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EventsSection extends StatelessWidget {
  const _EventsSection({required this.eventsAsync});

  final AsyncValue<List<OperationalIncidentEvent>> eventsAsync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final formatter = DateFormat.yMMMd(locale).add_Hm();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.operationalIncidentAuditTrailTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          eventsAsync.when(
            data: (events) {
              if (events.isEmpty) {
                return Text(
                  l10n.operationalIncidentAuditTrailEmpty,
                  style: AppTypography.bodySmall,
                );
              }
              return Column(
                children: events
                    .map((event) {
                      final createdAt = event.createdAt;
                      final action = _eventActionLabel(l10n, event.action);
                      final note = event.note;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              margin: const EdgeInsets.only(top: AppSpacing.s6),
                              width: AppSpacing.s8,
                              height: AppSpacing.s8,
                              decoration: const BoxDecoration(
                                color: AppColors.brand,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    action,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.s4),
                                  Text(
                                    formatter.format(createdAt.toLocal()),
                                    style: AppTypography.caption,
                                  ),
                                  if (note != null &&
                                      note.trim().isNotEmpty) ...<Widget>[
                                    const SizedBox(height: AppSpacing.s4),
                                    Text(note, style: AppTypography.bodySmall),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    })
                    .toList(growable: false),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) {
              developer.log(
                'Falha ao carregar trilho de auditoria operacional.',
                name: 'OperationalIncidentDetailScreen',
                error: error,
                stackTrace: stackTrace,
              );
              return Text(
                l10n.operationalIncidentsLoadError,
                style: AppTypography.bodySmall,
              );
            },
          ),
        ],
      ),
    );
  }

  String _eventActionLabel(AppLocalizations l10n, String action) {
    switch (action) {
      case 'created':
      case 'incident_opened':
        return l10n.operationalIncidentAuditEventCreated;
      case 'acknowledged':
      case 'acknowledge':
        return l10n.operationalIncidentAuditEventAcknowledged;
      case 'dismissed':
      case 'dismiss':
        return l10n.operationalIncidentAuditEventDismissed;
      case 'confirmed':
      case 'confirm':
        return l10n.operationalIncidentAuditEventConfirmed;
      case 'approved_exception':
      case 'approve_exception':
        return l10n.operationalIncidentAuditEventApprovedException;
      case 'auto_resolved':
        return l10n.operationalIncidentAuditEventAutoResolved;
      case 'approval_created':
        return l10n.operationalIncidentAuditEventApprovalCreated;
      case 'telemetry_evidence_updated':
        return l10n.operationalIncidentAuditEventTelemetryEvidenceUpdated;
      default:
        return _humanizeTechnicalLabel(action);
    }
  }
}

String _humanizeTechnicalLabel(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    return value;
  }
  final spaced = normalized.replaceAll(RegExp('[_-]+'), ' ');
  final compact = spaced.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (compact.isEmpty) {
    return value;
  }
  return compact[0].toUpperCase() + compact.substring(1);
}
