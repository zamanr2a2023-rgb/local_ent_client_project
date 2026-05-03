import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../driver/application/providers/driver_domain_providers.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/presentation/providers/critical_trip_action_availability_provider.dart';
import '../../../trips/presentation/models/trip_completion_route_args.dart';
import '../../../trips/presentation/providers/trip_completion_handoff_provider.dart';
import '../../../trips/domain/entities/trip_phase.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../providers/driver_active_trip_controller.dart';
import '../providers/driver_background_tracking_runtime_controller.dart';
import '../screens/driver_home_screen.dart';
import '../widgets/driver_background_tracking_permission_banner.dart';
import '../widgets/driver_active_trip_wake_lock_binder.dart';
import '../../../chat/domain/services/trip_chat_availability.dart';

class DriverActiveTripScreen extends ConsumerStatefulWidget {
  const DriverActiveTripScreen({super.key});

  @override
  ConsumerState<DriverActiveTripScreen> createState() {
    return _DriverActiveTripScreenState();
  }
}

class _DriverActiveTripScreenState
    extends ConsumerState<DriverActiveTripScreen> {
  static const TripChatAvailability _tripChatAvailability =
      TripChatAvailability();
  bool _hasRedirected = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeTripState = ref.watch(driverActiveTripControllerProvider);
    final activeTripErrorType = activeTripState.errorType;
    final activeTripController = ref.read(
      driverActiveTripControllerProvider.notifier,
    );
    final headingCalculator = ref.watch(driverMarkerHeadingCalculatorProvider);
    final deriveTripPhase = ref.watch(deriveTripPhaseProvider);
    final activeTrip = activeTripState.trip;
    final canOpenTripChat =
        activeTrip != null &&
        _tripChatAvailability.canOpenForState(activeTrip.state);
    final isCriticalActionEnabled = ref.watch(
      criticalTripActionAvailabilityProvider,
    );
    final backgroundTrackingRuntimeState = ref.watch(
      driverBackgroundTrackingRuntimeControllerProvider,
    );
    final canShowActiveTrip = activeTrip != null
        ? (() {
            final phase = deriveTripPhase(activeTrip);
            return phase == TripPhase.inProgress ||
                phase == TripPhase.postTripPendingPayment;
          })()
        : false;

    ref.listen<DriverActiveTripState>(driverActiveTripControllerProvider, (
      previous,
      next,
    ) {
      if (!mounted) {
        return;
      }
      final previousTrip = previous?.trip;
      if (previousTrip == null) {
        return;
      }
      if (next.trip != null || _hasRedirected) {
        return;
      }
      _hasRedirected = true;
      final currentRoute = ModalRoute.of(context)?.settings.name;
      if (currentRoute == AppRoutes.driverHome) {
        return;
      }
      final completionSnapshot = ref.read(
        tripCompletionHandoffProvider.select((state) => state[previousTrip.id]),
      );
      if (_shouldOpenCompletion(previousTrip.state)) {
        final snapshot = completionSnapshot ?? previousTrip;
        if (completionSnapshot == null) {
          developer.log(
            'CRITICAL: handoff de conclusão do motorista sem snapshot '
            'preservado. A usar previousTrip (trip=${previousTrip.id}, '
            'state=${previousTrip.state.name}).',
            name: 'DriverActiveTripScreen',
            level: 1000,
          );
        }
        developer.log(
          'CRITICAL: Viagem terminou. A navegar para conclusão do motorista '
          '(trip=${previousTrip.id}).',
          name: 'DriverActiveTripScreen',
          level: 1000,
        );
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.driverTripCompletion,
          arguments: TripCompletionRouteArgs(
            tripId: previousTrip.id,
            snapshot: snapshot,
          ),
        );
        return;
      }
      developer.log(
        'CRITICAL: Viagem terminou. A navegar para /driver/home.',
        name: 'DriverActiveTripScreen',
        level: 1000,
      );
      Navigator.of(context).pushReplacementNamed(AppRoutes.driverHome);
    });

    ref.listen<DriverActiveTripState>(driverActiveTripControllerProvider, (
      previous,
      next,
    ) {
      if (!mounted) {
        return;
      }
      final previousTrip = previous?.trip;
      if (previousTrip == null) {
        return;
      }
      if (next.trip != null) {
        return;
      }
      final message = _cancellationFeedbackMessage(l10n, previousTrip.state);
      if (message == null) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    });

    if (!canShowActiveTrip) {
      return const DriverActiveTripWakeLockBinder(
        child: _DriverTripRedirectLoading(),
      );
    }

    return DriverActiveTripWakeLockBinder(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.driverHomeTitle),
          actions: [
            if (canOpenTripChat)
              IconButton(
                tooltip: l10n.driverActiveTripChatTooltip,
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.driverTripChat);
                },
              ),
            IconButton(
              tooltip: l10n.driverHomeGoToDashboard,
              icon: const Icon(Icons.dashboard_outlined),
              onPressed: () {
                ref
                        .read(
                          DriverHomeScreen
                              .driverDashboardOverrideProvider
                              .notifier,
                        )
                        .state =
                    true;
                Navigator.of(
                  context,
                ).pushReplacementNamed(AppRoutes.driverHome);
              },
            ),
            SettingsActionButton(tooltip: l10n.settingsAction),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (backgroundTrackingRuntimeState.shouldShowPermissionGate) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s16,
                    AppSpacing.s16,
                    0,
                  ),
                  child: DriverBackgroundTrackingPermissionBanner(),
                ),
              ],
              Expanded(
                child: ActiveTripBody(
                  tripState: activeTripState,
                  headingCalculator: headingCalculator,
                  onMarkArrived: () => _handleDriverTripStep(
                    context: context,
                    l10n: l10n,
                    tripState: activeTripState,
                    actionState: TripState.driverEnRoute,
                    isCriticalActionEnabled: isCriticalActionEnabled,
                    onConfirm: activeTripController.markArrived,
                  ),
                  onOpenNavigation: activeTripController.openPickupNavigation,
                  onStartTrip: () => _handleDriverTripStep(
                    context: context,
                    l10n: l10n,
                    tripState: activeTripState,
                    actionState: TripState.driverArrived,
                    isCriticalActionEnabled: isCriticalActionEnabled,
                    onConfirm: activeTripController.beginTrip,
                  ),
                  onMarkArrivedDestination: () => _handleDriverTripStep(
                    context: context,
                    l10n: l10n,
                    tripState: activeTripState,
                    actionState: TripState.inTrip,
                    isCriticalActionEnabled: isCriticalActionEnabled,
                    onConfirm: activeTripController.markArrivedDestination,
                  ),
                  onOpenSurcharge: () => _handleDriverSurcharge(
                    context,
                    l10n,
                    activeTripState,
                    activeTripController,
                    isCriticalActionEnabled,
                  ),
                  onCancelTrip: () => _handleDriverCancelTrip(
                    context,
                    l10n,
                    activeTripState,
                    activeTripController,
                    isCriticalActionEnabled,
                  ),
                  onRetryActiveTripMap: () =>
                      ref.invalidate(driverActiveTripControllerProvider),
                  isCriticalActionEnabled: isCriticalActionEnabled,
                  errorMessage: activeTripErrorType == null
                      ? null
                      : _activeTripErrorMessage(l10n, activeTripErrorType),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _shouldOpenCompletion(TripState state) {
  return state == TripState.completed ||
      state == TripState.chargeApplied ||
      state == TripState.cancelledByClient ||
      state == TripState.cancelledByDriver;
}

String? _cancellationFeedbackMessage(AppLocalizations l10n, TripState state) {
  if (state == TripState.cancelledByClient) {
    return l10n.driverActiveTripTerminalFeedback(
      l10n.driverActiveTripStatusCancelledByClient,
    );
  }
  if (state == TripState.cancelledByDriver) {
    return l10n.driverActiveTripTerminalFeedback(
      l10n.driverActiveTripStatusCancelledByDriver,
    );
  }
  if (state == TripState.noShow) {
    return l10n.driverActiveTripTerminalFeedback(
      l10n.driverActiveTripStatusNoShow,
    );
  }
  return null;
}

class _DriverTripRedirectLoading extends StatelessWidget {
  const _DriverTripRedirectLoading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ContextualStateView(
        title: l10n.driverActiveTripOpeningDialog,
        message: l10n.driverActiveTripSyncingCurrentState,
        showLoader: true,
      ),
    );
  }
}

