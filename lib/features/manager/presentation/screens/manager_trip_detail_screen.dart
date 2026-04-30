import 'dart:developer' as developer;

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/ui/components/technical_details/technical_details_section.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/presentation/formatters/display_identity_formatter.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/presentation/providers/manager_permissions_provider.dart';
import '../../../chat/domain/services/chat_thread_id_codec.dart';
import '../../../chat/domain/services/trip_chat_availability.dart';
import '../../../chat/presentation/screens/trip_chat_read_only_screen.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/presentation/formatters/trip_detail_participant_identity_formatter.dart';
import '../mappers/manager_support_status_presenter.dart';
import '../mappers/manager_trip_status_presenter.dart';
import '../mappers/manager_unfulfilled_reason_presenter.dart';
import '../providers/manager_trip_driver_declines_provider.dart';
import '../providers/manager_operational_trips_provider.dart';
import '../providers/manager_support_updated_by_label_provider.dart';

class ManagerTripDetailScreen extends ConsumerStatefulWidget {
  const ManagerTripDetailScreen({required this.tripId, super.key});

  final String tripId;

  @override
  ConsumerState<ManagerTripDetailScreen> createState() =>
      _ManagerTripDetailScreenState();
}

class _ManagerTripDetailScreenState
    extends ConsumerState<ManagerTripDetailScreen> {
  static const TripChatAvailability _tripChatAvailability =
      TripChatAvailability();
  static const ChatThreadIdCodec _chatThreadIdCodec = ChatThreadIdCodec();
  final _supportFormKey = GlobalKey<FormState>();
  final _supportStatusFieldKey = GlobalKey<FormFieldState<String>>();
  final _supportNoteFieldKey = GlobalKey<FormFieldState<String>>();
  static const ManagerSupportStatusPresenter _supportStatusPresenter =
      ManagerSupportStatusPresenter();
  late final TextEditingController _supportNoteController;
  late final FocusNode _supportStatusFocusNode;
  late final FocusNode _supportNoteFocusNode;
  String? _selectedSupportStatusCode;
  String? _legacySupportStatusRawValue;
  bool _didSeedInitialSupportFields = false;
  bool _isSavingSupport = false;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    _supportNoteController = TextEditingController();
    _supportStatusFocusNode = FocusNode();
    _supportNoteFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _supportNoteController.dispose();
    _supportStatusFocusNode.dispose();
    _supportNoteFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tripState = ref.watch(managerTripByIdProvider(widget.tripId));
    final driverDeclinesState = ref.watch(
      managerTripDriverDeclinesProvider(widget.tripId),
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.managerTripDetailTitle)),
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
              final normalizedStatus = _supportStatusPresenter.normalizeCode(
                trip.supportStatus,
              );
              _selectedSupportStatusCode = normalizedStatus;
              _legacySupportStatusRawValue = normalizedStatus == null
                  ? trip.supportStatus?.trim()
                  : null;
              _didSeedInitialSupportFields = true;
            }
            final clientSupport = trip.clientSupport;
            final canUpdateSupport = ref.watch(
              managerCanAccessProvider(ManagerPermission.updateTripSupport),
            );
            final canOpenChats = ref.watch(
              managerCanAccessProvider(ManagerPermission.manageClientChats),
            );
            final canOpenTripChat =
                canOpenChats &&
                _tripChatAvailability.canOpenForState(trip.state);
            final canCancelByPermission = ref.watch(
              managerCanAccessProvider(ManagerPermission.cancelTripBySupport),
            );
            final canCancelBySupport =
                canCancelByPermission &&
                ref.watch(canCancelTripProvider)(
                  trip.state,
                );
            final rawSupportUpdatedBy = trip.supportUpdatedBy?.trim();
            final supportUpdatedByLabelAsync =
                rawSupportUpdatedBy == null || rawSupportUpdatedBy.isEmpty
                ? const AsyncValue<String?>.data(null)
                : ref.watch(
                    managerSupportUpdatedByLabelProvider(rawSupportUpdatedBy),
                  );
            final supportUpdatedByLabel =
                supportUpdatedByLabelAsync.valueOrNull?.trim().isNotEmpty ??
                    false
                ? supportUpdatedByLabelAsync.valueOrNull!.trim()
                : rawSupportUpdatedBy;
            final supportStatusOptions = _supportStatusPresenter.options(l10n);
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.s24),
              children: [
                Text(
                  '${trip.pickup.address} -> ${trip.destination.address}',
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
                _ParticipantsSection(trip: trip),
                const SizedBox(height: AppSpacing.s24),
                _OperationalStatusSection(trip: trip),
                const SizedBox(height: AppSpacing.s24),
                _DriverDeclinesSection(state: driverDeclinesState, trip: trip),
                const SizedBox(height: AppSpacing.s24),
                _ManagerTechnicalDetailsSection(
                  trip: trip,
                  tripId: widget.tripId,
                  supportUpdatedByLabel: supportUpdatedByLabel,
                ),
                const SizedBox(height: AppSpacing.s24),
                Text(
                  l10n.managerTripSupportSectionTitle,
                  style: AppTypography.title,
                ),
                if (canOpenTripChat) ...[
                  const SizedBox(height: AppSpacing.s12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TripChatReadOnlyScreen(
                            threadId: _chatThreadIdCodec.tripThreadId(trip.id),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text(l10n.managerTripOpenChatAction),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s12),
                Form(
                  key: _supportFormKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        key: _supportStatusFieldKey,
                        focusNode: _supportStatusFocusNode,
                        initialValue: _selectedSupportStatusCode,
                        decoration: InputDecoration(
                          labelText: l10n.managerSupportStatusFieldLabel,
                          border: OutlineInputBorder(),
                        ),
                        items: supportStatusOptions
                            .map(
                              (option) => DropdownMenuItem<String>(
                                value: option.code,
                                child: Text(option.label),
                              ),
                            )
                            .toList(growable: false),
                        validator: (value) {
                          final normalized = _supportStatusPresenter
                              .normalizeCode(value);
                          if (normalized == null) {
                            return l10n.managerSupportStatusFieldRequired;
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedSupportStatusCode = value;
                            _legacySupportStatusRawValue = null;
                          });
                        },
                      ),
                      if ((_legacySupportStatusRawValue ?? '').isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s8),
                        Text(
                          l10n.managerSupportStatusLegacyNeedsSelection(
                            _legacySupportStatusRawValue!,
                          ),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s12),
                      TextFormField(
                        key: _supportNoteFieldKey,
                        focusNode: _supportNoteFocusNode,
                        controller: _supportNoteController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: l10n.managerTripInternalNoteLabel,
                          border: OutlineInputBorder(),
                        ),
                        validator: AppValidators.maxLength(
                          max: 500,
                          message: l10n.validationMaxLength500,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                if (trip.supportUpdatedAt != null)
                  Text(
                    l10n.managerTripLastUpdatedLabel(
                      trip.supportUpdatedAt.toString(),
                    ),
                    style: AppTypography.bodySmall,
                  ),
                if ((supportUpdatedByLabel ?? '').isNotEmpty)
                  Text(
                    l10n.managerTripUpdatedByLabel(supportUpdatedByLabel!),
                    style: AppTypography.bodySmall,
                  ),
                const SizedBox(height: AppSpacing.s16),
                FilledButton(
                  onPressed:
                      _isSavingSupport ||
                          !_canSaveSupport() ||
                          !canUpdateSupport
                      ? null
                      : () => _saveSupportUpdate(context),
                  child: _isSavingSupport
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.managerTripSaveSupportAction),
                ),
                const SizedBox(height: AppSpacing.s12),
                OutlinedButton.icon(
                  onPressed: _isCancelling || !canCancelBySupport
                      ? null
                      : () => _openCancelDialog(context, trip),
                  icon: const Icon(Icons.cancel_outlined),
                  label: _isCancelling
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.managerTripCancelSupportAction),
                ),
                if (!canCancelBySupport) ...[
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    canCancelByPermission
                        ? l10n.managerSupportCancelNotAvailableInCurrentState
                        : l10n.managerNoPermissionDescription,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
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
            return Center(
              child: Text(
                AppLocalizations.of(context).managerTripDetailLoadError,
                style: AppTypography.body,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _saveSupportUpdate(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final canUpdateSupport = ref.read(
      managerCanAccessProvider(ManagerPermission.updateTripSupport),
    );
    if (!canUpdateSupport) {
      _showSnackBar(
        AppLocalizations.of(context).managerNoPermissionDescription,
        isError: true,
      );
      return;
    }
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _supportFormKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _supportStatusFieldKey,
          focusNode: _supportStatusFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _supportNoteFieldKey,
          focusNode: _supportNoteFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }

    final getCurrentUserId = ref.read(getCurrentUserIdProvider);
    final getCurrentUserEmail = ref.read(getCurrentUserEmailProvider);
    final managerId = getCurrentUserId();
    if (managerId == null || managerId.trim().isEmpty) {
      _showSnackBar(
        l10n.authInvalidSessionReauthenticate,
        isError: true,
      );
      return;
    }
    final managerEmail = getCurrentUserEmail()?.trim();
    final supportUpdatedBy = managerEmail != null && managerEmail.isNotEmpty
        ? managerEmail
        : managerId;
    setState(() => _isSavingSupport = true);
    try {
      await ref.read(updateTripSupportProvider)(
        tripId: widget.tripId,
        supportNote: _supportNoteController.text,
        supportStatus: _selectedSupportStatusCode,
        supportUpdatedBy: supportUpdatedBy,
      );
      if (!mounted) {
        return;
      }
      ref.invalidate(managerOperationalTripsProvider);
      ref.invalidate(managerTripByIdProvider(widget.tripId));
      _showSnackBar(
        l10n.managerTripSupportSavedSuccess,
        isError: false,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao atualizar suporte da viagem.',
        name: 'ManagerTripDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        _showSnackBar(
          l10n.managerTripSupportSaveError,
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingSupport = false);
      }
    }
  }

  bool _canSaveSupport() {
    final status = _supportStatusPresenter.normalizeCode(
      _selectedSupportStatusCode,
    );
    final note = _supportNoteController.text;
    return status != null && note.length <= 500;
  }

  Future<void> _openCancelDialog(BuildContext context, Trip trip) async {
    final canCancelByPermission = ref.read(
      managerCanAccessProvider(ManagerPermission.cancelTripBySupport),
    );
    if (!canCancelByPermission) {
      _showSnackBar(
        AppLocalizations.of(context).managerNoPermissionDescription,
        isError: true,
      );
      return;
    }
    final canCancelBySupport = ref.read(canCancelTripProvider)(trip.state);
    if (!canCancelBySupport) {
      _showSnackBar(
        AppLocalizations.of(
          context,
        ).managerSupportCancelNotAvailableInCurrentState,
        isError: true,
      );
      return;
    }
    final reasonController = TextEditingController();
    final reasonFocusNode = FocusNode();
    final formKey = GlobalKey<FormState>();
    final reasonFieldKey = GlobalKey<FormFieldState<String>>();
    var canSubmit = false;
    final reason = await showDialog<String>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                AppLocalizations.of(context).managerTripCancelDialogTitle,
              ),
              content: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: TextFormField(
                  key: reasonFieldKey,
                  focusNode: reasonFocusNode,
                  controller: reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    ).managerTripCancelReasonLabel,
                  ),
                  validator: AppValidators.compose([
                    AppValidators.requiredTrimmed(
                      message: AppLocalizations.of(
                        context,
                      ).managerTripCancelReasonRequired,
                    ),
                    AppValidators.minLength(
                      min: 3,
                      message: AppLocalizations.of(
                        context,
                      ).validationMinLength3,
                    ),
                    AppValidators.maxLength(
                      max: 240,
                      message: AppLocalizations.of(
                        context,
                      ).validationMaxLength240,
                    ),
                  ]),
                  onChanged: (_) {
                    setState(() {
                      canSubmit = reasonController.text.trim().length >= 3;
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    AppLocalizations.of(context).closeActionLabel,
                  ),
                ),
                TextButton(
                  onPressed: !canSubmit
                      ? null
                      : () async {
                          final isValid =
                              await FormFocusHelper.focusFirstInvalidOnSubmit(
                                context: context,
                                formKey: formKey,
                                orderedTargets: <FormFieldFocusTarget>[
                                  FormFieldFocusTarget(
                                    fieldKey: reasonFieldKey,
                                    focusNode: reasonFocusNode,
                                  ),
                                ],
                              );
                          if (!isValid) {
                            return;
                          }
                          if (!context.mounted) {
                            return;
                          }
                          Navigator.of(
                            context,
                          ).pop(reasonController.text.trim());
                        },
                  child: Text(
                    AppLocalizations.of(context).confirmActionLabel,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
    reasonController.dispose();
    reasonFocusNode.dispose();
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
      _showSnackBar(
        AppLocalizations.of(context).managerTripCancelSuccess,
        isError: false,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha no cancelamento por suporte.',
        name: 'ManagerTripDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        if (_isSupportCancellationBlocked(error)) {
          _showSnackBar(
            AppLocalizations.of(
              context,
            ).managerSupportCancelNotAvailableInCurrentState,
            isError: true,
          );
        } else {
          _showSnackBar(
            AppLocalizations.of(context).managerTripCancelError,
            isError: true,
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isCancelling = false);
      }
    }
  }

  bool _isSupportCancellationBlocked(Object error) {
    if (error is! FirebaseFunctionsException) {
      return false;
    }
    if (error.code != 'failed-precondition') {
      return false;
    }
    final details = error.details;
    if (details is! Map) {
      return false;
    }
    final normalizedDetails = Map<String, dynamic>.from(details);
    final reason = normalizedDetails['reason']?.toString();
    return reason == 'cannot_cancel_after_trip_started';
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

class _OperationalStatusSection extends StatelessWidget {
  const _OperationalStatusSection({required this.trip});

  static const ManagerUnfulfilledReasonPresenter _reasonPresenter =
      ManagerUnfulfilledReasonPresenter();
  static const ManagerTripStatusPresenter _statusPresenter =
      ManagerTripStatusPresenter();

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final formatter = DateFormat.yMMMd(locale).add_Hm();
    final unfulfilledReason = trip.state == TripState.noDriversAvailable
        ? _reasonPresenter.present(l10n, trip.unfulfilledReason)
        : null;
    final statusPresentation = _statusPresenter.present(
      l10n: l10n,
      state: trip.state,
    );

    return _ManagerDetailSectionContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.managerTripOperationalStateSectionTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          _OperationalStatusPill(
            presentation: statusPresentation,
          ),
          if (trip.statusEnteredAt != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              'Entrou neste estado: ${formatter.format(trip.statusEnteredAt!)}',
              style: AppTypography.bodySmall,
            ),
          ],
          if (unfulfilledReason != null) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Motivo: ${unfulfilledReason.label}',
              style: AppTypography.bodySmall,
            ),
            if (unfulfilledReason.hasTechnicalCode) ...[
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Código técnico: ${unfulfilledReason.technicalCode}',
                style: AppTypography.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _OperationalStatusPill extends StatelessWidget {
  const _OperationalStatusPill({required this.presentation});

  final ManagerTripStatusPresentation presentation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s6,
      ),
      decoration: BoxDecoration(
        color: presentation.backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            presentation.icon,
            size: 16,
            color: presentation.foregroundColor,
          ),
          const SizedBox(width: AppSpacing.s6),
          Text(
            presentation.label,
            style: AppTypography.bodySmall.copyWith(
              color: presentation.foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantsSection extends StatelessWidget {
  const _ParticipantsSection({required this.trip});

  static const TripDetailParticipantIdentityFormatter _identityFormatter =
      TripDetailParticipantIdentityFormatter();

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final client = _identityFormatter.person(
      displayName: trip.clientSupport?.displayName,
      fullName: trip.participants.clientSummary?.displayName,
      phone: trip.clientSupport?.phone,
      unavailableLabel: l10n.tripParticipantUnavailable,
      logContext: 'ManagerTripDetailScreen',
    );
    final driver = _identityFormatter.person(
      displayName: trip.participants.driverSummary?.displayName,
      unavailableLabel: l10n.tripParticipantUnavailable,
      logContext: 'ManagerTripDetailScreen',
    );
    final vehicle = _identityFormatter.vehicle(
      plate: trip.participants.vehicleSummary?.plate,
      unavailableLabel: l10n.tripParticipantUnavailable,
      logContext: 'ManagerTripDetailScreen',
    );
    return _ManagerDetailSectionContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.tripParticipantsSectionTitle, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          _ParticipantRow(
            label: l10n.tripParticipantClientLabel,
            title: client.title,
            subtitle: client.subtitle,
          ),
          const SizedBox(height: AppSpacing.s8),
          _ParticipantRow(
            label: l10n.tripParticipantDriverLabel,
            title: driver.title,
            subtitle: driver.subtitle,
          ),
          const SizedBox(height: AppSpacing.s8),
          _ParticipantRow(
            label: l10n.tripParticipantVehicleLabel,
            title: vehicle.title,
            subtitle: vehicle.subtitle,
          ),
        ],
      ),
    );
  }
}

class _ParticipantRow extends StatelessWidget {
  const _ParticipantRow({
    required this.label,
    required this.title,
    this.subtitle,
  });

  final String label;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('$label: $title', style: AppTypography.bodySmall),
        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            subtitle!,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _ManagerTechnicalDetailsSection extends StatelessWidget {
  const _ManagerTechnicalDetailsSection({
    required this.trip,
    required this.tripId,
    required this.supportUpdatedByLabel,
  });

  final Trip trip;
  final String tripId;
  final String? supportUpdatedByLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TechnicalDetailsSection(
      title: l10n.technicalDetailsTitle,
      copyTooltip: l10n.technicalDetailsCopyTooltip,
      copiedMessage: l10n.technicalDetailsCopiedMessage,
      items: <TechnicalDetailItem>[
        TechnicalDetailItem(
          label: l10n.technicalDetailsTripIdLabel,
          value: tripId,
        ),
        TechnicalDetailItem(
          label: l10n.technicalDetailsClientIdLabel,
          value: trip.participants.clientId,
        ),
        TechnicalDetailItem(
          label: l10n.technicalDetailsDriverIdLabel,
          value: trip.participants.driverId ?? '',
        ),
        TechnicalDetailItem(
          label: l10n.technicalDetailsVehicleIdLabel,
          value: trip.participants.vehicleId ?? '',
        ),
        TechnicalDetailItem(
          label: l10n.technicalDetailsUpdatedByLabel,
          value: supportUpdatedByLabel ?? '',
        ),
      ],
    );
  }
}

class _DriverDeclinesSection extends StatelessWidget {
  const _DriverDeclinesSection({
    required this.state,
    required this.trip,
  });

  static const DisplayIdentityFormatter _identityFormatter =
      DisplayIdentityFormatter();

  final AsyncValue<List<ManagerTripDriverDeclineEntry>> state;
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return state.when(
      data: (entries) {
        if (entries.isEmpty) {
          return _ManagerDetailSectionContainer(
            child: Text(
              l10n.managerTripNoDriverRefusals,
              style: AppTypography.bodySmall,
            ),
          );
        }
        final locale = Localizations.localeOf(context).toString();
        final formatter = DateFormat.yMMMd(locale).add_Hm();
        return _ManagerDetailSectionContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.managerTripDriverRefusalsSectionTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
              ...entries.map((entry) {
                final occurredAtLabel = entry.occurredAt == null
                    ? 'Data indisponível'
                    : formatter.format(entry.occurredAt!);
                final reason = entry.reason.isEmpty
                    ? 'Sem motivo indicado.'
                    : entry.reason;
                final isCurrentDriver =
                    trip.participants.driverId == entry.driverId;
                final identity = _identityFormatter.person(
                  displayName: isCurrentDriver
                      ? trip.participants.driverSummary?.displayName
                      : null,
                  id: entry.driverId,
                  referenceLabel: l10n.identityReferenceLabel,
                  logContext: 'ManagerTripDetailScreen',
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.tripParticipantDriverLabel}: ${identity.title}',
                        style: AppTypography.bodySmall,
                      ),
                      if (identity.hasSubtitle)
                        Text(identity.subtitle!, style: AppTypography.caption),
                      Text(
                        'Data: $occurredAtLabel',
                        style: AppTypography.bodySmall,
                      ),
                      Text(
                        'Motivo: $reason',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
      loading: () => const _ManagerDetailSectionContainer(
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppSpacing.s8),
            Text(
              'A carregar recusas de motorista...',
              style: AppTypography.bodySmall,
            ),
          ],
        ),
      ),
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar recusas de motorista.',
          name: 'ManagerTripDetailScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return const _ManagerDetailSectionContainer(
          child: Text(
            'Falha ao carregar recusas de motorista.',
            style: AppTypography.bodySmall,
          ),
        );
      },
    );
  }
}

class _ManagerDetailSectionContainer extends StatelessWidget {
  const _ManagerDetailSectionContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      child: child,
    );
  }
}
