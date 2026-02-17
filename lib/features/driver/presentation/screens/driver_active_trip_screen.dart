import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/application/providers/app_feature_flags_provider.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../driver/application/providers/driver_domain_providers.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/presentation/providers/critical_trip_action_availability_provider.dart';
import '../../../trips/domain/entities/trip_phase.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../providers/driver_active_trip_controller.dart';
import '../screens/driver_home_screen.dart';

class DriverActiveTripScreen extends ConsumerStatefulWidget {
  const DriverActiveTripScreen({super.key});

  @override
  ConsumerState<DriverActiveTripScreen> createState() {
    return _DriverActiveTripScreenState();
  }
}

class _DriverActiveTripScreenState
    extends ConsumerState<DriverActiveTripScreen> {
  bool _hasRedirected = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeTripState = ref.watch(driverActiveTripControllerProvider);
    final activeTripController = ref.read(
      driverActiveTripControllerProvider.notifier,
    );
    final headingCalculator = ref.watch(driverMarkerHeadingCalculatorProvider);
    final deriveTripPhase = ref.watch(deriveTripPhaseProvider);
    final activeTrip = activeTripState.trip;
    final isCriticalActionEnabled = ref.watch(
      criticalTripActionAvailabilityProvider,
    );
    final appFeatureFlags = ref.watch(appFeatureFlagsProvider);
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
      return const _DriverTripRedirectLoading();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.driverHomeTitle),
        actions: [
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
              Navigator.of(context).pushReplacementNamed(AppRoutes.driverHome);
            },
          ),
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: ActiveTripBody(
          tripState: activeTripState,
          headingCalculator: headingCalculator,
          onMarkArrived: activeTripController.markArrived,
          onOpenNavigation: activeTripController.openPickupNavigation,
          onStartTrip: activeTripController.beginTrip,
          onMarkArrivedDestination: activeTripController.markArrivedDestination,
          onRespondExtension: (isAccepted) =>
              activeTripController.respondToExtension(isAccepted: isAccepted),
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
          isExtensionWindowPhaseEnabled:
              appFeatureFlags.enableTripExtensionWindowPhase,
          errorMessage: activeTripState.errorType != null
              ? _activeTripErrorMessage(l10n, activeTripState.errorType!)
              : null,
        ),
      ),
    );
  }
}

String? _cancellationFeedbackMessage(AppLocalizations l10n, TripState state) {
  if (state == TripState.cancelledByClient) {
    return 'Viagem ${l10n.driverActiveTripStatusCancelledByClient}.';
  }
  if (state == TripState.cancelledByDriver) {
    return 'Viagem ${l10n.driverActiveTripStatusCancelledByDriver}.';
  }
  if (state == TripState.noShow) {
    return 'Viagem ${l10n.driverActiveTripStatusNoShow}.';
  }
  return null;
}

class _DriverTripRedirectLoading extends StatelessWidget {
  const _DriverTripRedirectLoading();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ContextualStateView(
        title: 'A abrir viagem ativa',
        message: 'A sincronizar o estado atual da viagem do motorista.',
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
  var showError = false;
  showDialog<void>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(l10n.driverActiveTripCancelTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.driverActiveTripCancelHint),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: reasonController,
                  decoration: InputDecoration(
                    labelText: l10n.driverActiveTripCancelReasonLabel,
                    errorText: showError
                        ? l10n.driverActiveTripCancelReasonError
                        : null,
                  ),
                  textInputAction: TextInputAction.done,
                  maxLines: 2,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.driverActiveTripCancelDismiss),
              ),
              TextButton(
                onPressed: () {
                  final reason = reasonController.text.trim();
                  if (reason.isEmpty) {
                    setState(() {
                      showError = true;
                    });
                    return;
                  }
                  Navigator.of(context).pop();
                  controller.cancelActiveTrip(reason: reason);
                },
                child: Text(l10n.driverActiveTripCancelConfirm),
              ),
            ],
          );
        },
      );
    },
  );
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
  var showAmountError = false;
  var showReasonError = false;
  showDialog<void>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(l10n.driverActiveTripSurchargeTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.driverActiveTripSurchargeHint),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: l10n.driverActiveTripSurchargeAmountLabel(
                      CurrencyFormatter.defaultCurrencySymbol,
                    ),
                    errorText: showAmountError
                        ? l10n.driverActiveTripSurchargeAmountError
                        : null,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: reasonController,
                  decoration: InputDecoration(
                    labelText: l10n.driverActiveTripSurchargeReasonLabel,
                    errorText: showReasonError
                        ? l10n.driverActiveTripSurchargeReasonError
                        : null,
                  ),
                  textInputAction: TextInputAction.done,
                  maxLines: 2,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.driverActiveTripSurchargeDismiss),
              ),
              TextButton(
                onPressed: () {
                  final rawAmount = amountController.text.trim();
                  final normalized = rawAmount.replaceAll(',', '.');
                  final amountValue = double.tryParse(normalized);
                  final reason = reasonController.text.trim();
                  setState(() {
                    showAmountError = amountValue == null || amountValue <= 0;
                    showReasonError = reason.isEmpty;
                  });
                  if (showAmountError || showReasonError) {
                    return;
                  }
                  Navigator.of(context).pop();
                  controller.proposeSurcharge(
                    amountMinor: (amountValue! * 100).round(),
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
  );
}