String _activeTripErrorMessage(
  AppLocalizations l10n,
  DriverActiveTripErrorType errorType,
) {
  switch (errorType) {
    case DriverActiveTripErrorType.missingDriverId:
      return l10n.driverActiveTripMissingDriverId;
    case DriverActiveTripErrorType.loadFailed:
      return l10n.driverActiveTripLoadError;
    case DriverActiveTripErrorType.routeFailed:
      return l10n.driverActiveTripRouteError;
    case DriverActiveTripErrorType.actionFailed:
      return l10n.driverActiveTripActionError;
    case DriverActiveTripErrorType.locationFailed:
      return l10n.driverActiveTripLocationError;
  }
}

void _handleDriverTripStep({
  required BuildContext context,
  required AppLocalizations l10n,
  required DriverActiveTripState tripState,
  required TripState actionState,
  required bool isCriticalActionEnabled,
  required Future<void> Function() onConfirm,
}) {
  final trip = tripState.trip;
  if (trip == null || trip.state != actionState) {
    return;
  }
  if (!isCriticalActionEnabled) {
    developer.log(
      'Ação crítica do motorista bloqueada por falta de internet para ${trip.id}.',
      name: 'DriverActiveTripScreen',
      level: 1000,
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.connectivityOfflineTitle)));
    return;
  }
  final copy = _driverTripStepConfirmationCopy(l10n, actionState);
  if (copy == null) {
    return;
  }
  showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(copy.title),
        content: Text(copy.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.driverActiveTripStepCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: copy.confirmColor,
              foregroundColor: copy.confirmForegroundColor,
            ),
            onPressed: () async {
              Navigator.of(context).pop();
              await onConfirm();
            },
            child: Text(copy.confirmLabel),
          ),
        ],
      );
    },
  );
}

