import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../app/config/environment_config.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../../driver/domain/entities/driver_location.dart';
import '../../../driver/domain/providers/driver_domain_providers.dart';
import '../../../driver/domain/services/driver_marker_heading_calculator.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_extension_status.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/entities/trip_surcharge_status.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';
import '../providers/driver_active_trip_controller.dart';
import '../providers/driver_incoming_request_controller.dart';
import '../providers/driver_home_controller.dart';

class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  static final _showActiveTripProvider = StateProvider<bool>((ref) => true);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(driverHomeControllerProvider);
    final controller = ref.read(driverHomeControllerProvider.notifier);
    final activeTripState = ref.watch(driverActiveTripControllerProvider);
    final activeTripController =
        ref.read(driverActiveTripControllerProvider.notifier);
    final incomingRequestState =
        ref.watch(driverIncomingRequestControllerProvider);
    final incomingRequestController =
        ref.read(driverIncomingRequestControllerProvider.notifier);
    final profileState = ref.watch(currentUserProfileProvider);
    final headingCalculator =
        ref.watch(driverMarkerHeadingCalculatorProvider);
    final activeTrip = activeTripState.trip;
    final isActiveTripState = ref.watch(isActiveTripStateProvider);
    final canShowActiveTrip = activeTrip != null
        ? isActiveTripState(
            activeTrip.state,
            paymentStatus: activeTrip.payment.status,
          )
        : false;
    final showActiveTrip = ref.watch(_showActiveTripProvider);
    final shouldShowActiveTrip = canShowActiveTrip && showActiveTrip;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.driverHomeTitle),
        actions: [
          if (canShowActiveTrip)
            IconButton(
              tooltip: showActiveTrip
                  ? l10n.driverHomeGoToDashboard
                  : l10n.driverHomeGoToActiveTrip,
              icon: Icon(
                showActiveTrip ? Icons.dashboard_outlined : Icons.directions_car,
              ),
              onPressed: () {
                ref.read(_showActiveTripProvider.notifier).state =
                    !showActiveTrip;
              },
            ),
          _ProfileAvatar(profileState: profileState),
          IconButton(
            tooltip: l10n.driverTripsAction,
            icon: const Icon(Icons.list_alt),
            onPressed: () => Navigator.of(context).pushNamed('/driver/trips'),
          ),
          IconButton(
            tooltip: l10n.driverDailyEventsAction,
            icon: const Icon(Icons.event_note),
            onPressed: () =>
                Navigator.of(context).pushNamed('/driver/daily-events'),
          ),
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: shouldShowActiveTrip
            ? _ActiveTripBody(
                tripState: activeTripState,
                headingCalculator: headingCalculator,
                onMarkArrived: activeTripController.markArrived,
                onOpenNavigation: activeTripController.openPickupNavigation,
                onStartTrip: activeTripController.beginTrip,
                onMarkArrivedDestination:
                    activeTripController.markArrivedDestination,
                onRespondExtension: (isAccepted) =>
                    activeTripController.respondToExtension(
                  isAccepted: isAccepted,
                ),
                onOpenSurcharge: () => _handleDriverSurcharge(
                  context,
                  l10n,
                  activeTripState,
                  activeTripController,
                ),
                onCancelTrip: () => _handleDriverCancelTrip(
                  context,
                  l10n,
                  activeTripState,
                  activeTripController,
                ),
                errorMessage: activeTripState.errorType != null
                    ? _activeTripErrorMessage(
                        l10n,
                        activeTripState.errorType!,
                      )
                    : null,
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.driverHomeHeadline,
                      style: AppTypography.headline,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      l10n.driverHomeBody,
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    _AvailabilityCard(
                      isAvailable: state.isAvailable,
                      isLoading: state.isLoading,
                      helperText: state.isAvailable
                          ? l10n.driverAvailabilityActiveHint
                          : l10n.driverAvailabilityInactiveHint,
                      onChanged: (value) => controller.toggleAvailability(value),
                    ),
                    if (incomingRequestState.trip != null) ...[
                      const SizedBox(height: AppSpacing.s16),
                      _IncomingTripCard(
                        tripState: incomingRequestState,
                        onAccept: incomingRequestState.isActionLoading
                            ? null
                            : incomingRequestController.accept,
                        onDecline: incomingRequestState.isActionLoading
                            ? null
                            : incomingRequestController.decline,
                      ),
                    ],
                    if (state.errorType != null) ...[
                      const SizedBox(height: AppSpacing.s16),
                      _ErrorCard(
                        message: _errorMessage(l10n, state.errorType!),
                      ),
                    ],
                    if (activeTripState.errorType != null) ...[
                      const SizedBox(height: AppSpacing.s16),
                      _ErrorCard(
                        message: _activeTripErrorMessage(
                          l10n,
                          activeTripState.errorType!,
                        ),
                      ),
                    ],
                    if (incomingRequestState.errorType != null) ...[
                      const SizedBox(height: AppSpacing.s16),
                      _ErrorCard(
                        message: _incomingRequestErrorMessage(
                          l10n,
                          incomingRequestState.errorType!,
                        ),
                      ),
                    ],
                    if (incomingRequestState.trip == null) ...[
                      const SizedBox(height: AppSpacing.s24),
                      _EmptyTripCard(
                        title: l10n.driverNoActiveTripTitle,
                        description: l10n.driverNoActiveTripBody,
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  String _errorMessage(AppLocalizations l10n, DriverHomeErrorType errorType) {
    switch (errorType) {
      case DriverHomeErrorType.missingDriverId:
        return l10n.driverAvailabilityMissingDriverId;
      case DriverHomeErrorType.loadFailed:
        return l10n.driverAvailabilityLoadError;
      case DriverHomeErrorType.updateFailed:
        return l10n.driverAvailabilityUpdateError;
      case DriverHomeErrorType.locationFailed:
        return l10n.driverAvailabilityLocationError;
    }
  }

  String _incomingRequestErrorMessage(
    AppLocalizations l10n,
    DriverIncomingRequestErrorType errorType,
  ) {
    switch (errorType) {
      case DriverIncomingRequestErrorType.missingDriverId:
        return l10n.driverIncomingRequestMissingDriverId;
      case DriverIncomingRequestErrorType.loadFailed:
        return l10n.driverIncomingRequestLoadError;
      case DriverIncomingRequestErrorType.routeFailed:
        return l10n.driverIncomingRequestRouteError;
      case DriverIncomingRequestErrorType.actionFailed:
        return l10n.driverIncomingRequestActionError;
      case DriverIncomingRequestErrorType.requestExpired:
        return l10n.driverIncomingRequestExpired;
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
  ) {
    final trip = tripState.trip;
    if (trip == null) {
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
  ) {
    final trip = tripState.trip;
    if (trip == null) {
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
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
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
                      amountCents: (amountValue! * 100).round(),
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
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profileState});

  final AsyncValue<UserProfile?> profileState;

  @override
  Widget build(BuildContext context) {
    final photoUrl = profileState.maybeWhen(
      data: (profile) => profile?.photoUrl,
      orElse: () => null,
    );
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.s8),
      child: _AvatarBadge(photoUrl: photoUrl),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({required this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final imageProvider =
        photoUrl == null ? null : NetworkImage(photoUrl!);
    return Container(
      width: AppSpacing.s40,
      height: AppSpacing.s40,
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: imageProvider == null
          ? const Icon(
              Icons.person_outline,
              color: AppColors.icon,
            )
          : ClipOval(
              child: Image(
                image: imageProvider,
                fit: BoxFit.cover,
              ),
            ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({
    required this.isAvailable,
    required this.isLoading,
    required this.helperText,
    required this.onChanged,
  });

  final bool isAvailable;
  final bool isLoading;
  final String helperText;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.driverAvailabilityTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          SwitchListTile.adaptive(
            value: isAvailable,
            onChanged: isLoading ? null : onChanged,
            activeThumbColor: AppColors.brand,
            activeTrackColor: AppColors.brand.withAlpha(51),
            contentPadding: EdgeInsets.zero,
            title: Text(
              isAvailable
                  ? l10n.driverAvailabilityAvailable
                  : l10n.driverAvailabilityOffline,
              style: AppTypography.body,
            ),
            subtitle: Text(
              helperText,
              style: AppTypography.bodySmall,
            ),
          ),
          if (isLoading) ...[
            const SizedBox(height: AppSpacing.s8),
            Row(
              children: [
                const SizedBox(
                  width: AppSpacing.s16,
                  height: AppSpacing.s16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  l10n.driverAvailabilityUpdating,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyTripCard extends StatelessWidget {
  const _EmptyTripCard({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(description, style: AppTypography.body),
        ],
      ),
    );
  }
}

class _IncomingTripCard extends StatelessWidget {
  const _IncomingTripCard({
    required this.tripState,
    required this.onAccept,
    required this.onDecline,
  });

  final DriverIncomingRequestState tripState;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trip = tripState.trip;
    if (trip == null) {
      return const SizedBox.shrink();
    }
    final locale = Localizations.localeOf(context).toString();
    final distanceFormat = NumberFormat('#0.0', locale);
    final minuteFormat = NumberFormat.decimalPattern(locale);
    final distanceText = tripState.route == null
        ? l10n.driverIncomingRequestRouteLoading
        : l10n.driverIncomingRequestRouteEstimate(
            distanceFormat.format(tripState.route!.distanceKm),
            minuteFormat.format(tripState.route!.durationMinutes),
          );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.driverIncomingRequestTitle, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          Text(
            l10n.driverIncomingRequestPickupLabel,
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(trip.pickup.address, style: AppTypography.body),
          const SizedBox(height: AppSpacing.s12),
          Text(
            l10n.driverIncomingRequestDestinationLabel,
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(trip.destination.address, style: AppTypography.body),
          const SizedBox(height: AppSpacing.s12),
          Text(
            l10n.driverIncomingRequestRouteLabel,
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            distanceText,
            style: AppTypography.bodySmall.copyWith(color: AppColors.brand),
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  child: Text(l10n.driverIncomingRequestDecline),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  child: Text(l10n.driverIncomingRequestAccept),
                ),
              ),
            ],
          ),
          if (tripState.isActionLoading) ...[
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                const SizedBox(
                  width: AppSpacing.s16,
                  height: AppSpacing.s16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  l10n.driverIncomingRequestUpdating,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}

class _ExtensionRequestCard extends StatelessWidget {
  const _ExtensionRequestCard({
    required this.status,
    required this.isLoading,
    required this.onAccept,
    required this.onDecline,
  });

  final TripExtensionStatus status;
  final bool isLoading;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = _statusMessage(l10n);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.driverExtensionRequestTitle, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(
            message,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          if (status == TripExtensionStatus.requested) ...[
            const SizedBox(height: AppSpacing.s16),
            Row(
              children: [
                Expanded(
                  child: AppPrimaryButton(
                    label: l10n.driverExtensionRequestAccept,
                    onPressed: isLoading ? null : onAccept,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isLoading ? null : onDecline,
                    child: Text(l10n.driverExtensionRequestDecline),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _statusMessage(AppLocalizations l10n) {
    switch (status) {
      case TripExtensionStatus.none:
        return l10n.driverExtensionRequestWaiting;
      case TripExtensionStatus.requested:
        return l10n.driverExtensionRequestPending;
      case TripExtensionStatus.accepted:
        return l10n.driverExtensionRequestAccepted;
      case TripExtensionStatus.declined:
        return l10n.driverExtensionRequestDeclined;
    }
  }
}

class _ActiveTripBody extends StatelessWidget {
  const _ActiveTripBody({
    required this.tripState,
    required this.headingCalculator,
    required this.onOpenNavigation,
    required this.onMarkArrived,
    required this.onStartTrip,
    required this.onMarkArrivedDestination,
    required this.onRespondExtension,
    required this.onOpenSurcharge,
    required this.onCancelTrip,
    required this.errorMessage,
  });

  final DriverActiveTripState tripState;
  final DriverMarkerHeadingCalculator headingCalculator;
  final VoidCallback onOpenNavigation;
  final VoidCallback onMarkArrived;
  final VoidCallback onStartTrip;
  final VoidCallback onMarkArrivedDestination;
  final ValueChanged<bool> onRespondExtension;
  final VoidCallback onOpenSurcharge;
  final VoidCallback onCancelTrip;
  final String? errorMessage;

  static const bool _enableExtensionWindowPhase = false;

  @override
  Widget build(BuildContext context) {
    final trip = tripState.trip;
    if (trip == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final route = tripState.route;
    final locale = Localizations.localeOf(context).toString();
    final distanceFormat = NumberFormat('#0.0', locale);
    final minuteFormat = NumberFormat.decimalPattern(locale);
    final routeLabel = tripState.isLoading || route == null
        ? l10n.driverActiveTripRouteLoading
        : l10n.driverActiveTripRouteEstimate(
            distanceFormat.format(route.distanceKm),
            minuteFormat.format(route.durationMinutes),
          );
    final canMarkArrived = trip.state == TripState.driverEnRoute;
    final canStartTrip = trip.state == TripState.driverArrived;
    final canMarkArrivedDestination = trip.state == TripState.inTrip;
    final canCancelTrip = tripState.canCancelTrip;
    final canProposeSurcharge =
        trip.surchargeRequest.status == TripSurchargeStatus.none ||
            trip.surchargeRequest.status == TripSurchargeStatus.rejected;
    final isActionLoading = tripState.isActionLoading;
    final isNavigationLaunching = tripState.isNavigationLaunching;
    final extensionStatus = trip.extensionRequest.status;
    final showExtensionCard =
        _enableExtensionWindowPhase && trip.state == TripState.extensionWindow;
    final canOpenNavigation = tripState.canOpenExternalNavigation;

    final String? nextStepLabel;
    final VoidCallback? nextStepAction;
    if (canMarkArrived) {
      nextStepLabel = l10n.driverActiveTripMarkArrived;
      nextStepAction = onMarkArrived;
    } else if (canStartTrip) {
      nextStepLabel = l10n.driverActiveTripStartTrip;
      nextStepAction = onStartTrip;
    } else if (canMarkArrivedDestination) {
      nextStepLabel = l10n.driverActiveTripArrivedDestination;
      nextStepAction = onMarkArrivedDestination;
    } else {
      nextStepLabel = null;
      nextStepAction = null;
    }

    return Column(
      children: [
        _StatusBanner(statusLabel: _driverTripStatusLabel(l10n, trip.state)),
        Expanded(
          child: Stack(
            children: [
              _ActiveTripMapView(
                trip: trip,
                route: route,
                driverLocation: tripState.driverLocation,
                isLoading: tripState.isLoading,
                errorMessage: _mapErrorMessage(l10n, tripState.errorType),
                headingCalculator: headingCalculator,
              ),
              Positioned(
                right: AppSpacing.s16,
                bottom: AppSpacing.s16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (canOpenNavigation)
                      FloatingActionButton.small(
                        heroTag: 'driver-navigation',
                        onPressed:
                            isNavigationLaunching ? null : onOpenNavigation,
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.brand,
                        tooltip: l10n.driverActiveTripOpenNavigation,
                        child: const Icon(Icons.navigation),
                      ),
                    if (canOpenNavigation)
                      const SizedBox(height: AppSpacing.s12),
                    FloatingActionButton.small(
                      heroTag: 'driver-actions',
                      onPressed: () => _showDriverActionsSheet(
                        context: context,
                        l10n: l10n,
                        pickupAddress: trip.pickup.address,
                        routeLabel: routeLabel,
                        canOpenNavigation: canOpenNavigation,
                        isNavigationLaunching: isNavigationLaunching,
                        onOpenNavigation: onOpenNavigation,
                        canCancelTrip: canCancelTrip,
                        isActionLoading: isActionLoading,
                        onCancelTrip: onCancelTrip,
                        canProposeSurcharge: canProposeSurcharge,
                        isSurchargeSubmitting: tripState.isSurchargeSubmitting,
                        onOpenSurcharge: onOpenSurcharge,
                        showExtensionCard: showExtensionCard,
                        extensionStatus: extensionStatus,
                        onRespondExtension: onRespondExtension,
                      ),
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.brand,
                      tooltip: l10n.driverActiveTripActions,
                      child: const Icon(Icons.more_horiz),
                    ),
                    if (nextStepLabel != null) ...[
                      const SizedBox(height: AppSpacing.s12),
                      FloatingActionButton.extended(
                        heroTag: 'driver-next-step',
                        onPressed: isActionLoading ? null : nextStepAction,
                        label: Text(nextStepLabel),
                        icon: const Icon(Icons.check_circle_outline),
                        backgroundColor: AppColors.brand,
                        foregroundColor: AppColors.surface,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDriverActionsSheet({
    required BuildContext context,
    required AppLocalizations l10n,
    required String pickupAddress,
    required String routeLabel,
    required bool canOpenNavigation,
    required bool isNavigationLaunching,
    required VoidCallback onOpenNavigation,
    required bool canCancelTrip,
    required bool isActionLoading,
    required VoidCallback onCancelTrip,
    required bool canProposeSurcharge,
    required bool isSurchargeSubmitting,
    required VoidCallback onOpenSurcharge,
    required bool showExtensionCard,
    required TripExtensionStatus extensionStatus,
    required ValueChanged<bool> onRespondExtension,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.s24),
        ),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.driverActiveTripPickupLabel,
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(pickupAddress, style: AppTypography.body),
              const SizedBox(height: AppSpacing.s12),
              Text(
                l10n.driverActiveTripRouteLabel,
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                routeLabel,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.brand,
                ),
              ),
              if (canOpenNavigation) ...[
                const SizedBox(height: AppSpacing.s16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed:
                        isNavigationLaunching ? null : onOpenNavigation,
                    child: Text(l10n.driverActiveTripOpenNavigation),
                  ),
                ),
              ],
              if (showExtensionCard) ...[
                const SizedBox(height: AppSpacing.s16),
                _ExtensionRequestCard(
                  status: extensionStatus,
                  isLoading: isActionLoading,
                  onAccept: () => onRespondExtension(true),
                  onDecline: () => onRespondExtension(false),
                ),
              ],
              if (canCancelTrip) ...[
                const SizedBox(height: AppSpacing.s12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isActionLoading ? null : onCancelTrip,
                    child: Text(l10n.driverActiveTripCancelButton),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: isSurchargeSubmitting || !canProposeSurcharge
                      ? null
                      : onOpenSurcharge,
                  child: Text(l10n.driverActiveTripSurchargeAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _mapErrorMessage(
    AppLocalizations l10n,
    DriverActiveTripErrorType? errorType,
  ) {
    if (errorType == DriverActiveTripErrorType.routeFailed) {
      return l10n.driverActiveTripRouteError;
    }
    if (errorType == DriverActiveTripErrorType.locationFailed) {
      return l10n.driverActiveTripLocationError;
    }
    return null;
  }
}

class _ActiveTripMapView extends StatefulWidget {
  const _ActiveTripMapView({
    required this.trip,
    required this.route,
    required this.driverLocation,
    required this.isLoading,
    required this.errorMessage,
    required this.headingCalculator,
  });

  final Trip trip;
  final TripRouteEstimate? route;
  final DriverLocation? driverLocation;
  final bool isLoading;
  final String? errorMessage;
  final DriverMarkerHeadingCalculator headingCalculator;

  @override
  State<_ActiveTripMapView> createState() => _ActiveTripMapViewState();
}

class _ActiveTripMapViewState extends State<_ActiveTripMapView> {
  Set<Marker> _markers = const {};
  Set<Polyline> _polylines = const {};
  TripRouteEstimate? _route;
  int? _polylinePointCount;
  LatLng? _pickup;
  LatLng? _driver;
  double? _driverHeading;
  BitmapDescriptor? _driverMarkerIcon;
  bool _isLoadingDriverIcon = false;
  bool _shouldRefreshDriverIcon = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDriverMarkerIconIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
      return _MapPlaceholder(
        message: l10n.driverActiveTripMapMissingKey,
      );
    }
    if (widget.errorMessage != null) {
      return _MapPlaceholder(message: widget.errorMessage!);
    }
    if (widget.isLoading && widget.route == null) {
      return _MapPlaceholder(
        message: l10n.driverActiveTripMapLoading,
        showLoader: true,
      );
    }
    final pickup = LatLng(
      widget.trip.pickup.latitude,
      widget.trip.pickup.longitude,
    );
    if (widget.route != null) {
      _updateOverlaysIfNeeded(
        l10n: l10n,
        pickup: pickup,
        driverLocation: widget.driverLocation,
        route: widget.route!,
      );
    } else {
      _updateOverlaysWithoutRoute(
        l10n: l10n,
        pickup: pickup,
        driverLocation: widget.driverLocation,
      );
    }
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      markers: _markers,
      polylines: _polylines,
    );
  }

  void _updateOverlaysIfNeeded({
    required AppLocalizations l10n,
    required LatLng pickup,
    required DriverLocation? driverLocation,
    required TripRouteEstimate route,
  }) {
    final driver = driverLocation == null
        ? null
        : LatLng(driverLocation.latitude, driverLocation.longitude);
    final shouldUpdate = _route != route ||
        _polylinePointCount != route.polylinePoints.length ||
        !_samePosition(_pickup, pickup) ||
        !_samePosition(_driver, driver) ||
        !_sameHeading(_driverHeading, driverLocation?.heading) ||
        _shouldRefreshDriverIcon;
    if (!shouldUpdate) {
      return;
    }
    _route = route;
    _polylinePointCount = route.polylinePoints.length;
    _pickup = pickup;
    _driver = driver;
    _driverHeading = driverLocation?.heading;
    _shouldRefreshDriverIcon = false;
    _markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: pickup,
        infoWindow: InfoWindow(
          title: l10n.driverActiveTripPickupMarker,
        ),
      ),
      if (driver != null)
        Marker(
          markerId: const MarkerId('driver'),
          position: driver,
          icon: _driverMarkerIcon ?? BitmapDescriptor.defaultMarker,
          flat: true,
          anchor: const Offset(0.5, 0.5),
          rotation: widget.headingCalculator.toMapRotation(driverLocation),
          infoWindow: InfoWindow(
            title: l10n.driverActiveTripDriverMarker,
          ),
        ),
    };
    _polylines = <Polyline>{
      Polyline(
        polylineId: const PolylineId('route'),
        points: route.polylinePoints
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList(),
        color: AppColors.brand,
        width: 4,
      ),
    };
    developer.log(
      'Overlays recomputed for trip ${widget.trip.id} (points: ${route.polylinePoints.length}).',
      name: '_ActiveTripMapView',
    );
    if (driverLocation != null) {
      developer.log(
        'Driver marker updated (heading: ${driverLocation.heading}, rotation: ${widget.headingCalculator.toMapRotation(driverLocation)}).',
        name: '_ActiveTripMapView',
      );
    }
  }

  void _updateOverlaysWithoutRoute({
    required AppLocalizations l10n,
    required LatLng pickup,
    required DriverLocation? driverLocation,
  }) {
    final driver = driverLocation == null
        ? null
        : LatLng(driverLocation.latitude, driverLocation.longitude);
    final shouldUpdate = _route != null ||
        !_samePosition(_pickup, pickup) ||
        !_samePosition(_driver, driver) ||
        !_sameHeading(_driverHeading, driverLocation?.heading) ||
        _shouldRefreshDriverIcon;
    if (!shouldUpdate) {
      return;
    }
    _route = null;
    _polylinePointCount = null;
    _pickup = pickup;
    _driver = driver;
    _driverHeading = driverLocation?.heading;
    _shouldRefreshDriverIcon = false;
    _markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: pickup,
        infoWindow: InfoWindow(
          title: l10n.driverActiveTripPickupMarker,
        ),
      ),
      if (driver != null)
        Marker(
          markerId: const MarkerId('driver'),
          position: driver,
          icon: _driverMarkerIcon ?? BitmapDescriptor.defaultMarker,
          flat: true,
          anchor: const Offset(0.5, 0.5),
          rotation: widget.headingCalculator.toMapRotation(driverLocation),
          infoWindow: InfoWindow(
            title: l10n.driverActiveTripDriverMarker,
          ),
        ),
    };
    _polylines = const <Polyline>{};
  }

  bool _samePosition(LatLng? first, LatLng? second) {
    if (first == null && second == null) {
      return true;
    }
    if (first == null || second == null) {
      return false;
    }
    return first.latitude == second.latitude &&
        first.longitude == second.longitude;
  }

  bool _sameHeading(double? first, double? second) {
    if (first == null && second == null) {
      return true;
    }
    if (first == null || second == null) {
      return false;
    }
    return first == second;
  }

  Future<void> _loadDriverMarkerIconIfNeeded() async {
    if (_driverMarkerIcon != null || _isLoadingDriverIcon) {
      return;
    }
    _isLoadingDriverIcon = true;
    try {
      final configuration = createLocalImageConfiguration(context);
      final icon = await BitmapDescriptor.asset(
        configuration,
        'assets/icons/car_top.png',
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _driverMarkerIcon = icon;
        _shouldRefreshDriverIcon = true;
        _isLoadingDriverIcon = false;
      });
      developer.log(
        'Driver marker icon loaded.',
        name: '_ActiveTripMapView',
      );
    } catch (error, stackTrace) {
      _isLoadingDriverIcon = false;
      developer.log(
        'Failed to load driver marker icon.',
        name: '_ActiveTripMapView',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.statusLabel});

  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s24,
        vertical: AppSpacing.s16,
      ),
      color: AppColors.surface,
      child: Text(
        statusLabel,
        style: AppTypography.title.copyWith(color: AppColors.brand),
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({
    required this.message,
    this.showLoader = false,
  });

  final String message;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showLoader) ...[
                const SizedBox(
                  width: AppSpacing.s24,
                  height: AppSpacing.s24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(height: AppSpacing.s12),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.body,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _driverTripStatusLabel(AppLocalizations l10n, TripState state) {
  switch (state) {
    case TripState.driverEnRoute:
      return l10n.driverActiveTripStatusEnRoute;
    case TripState.driverArrived:
      return l10n.driverActiveTripStatusArrived;
    case TripState.inTrip:
      return l10n.driverActiveTripStatusInTrip;
    case TripState.arrivedDestination:
      return l10n.driverActiveTripStatusArrivedDestination;
    case TripState.extensionWindow:
      return l10n.driverActiveTripStatusExtensionWindow;
    case TripState.cancelledByClient:
      return l10n.driverActiveTripStatusCancelledByClient;
    case TripState.cancelledByDriver:
      return l10n.driverActiveTripStatusCancelledByDriver;
    case TripState.noShow:
      return l10n.driverActiveTripStatusNoShow;
    case TripState.requested:
    case TripState.driverAssignedWaitingAcceptance:
    case TripState.driverAccepted:
    case TripState.driverDeclined:
    case TripState.noDriversAvailable:
    case TripState.completed:
    case TripState.chargeApplied:
      return l10n.driverActiveTripStatusEnRoute;
  }
}
