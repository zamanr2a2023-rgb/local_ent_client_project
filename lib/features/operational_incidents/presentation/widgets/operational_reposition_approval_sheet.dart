import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../domain/entities/operational_approval_draft.dart';
import '../../domain/entities/operational_coordinate.dart';
import '../../domain/entities/operational_reposition_candidate.dart';

Future<OperationalApprovalDraft?> showOperationalRepositionApprovalSheet({
  required BuildContext context,
  required List<OperationalRepositionCandidate> candidates,
  OperationalRepositionCandidate? initialCandidate,
}) {
  return showModalBottomSheet<OperationalApprovalDraft>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return _OperationalRepositionApprovalSheet(
        candidates: candidates,
        initialCandidate: initialCandidate,
      );
    },
  );
}

class _OperationalRepositionApprovalSheet extends StatefulWidget {
  const _OperationalRepositionApprovalSheet({
    required this.candidates,
    this.initialCandidate,
  });

  final List<OperationalRepositionCandidate> candidates;
  final OperationalRepositionCandidate? initialCandidate;

  @override
  State<_OperationalRepositionApprovalSheet> createState() =>
      _OperationalRepositionApprovalSheetState();
}

class _OperationalRepositionApprovalSheetState
    extends State<_OperationalRepositionApprovalSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _radiusController = TextEditingController();
  late String _selectedDriverId;
  int _selectedDurationMinutes = 30;

  @override
  void initState() {
    super.initState();
    _selectedDriverId =
        widget.initialCandidate?.driverId ??
        (widget.candidates.isEmpty ? '' : widget.candidates.first.driverId);
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final candidate = _selectedCandidate;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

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
                  l10n.operationalIncidentApproveRepositionTitle,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.operationalIncidentApproveRepositionDescription,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedDriverId.isEmpty
                      ? null
                      : _selectedDriverId,
                  items: widget.candidates
                      .map(
                        (item) => DropdownMenuItem<String>(
                          value: item.driverId,
                          child: Text(_candidateLabel(item)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      _selectedDriverId = value;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: l10n.operationalIncidentDriverFieldLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  controller: _reasonController,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: InputDecoration(
                    labelText: l10n.operationalIncidentReasonFieldLabel,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final normalized = value?.trim() ?? '';
                    if (normalized.isEmpty) {
                      return l10n.operationalIncidentReasonFieldError;
                    }
                    return null;
                  },
                ),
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
                    labelText: l10n.operationalIncidentAllowedRadiusFieldLabel,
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
                    if (candidate?.latestLocation == null) {
                      return l10n
                          .operationalIncidentAllowedRadiusMissingLocationError;
                    }
                    return null;
                  },
                ),
                if (candidate?.latestLocation != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.s12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppSpacing.s8),
                    ),
                    child: Text(
                      l10n.operationalIncidentAllowedRadiusHelper,
                      style: AppTypography.caption,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _submit(candidate),
                    child: Text(l10n.operationalIncidentApproveAction),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit(OperationalRepositionCandidate? candidate) {
    if (!_formKey.currentState!.validate() || candidate == null) {
      return;
    }
    final radius = AppValidators.parseDouble(
      _radiusController.text.trim(),
      requirePositive: true,
    );
    final center = candidate.latestLocation == null
        ? null
        : OperationalCoordinate(
            latitude: candidate.latestLocation!.latitude,
            longitude: candidate.latestLocation!.longitude,
          );
    Navigator.of(context).pop(
      OperationalApprovalDraft(
        driverId: candidate.driverId,
        reason: _reasonController.text.trim(),
        expiresAt: DateTime.now().add(
          Duration(minutes: _selectedDurationMinutes),
        ),
        allowedAreaCenter: radius == null ? null : center,
        allowedAreaRadiusMeters: radius,
      ),
    );
  }

  String _candidateLabel(OperationalRepositionCandidate value) {
    final driverName = value.driverName?.trim();
    final vehiclePlate = value.vehiclePlate?.trim();
    if (driverName != null &&
        driverName.isNotEmpty &&
        vehiclePlate != null &&
        vehiclePlate.isNotEmpty) {
      return '$driverName · $vehiclePlate';
    }
    return driverName?.isNotEmpty ?? false ? driverName! : value.driverId;
  }

  OperationalRepositionCandidate? get _selectedCandidate {
    for (final candidate in widget.candidates) {
      if (candidate.driverId == _selectedDriverId) {
        return candidate;
      }
    }
    return null;
  }
}