_DriverTripStepConfirmationCopy? _driverTripStepConfirmationCopy(
  AppLocalizations l10n,
  TripState actionState,
) {
  switch (actionState) {
    case TripState.driverEnRoute:
      return _DriverTripStepConfirmationCopy(
        title: l10n.driverActiveTripMarkArrivedTitle,
        message: l10n.driverActiveTripMarkArrivedMessage,
        confirmLabel: l10n.driverActiveTripMarkArrivedConfirm,
        confirmColor: AppColors.warning,
        confirmForegroundColor: AppColors.textPrimary,
      );
    case TripState.driverArrived:
      return _DriverTripStepConfirmationCopy(
        title: l10n.driverActiveTripStartTripTitle,
        message: l10n.driverActiveTripStartTripMessage,
        confirmLabel: l10n.driverActiveTripStartTripConfirm,
        confirmColor: AppColors.success,
        confirmForegroundColor: AppColors.surface,
      );
    case TripState.inTrip:
      return _DriverTripStepConfirmationCopy(
        title: l10n.driverActiveTripArrivedDestinationTitle,
        message: l10n.driverActiveTripArrivedDestinationMessage,
        confirmLabel: l10n.driverActiveTripArrivedDestinationConfirm,
        confirmColor: AppColors.error,
        confirmForegroundColor: AppColors.surface,
      );
    case TripState.requested:
    case TripState.driverAssignedWaitingAcceptance:
    case TripState.driverAccepted:
    case TripState.driverDeclined:
    case TripState.noDriversAvailable:
    case TripState.arrivedDestination:
    case TripState.extensionWindow:
    case TripState.cancelledByClient:
    case TripState.cancelledByDriver:
    case TripState.noShow:
    case TripState.completed:
    case TripState.chargeApplied:
      return null;
  }
}

