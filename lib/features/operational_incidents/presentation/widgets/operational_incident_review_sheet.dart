import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../domain/entities/operational_approval_draft.dart';
import '../../domain/entities/operational_coordinate.dart';
import '../../domain/entities/operational_incident.dart';
import '../../domain/entities/operational_incident_review_request.dart';
import '../../domain/entities/operational_monitoring_enums.dart';

Future<OperationalIncidentReviewRequest?> showOperationalIncidentReviewSheet({
  required BuildContext context,
  required OperationalIncident incident,
  required OperationalIncidentReviewAction action,
}) {
  return showModalBottomSheet<OperationalIncidentReviewRequest>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return _OperationalIncidentReviewSheet(
        incident: incident,
        action: action,
      );
    },
  );
}

class _OperationalIncidentReviewSheet extends StatefulWidget {
  const _OperationalIncidentReviewSheet({
    required this.incident,
    required this.action,
  });

  final OperationalIncident incident;
  final OperationalIncidentReviewAction action;

  @override
  State<_OperationalIncidentReviewSheet> createState() =>
      _OperationalIncidentReviewSheetState();
}

class _OperationalIncidentReviewSheetState
    extends State<_OperationalIncidentReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _radiusController = TextEditingController();
  int _selectedDurationMinutes = 30;

  @override
  void dispose() {
    _noteController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final noteRequired =
        widget.action != OperationalIncidentReviewAction.acknowledge;
    final isApproval =
        widget.action == OperationalIncidentReviewAction.approveException;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _titleForAction(l10n, widget.action),
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  _descriptionForAction(l10n, widget.action),
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  controller: _noteController,
                  maxLines: 4,
                  maxLength: 300,
                  decoration: InputDecoration(
                    labelText: isApproval
                        ? l10n.operationalIncidentReasonFieldLabel
                        : l10n.operationalIncidentNoteFieldLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final normalized = value?.trim() ?? '';
                    if (noteRequired && normalized.isEmpty) {
                      return isApproval
                          ? l10n.operationalIncidentReasonFieldError
                          : l10n.operationalIncidentNoteFieldError;
                    }
                    return null;
                  },
                ),
                if (isApproval) ...<Widget>[
                  const SizedBox(height: AppSpacing.s16),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedDurationMinutes,
                    items: <int>[15, 30, 60, 120, 240]
                        .map(
                          (value) => DropdownMenuItem<int>(
                            value: value,
                            child: Text(l10n.durationMinutesShort(value)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _selectedDurationMinutes = value;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: l10n.operationalIncidentExpiryFieldLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  TextFormField(
                    controller: _radiusController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      AppInputFormatters.decimalLocalized(),
                    ],
                    decoration: InputDecoration(
                      labelText:
                          l10n.operationalIncidentAllowedRadiusFieldLabel,
                      hintText: l10n.operationalIncidentAllowedRadiusFieldHint,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final normalized = value?.trim();
                      if (normalized == null || normalized.isEmpty) {
                        return null;
                      }
                      final parsed = AppValidators.parseDouble(
                        normalized,
                        requirePositive: true,
                      );
                      if (parsed == null || parsed <= 0) {
                        return l10n.operationalIncidentAllowedRadiusFieldError;
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.s24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(_submitLabelForAction(l10n, widget.action)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final note = _noteController.text.trim();
    final radius = AppValidators.parseDouble(
      _radiusController.text.trim(),
      requirePositive: true,
    );
    final approvalDraft =
        widget.action == OperationalIncidentReviewAction.approveException
        ? OperationalApprovalDraft(
            driverId: widget.incident.driverId,
            reason: note,
            expiresAt: DateTime.now().add(
              Duration(minutes: _selectedDurationMinutes),
            ),
            allowedAreaCenter: radius == null
                ? null
                : OperationalCoordinate(
                    latitude: widget.incident.latestCoordinates.latitude,
                    longitude: widget.incident.latestCoordinates.longitude,
                  ),
            allowedAreaRadiusMeters: radius,
          )
        : null;
    Navigator.of(context).pop(
      OperationalIncidentReviewRequest(
        incidentId: widget.incident.id,
        action: widget.action,
        note: note.isEmpty ? null : note,
        approvalDraft: approvalDraft,
      ),
    );
  }

  String _titleForAction(
    AppLocalizations l10n,
    OperationalIncidentReviewAction action,
  ) {
    switch (action) {
      case OperationalIncidentReviewAction.acknowledge:
        return l10n.operationalIncidentAcknowledgeAction;
      case OperationalIncidentReviewAction.dismiss:
        return l10n.operationalIncidentDismissAction;
      case OperationalIncidentReviewAction.confirm:
        return l10n.operationalIncidentConfirmAction;
      case OperationalIncidentReviewAction.approveException:
        return l10n.operationalIncidentApproveAction;
    }
  }

  String _descriptionForAction(
    AppLocalizations l10n,
    OperationalIncidentReviewAction action,
  ) {
    switch (action) {
      case OperationalIncidentReviewAction.acknowledge:
        return l10n.operationalIncidentAcknowledgeDescription;
      case OperationalIncidentReviewAction.dismiss:
        return l10n.operationalIncidentDismissDescription;
      case OperationalIncidentReviewAction.confirm:
        return l10n.operationalIncidentConfirmDescription;
      case OperationalIncidentReviewAction.approveException:
        return l10n.operationalIncidentApproveDescription;
    }
  }

  String _submitLabelForAction(
    AppLocalizations l10n,
    OperationalIncidentReviewAction action,
  ) {
    switch (action) {
      case OperationalIncidentReviewAction.acknowledge:
        return l10n.operationalIncidentAcknowledgeAction;
      case OperationalIncidentReviewAction.dismiss:
        return l10n.operationalIncidentDismissAction;
      case OperationalIncidentReviewAction.confirm:
        return l10n.operationalIncidentConfirmAction;
      case OperationalIncidentReviewAction.approveException:
        return l10n.operationalIncidentApproveAction;
    }
  }
}