class _DriverTripStepConfirmationCopy {
  const _DriverTripStepConfirmationCopy({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.confirmColor,
    required this.confirmForegroundColor,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final Color confirmColor;
  final Color confirmForegroundColor;
}

void _handleDriverCancelTrip(
  BuildContext context,
  AppLocalizations l10n,
  DriverActiveTripState tripState,
  DriverActiveTripController controller,
  bool isCriticalActionEnabled,
) {
  final trip = tripState.trip;
  if (trip == null) {
    return;
  }
  if (!isCriticalActionEnabled) {
    developer.log(
      'Ação crítica do motorista bloqueada por falta de internet para ${trip.id}.',
      name: 'DriverActiveTripScreen',
      level: 1000,
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.connectivityOfflineTitle)));
    return;
  }
  final reasonController = TextEditingController();
  final reasonFocusNode = FocusNode();
  final formKey = GlobalKey<FormState>();
  final reasonFieldKey = GlobalKey<FormFieldState<String>>();
  var canSubmit = false;
  showDialog<void>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(l10n.driverActiveTripCancelTitle),
            content: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.driverActiveTripCancelHint),
                  const SizedBox(height: AppSpacing.s12),
                  TextFormField(
                    key: reasonFieldKey,
                    focusNode: reasonFocusNode,
                    controller: reasonController,
                    decoration: InputDecoration(
                      labelText: l10n.driverActiveTripCancelReasonLabel,
                    ),
                    textInputAction: TextInputAction.done,
                    maxLines: 2,
                    validator: AppValidators.compose([
                      AppValidators.requiredTrimmed(
                        message: l10n.driverActiveTripCancelReasonError,
                      ),
                      AppValidators.minLength(
                        min: 3,
                        message: l10n.driverActiveTripCancelReasonError,
                      ),
                      AppValidators.maxLength(
                        max: 240,
                        message: l10n.validationMaxLength240,
                      ),
                    ]),
                    onChanged: (_) {
                      setState(() {
                        canSubmit = reasonController.text.trim().length >= 3;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.driverActiveTripCancelDismiss),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.surface,
                  disabledBackgroundColor: AppColors.border,
                  disabledForegroundColor: AppColors.textTertiary,
                ),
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
                        final reason = reasonController.text.trim();
                        if (reason.isEmpty) {
                          return;
                        }
                        if (!context.mounted) {
                          return;
                        }
                        Navigator.of(context).pop();
                        await controller.cancelActiveTrip(reason: reason);
                      },
                child: Text(l10n.driverActiveTripCancelConfirm),
              ),
            ],
          );
        },
      );
    },
  ).whenComplete(() {
    reasonController.dispose();
    reasonFocusNode.dispose();
  });
}

void _handleDriverSurcharge(
  BuildContext context,
  AppLocalizations l10n,
  DriverActiveTripState tripState,
  DriverActiveTripController controller,
  bool isCriticalActionEnabled,
) {
  final trip = tripState.trip;
  if (trip == null) {
    return;
  }
  if (!isCriticalActionEnabled) {
    developer.log(
      'Ação crítica do motorista bloqueada por falta de internet para ${trip.id}.',
      name: 'DriverActiveTripScreen',
      level: 1000,
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.connectivityOfflineTitle)));
    return;
  }
  final amountController = TextEditingController();
  final reasonController = TextEditingController();
  final amountFocusNode = FocusNode();
  final reasonFocusNode = FocusNode();
  final formKey = GlobalKey<FormState>();
  final amountFieldKey = GlobalKey<FormFieldState<String>>();
  final reasonFieldKey = GlobalKey<FormFieldState<String>>();
  var canSubmit = false;
  showDialog<void>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(l10n.driverActiveTripSurchargeTitle),
            content: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.driverActiveTripSurchargeHint),
                  const SizedBox(height: AppSpacing.s12),
                  TextFormField(
                    key: amountFieldKey,
                    focusNode: amountFocusNode,
                    controller: amountController,
                    decoration: InputDecoration(
                      labelText: l10n.driverActiveTripSurchargeAmountLabel(
                        CurrencyFormatter.defaultCurrencySymbol,
                      ),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      AppInputFormatters.decimalLocalized(maxDecimalDigits: 2),
                    ],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    textInputAction: TextInputAction.next,
                    validator: AppValidators.moneyAmount(
                      currency: CurrencyCode.eur,
                      requiredMessage:
                          l10n.driverActiveTripSurchargeAmountError,
                      invalidMessage: l10n.driverActiveTripSurchargeAmountError,
                      outOfRangeMessage:
                          l10n.driverActiveTripSurchargeAmountError,
                    ),
                    onChanged: (_) {
                      final amountMinor = AppValidators.parseMoneyToMinor(
                        raw: amountController.text,
                        currency: CurrencyCode.eur,
                        requirePositive: true,
                      );
                      setState(() {
                        canSubmit =
                            amountMinor != null &&
                            amountMinor > 0 &&
                            reasonController.text.trim().length >= 3;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  TextFormField(
                    key: reasonFieldKey,
                    focusNode: reasonFocusNode,
                    controller: reasonController,
                    decoration: InputDecoration(
                      labelText: l10n.driverActiveTripSurchargeReasonLabel,
                    ),
                    textInputAction: TextInputAction.done,
                    maxLines: 2,
                    validator: AppValidators.compose([
                      AppValidators.requiredTrimmed(
                        message: l10n.driverActiveTripSurchargeReasonError,
                      ),
                      AppValidators.minLength(
                        min: 3,
                        message: l10n.driverActiveTripSurchargeReasonError,
                      ),
                      AppValidators.maxLength(
                        max: 240,
                        message: l10n.validationMaxLength240,
                      ),
                    ]),
                    onChanged: (_) {
                      final amountMinor = AppValidators.parseMoneyToMinor(
                        raw: amountController.text,
                        currency: CurrencyCode.eur,
                        requirePositive: true,
                      );
                      setState(() {
                        canSubmit =
                            amountMinor != null &&
                            amountMinor > 0 &&
                            reasonController.text.trim().length >= 3;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.driverActiveTripSurchargeDismiss),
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
                                  fieldKey: amountFieldKey,
                                  focusNode: amountFocusNode,
                                ),
                                FormFieldFocusTarget(
                                  fieldKey: reasonFieldKey,
                                  focusNode: reasonFocusNode,
                                ),
                              ],
                            );
                        if (!isValid) {
                          return;
                        }
                        final amountMinor = AppValidators.parseMoneyToMinor(
                          raw: amountController.text.trim(),
                          currency: CurrencyCode.eur,
                          requirePositive: true,
                        );
                        final reason = reasonController.text.trim();
                        if (amountMinor == null || amountMinor <= 0) {
                          return;
                        }
                        if (reason.isEmpty) {
                          return;
                        }
                        if (!context.mounted) {
                          return;
                        }
                        Navigator.of(context).pop();
                        await controller.proposeSurcharge(
                          amountMinor: amountMinor,
                          reason: reason,
                        );
                      },
                child: Text(l10n.driverActiveTripSurchargeSubmit),
              ),
            ],
          );
        },
      );
    },
  ).whenComplete(() {
    amountController.dispose();
    reasonController.dispose();
    amountFocusNode.dispose();
    reasonFocusNode.dispose();
  });
}
