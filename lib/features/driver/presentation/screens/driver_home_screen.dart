import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../app/config/environment_config.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../../driver/domain/entities/driver_location.dart';
import '../../../driver/domain/entities/driver_status.dart';
import '../../../driver/domain/services/driver_marker_motion_interpolator.dart';
import '../../../driver/domain/services/driver_marker_heading_calculator.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_phase.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_closed_reason.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_error_code.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_status.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/entities/trip_surcharge_status.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/presentation/mappers/post_charge_extension_feedback_ui_mapper.dart';
import '../../../trips/presentation/models/post_charge_extension_feedback_ui_model.dart';
import '../../../trips/presentation/widgets/post_charge_extension_countdown_text.dart';
import '../../../trips/presentation/providers/trip_status_timer_provider.dart';
import '../providers/driver_active_trip_controller.dart';
import '../providers/driver_background_tracking_runtime_controller.dart';
import '../providers/driver_daily_events_badge_provider.dart';
import '../providers/driver_incoming_request_controller.dart';
import '../providers/driver_home_controller.dart';
import '../providers/driver_post_charge_extension_action_controller.dart';
import '../providers/driver_post_charge_extension_trip_provider.dart';
import '../providers/driver_status_provider.dart';
import '../widgets/driver_background_tracking_permission_banner.dart';

final _driverPostChargeFeedbackDedupKeyProvider = StateProvider<String?>(
  (ref) => null,
);
final _driverPostChargeSuppressDropTripIdProvider = StateProvider<String?>(
  (ref) => null,
);
final _driverPostChargeDebugLogKeyProvider = StateProvider<String?>(
  (ref) => null,
);
const _driverPostChargeFeedbackMapper = PostChargeExtensionFeedbackUiMapper();

class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  static final driverDashboardOverrideProvider = StateProvider<bool>(
    (ref) => false,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(driverHomeControllerProvider);
    final controller = ref.read(driverHomeControllerProvider.notifier);
    final authStatus = ref.watch(authStatusProvider).asData?.value;
    final activeTripState = ref.watch(driverActiveTripControllerProvider);
    final incomingRequestState = ref.watch(
      driverIncomingRequestControllerProvider,
    );
    final incomingRequestController = ref.read(
      driverIncomingRequestControllerProvider.notifier,
    );
    final profileState = ref.watch(currentUserProfileProvider);
    final postChargeExtensionTripAsync = ref.watch(
      driverPostChargeExtensionTripProvider,
    );
    final driverStatusAsync = ref.watch(driverStatusProvider);
    final postChargeExtensionTrip = postChargeExtensionTripAsync.maybeWhen(
      data: (trip) => trip,
      orElse: () => null,
    );
    final postChargeBusyUiState = _deriveDriverPostChargeBusyUiState(
      driverStatusAsync,
      tripId: postChargeExtensionTrip?.id,
    );
    final activeTrip = activeTripState.trip;
    final backgroundTrackingRuntimeState = ref.watch(
      driverBackgroundTrackingRuntimeControllerProvider,
    );
    final deriveTripPhase = ref.watch(deriveTripPhaseProvider);
    final canShowActiveTrip = activeTrip != null
        ? _canShowDriverActiveTrip(deriveTripPhase(activeTrip))
        : false;
    final stayOnDashboard = ref.watch(driverDashboardOverrideProvider);

    ref.listen<DriverActiveTripState>(driverActiveTripControllerProvider, (
      previous,
      next,
    ) {
      final hadTrip = previous?.trip != null;
      if (hadTrip && next.trip == null) {
        controller.refresh();
      }
    });

    ref.listen<DriverPostChargeExtensionActionState>(
      driverPostChargeExtensionActionControllerProvider,
      (previous, next) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        if (messenger == null) {
          return;
        }
        if (next.errorMessage != null &&
            next.errorMessage != previous?.errorMessage) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.driverPostChargeExtensionActionErrorSnack),
            ),
          );
          ref
              .read(driverPostChargeExtensionActionControllerProvider.notifier)
              .clearOutcome();
        }
        if (next.success != null && next.success != previous?.success) {
          final resultChanged = next.lastResult != previous?.lastResult;
          final result = resultChanged ? next.lastResult : null;
          if (result != null && result.isClosedTerminal) {
            ref
                    .read(_driverPostChargeSuppressDropTripIdProvider.notifier)
                    .state =
                result.tripId;
          }
          final message = result == null
              ? switch (next.success!) {
                  DriverPostChargeExtensionActionSuccess.accepted =>
                    l10n.driverPostChargeExtensionAcceptedSnack,
                  DriverPostChargeExtensionActionSuccess.declined =>
                    l10n.driverPostChargeExtensionDeclinedSnack,
                }
              : _postChargeFeedbackText(
                  _driverPostChargeFeedbackMapper.buildFromActionResult(
                    l10n: l10n,
                    audience: PostChargeExtensionFeedbackAudience.driver,
                    result: result,
                  ),
                );
          messenger.showSnackBar(SnackBar(content: Text(message)));
          ref.invalidate(driverStatusProvider);
          ref
              .read(driverPostChargeExtensionActionControllerProvider.notifier)
              .clearOutcome();
        }
      },
    );

    ref.listen<AsyncValue<Trip?>>(driverPostChargeExtensionTripProvider, (
      previous,
      next,
    ) {
      if (next is! AsyncData<Trip?>) {
        return;
      }
      final previousTrip = previous is AsyncData<Trip?> ? previous.value : null;
      final nextTrip = next.value;
      if (previousTrip == null || nextTrip != null) {
        return;
      }
      final suppressedTripId = ref.read(
        _driverPostChargeSuppressDropTripIdProvider,
      );
      if (suppressedTripId == previousTrip.id) {
        ref.read(_driverPostChargeSuppressDropTripIdProvider.notifier).state =
            null;
        if (kDebugMode) {
          developer.log(
            'Watcher drop de extensão pós-cobrança suprimido por ação local '
            '(trip=${previousTrip.id}).',
            name: 'DriverHomeScreen',
          );
        }
        return;
      }
      unawaited(
        _handleDriverPostChargeWatcherDrop(
          context: context,
          ref: ref,
          previousTrip: previousTrip,
        ),
      );
    });

    if (!canShowActiveTrip && stayOnDashboard) {
      ref.read(driverDashboardOverrideProvider.notifier).state = false;
    }

    if (canShowActiveTrip && !stayOnDashboard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) {
          return;
        }
        final latestTrip = ref.read(driverActiveTripControllerProvider).trip;
        final latestStayOnDashboard = ref.read(driverDashboardOverrideProvider);
        final latestCanShowActiveTrip = latestTrip != null
            ? _canShowDriverActiveTrip(
                ref.read(deriveTripPhaseProvider)(latestTrip),
              )
            : false;
        if (!latestCanShowActiveTrip || latestStayOnDashboard) {
          developer.log(
            'Redirecionamento para viagem ativa ignorado (estado atualizado).',
            name: 'DriverHomeScreen',
          );
          return;
        }
        final currentRoute = ModalRoute.of(context)?.settings.name;
        if (currentRoute == AppRoutes.driverTripCurrent) {
          return;
        }
        developer.log(
          'A redirecionar para viagem ativa ${latestTrip.id}.',
          name: 'DriverHomeScreen',
        );
        Navigator.of(context).pushReplacementNamed(AppRoutes.driverTripCurrent);
      });
      return const _DriverTripRedirectLoading();
    }

    if (state.errorType == DriverHomeErrorType.missingDriverId &&
        (authStatus?.isAvailable ?? false)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.refresh();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.driverHomeTitle),
        actions: [
          _ProfileAvatar(profileState: profileState),
          IconButton(
            tooltip: l10n.driverTripsAction,
            icon: const Icon(Icons.list_alt),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.driverTrips),
          ),
          const _DriverDailyEventsActionButton(),
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.driverHomeHeadline, style: AppTypography.headline),
              const SizedBox(height: AppSpacing.s8),
              Text(l10n.driverHomeBody, style: AppTypography.body),
              const SizedBox(height: AppSpacing.s24),
              _AvailabilityCard(
                isAvailable: state.isAvailable,
                isLoading: state.isLoading,
                helperText: state.isAvailable
                    ? l10n.driverAvailabilityActiveHint
                    : l10n.driverAvailabilityInactiveHint,
                onChanged: (value) => controller.toggleAvailability(value),
              ),
              if (canShowActiveTrip && stayOnDashboard) ...[
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: l10n.driverHomeGoToActiveTrip,
                  onPressed: () {
                    ref.read(driverDashboardOverrideProvider.notifier).state =
                        false;
                    Navigator.of(
                      context,
                    ).pushReplacementNamed(AppRoutes.driverTripCurrent);
                  },
                ),
                if (backgroundTrackingRuntimeState
                    .shouldShowPermissionGate) ...[
                  const SizedBox(height: AppSpacing.s16),
                  const DriverBackgroundTrackingPermissionBanner(),
                ],
              ],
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
                  onRetry: controller.refresh,
                ),
              ],
              if (activeTripState.errorType != null) ...[
                const SizedBox(height: AppSpacing.s16),
                _ErrorCard(
                  message: _activeTripErrorMessage(
                    l10n,
                    activeTripState.errorType!,
                  ),
                  onRetry: () =>
                      ref.invalidate(driverActiveTripControllerProvider),
                ),
              ],
              if (incomingRequestState.errorType != null) ...[
                const SizedBox(height: AppSpacing.s16),
                _ErrorCard(
                  message: _incomingRequestErrorMessage(
                    l10n,
                    incomingRequestState.errorType!,
                  ),
                  onRetry: () =>
                      ref.invalidate(driverIncomingRequestControllerProvider),
                ),
              ],
              if (postChargeExtensionTripAsync.hasError) ...[
                const SizedBox(height: AppSpacing.s16),
                _ErrorCard(
                  message: l10n.driverPostChargeExtensionSyncError,
                  onRetry: () =>
                      ref.invalidate(driverPostChargeExtensionTripProvider),
                ),
              ],
              if (incomingRequestState.trip == null &&
                  !canShowActiveTrip &&
                  !activeTripState.isLoading &&
                  postChargeExtensionTrip != null) ...[
                const SizedBox(height: AppSpacing.s16),
                _DriverPostChargeExtensionCard(
                  trip: postChargeExtensionTrip,
                  busyUiState: postChargeBusyUiState,
                  onRefreshDriverStatus: () =>
                      ref.invalidate(driverStatusProvider),
                ),
              ],
              if (incomingRequestState.trip == null &&
                  !canShowActiveTrip &&
                  !activeTripState.isLoading &&
                  postChargeExtensionTrip == null) ...[
                const SizedBox(height: AppSpacing.s24),
                _EmptyTripCard(
                  title: l10n.driverNoActiveTripTitle,
                  description: l10n.driverNoActiveTripBody,
                  actionLabel: l10n.driverHomeViewTripHistoryAction,
                  onAction: () =>
                      Navigator.of(context).pushNamed('/driver/trips'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

bool _canShowDriverActiveTrip(TripPhase phase) {
  return phase == TripPhase.inProgress ||
      phase == TripPhase.postTripPendingPayment;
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

class _DriverDailyEventsActionButton extends ConsumerWidget {
  const _DriverDailyEventsActionButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final badgeState = ref.watch(driverDailyEventsBadgeProvider);
    final hasPendingItems =
        badgeState.errorMessage == null && badgeState.hasPendingItems;
    final semanticsLabel = hasPendingItems
        ? l10n.driverDailyEventsActionPendingSemantics
        : l10n.driverDailyEventsAction;
    final icon = hasPendingItems
        ? Badge(
            backgroundColor: AppColors.error,
            child: const Icon(Icons.event_note),
          )
        : const Icon(Icons.event_note);
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: IconButton(
          tooltip: l10n.driverDailyEventsAction,
          icon: icon,
          onPressed: () async {
            await Navigator.of(context).pushNamed(AppRoutes.driverDailyEvents);
            if (!context.mounted) {
              return;
            }
            unawaited(
              ref.read(driverDailyEventsBadgeProvider.notifier).refresh(),
            );
          },
        ),
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({required this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final imageProvider = photoUrl == null ? null : NetworkImage(photoUrl!);
    return Container(
      width: AppSpacing.s40,
      height: AppSpacing.s40,
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: imageProvider == null
          ? const Icon(Icons.person_outline, color: AppColors.icon)
          : ClipOval(
              child: Image(image: imageProvider, fit: BoxFit.cover),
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
          Text(l10n.driverAvailabilityTitle, style: AppTypography.title),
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
            subtitle: Text(helperText, style: AppTypography.bodySmall),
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
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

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
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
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
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  child: Text(l10n.driverIncomingRequestDecline),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.surface,
                  ),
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
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          OutlinedButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context).retryAction),
          ),
        ],
      ),
    );
  }
}

class _DriverPostChargeBusyUiState {
  const _DriverPostChargeBusyUiState({
    required this.isLoading,
    required this.hasError,
    required this.isBusy,
    required this.currentTripId,
    required this.isBusyForThisTrip,
    required this.isBusyForAnotherTrip,
  });

  final bool isLoading;
  final bool hasError;
  final bool isBusy;
  final String? currentTripId;
  final bool isBusyForThisTrip;
  final bool isBusyForAnotherTrip;

  bool get canAttemptAccept => !isBusyForAnotherTrip;
}

_DriverPostChargeBusyUiState _deriveDriverPostChargeBusyUiState(
  AsyncValue<DriverStatus> driverStatusAsync, {
  required String? tripId,
}) {
  return driverStatusAsync.when(
    data: (status) {
      final currentTripId = status.currentTripId;
      final isBusy = (status.isBusy ?? false) || currentTripId != null;
      final isBusyForThisTrip =
          tripId != null &&
          tripId.isNotEmpty &&
          currentTripId != null &&
          currentTripId == tripId;
      final isBusyForAnotherTrip =
          tripId != null &&
          tripId.isNotEmpty &&
          currentTripId != null &&
          currentTripId != tripId &&
          isBusy;
      return _DriverPostChargeBusyUiState(
        isLoading: false,
        hasError: false,
        isBusy: isBusy,
        currentTripId: currentTripId,
        isBusyForThisTrip: isBusyForThisTrip,
        isBusyForAnotherTrip: isBusyForAnotherTrip,
      );
    },
    loading: () => const _DriverPostChargeBusyUiState(
      isLoading: true,
      hasError: false,
      isBusy: false,
      currentTripId: null,
      isBusyForThisTrip: false,
      isBusyForAnotherTrip: false,
    ),
    error: (_, _) => const _DriverPostChargeBusyUiState(
      isLoading: false,
      hasError: true,
      isBusy: false,
      currentTripId: null,
      isBusyForThisTrip: false,
      isBusyForAnotherTrip: false,
    ),
  );
}

class _DriverPostChargeExtensionCard extends ConsumerWidget {
  const _DriverPostChargeExtensionCard({
    required this.trip,
    required this.busyUiState,
    required this.onRefreshDriverStatus,
  });

  final Trip trip;
  final _DriverPostChargeBusyUiState busyUiState;
  final VoidCallback onRefreshDriverStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = trip.postChargeExtension;
    final l10n = AppLocalizations.of(context);
    final cycle = flow.currentCycle;
    final actionState = ref.watch(
      driverPostChargeExtensionActionControllerProvider,
    );
    final actionController = ref.read(
      driverPostChargeExtensionActionControllerProvider.notifier,
    );
    _debugLogDriverPostChargeBusyInconsistency(
      ref: ref,
      tripId: trip.id,
      flowStatus: flow.status,
      busyUiState: busyUiState,
    );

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
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.driverPostChargeExtensionCardTitle,
                  style: AppTypography.title,
                ),
              ),
              Chip(
                label: Text(
                  _driverPostChargeStatusLabel(l10n, flow.status),
                  style: AppTypography.caption.copyWith(color: AppColors.brand),
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            trip.destination.address,
            style: AppTypography.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s12),
          ..._buildDriverPostChargeBody(
            context: context,
            trip: trip,
            actionState: actionState,
            actionController: actionController,
            cycleRequestedMinutes: cycle?.requestedMinutes,
            busyUiState: busyUiState,
            onRefreshDriverStatus: onRefreshDriverStatus,
          ),
          if (actionState.isSubmitting) ...[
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
                  l10n.driverPostChargeExtensionUpdating,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildDriverPostChargeBody({
    required BuildContext context,
    required Trip trip,
    required DriverPostChargeExtensionActionState actionState,
    required DriverPostChargeExtensionActionController actionController,
    required int? cycleRequestedMinutes,
    required _DriverPostChargeBusyUiState busyUiState,
    required VoidCallback onRefreshDriverStatus,
  }) {
    final flow = trip.postChargeExtension;
    final l10n = AppLocalizations.of(context);
    final busyStatusWidget = _DriverPostChargeBusyStatusRow(
      busyUiState: busyUiState,
    );
    switch (flow.status) {
      case TripPostChargeExtensionStatus.driverPending:
        final acceptBlockedByBusyOtherTrip = busyUiState.isBusyForAnotherTrip;
        return [
          Text(
            cycleRequestedMinutes == null
                ? l10n.driverPostChargeExtensionPendingDescription
                : l10n.driverPostChargeExtensionPendingDescriptionWithMinutes(
                    cycleRequestedMinutes,
                  ),
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s8),
          PostChargeExtensionCountdownText(
            targetAt: flow.nextActionAt,
            prefix: l10n.driverPostChargeExtensionPendingCountdownPrefix,
            expiredText: l10n.driverPostChargeExtensionCountdownExpiring,
            style: AppTypography.bodySmall.copyWith(color: AppColors.brand),
          ),
          const SizedBox(height: AppSpacing.s8),
          busyStatusWidget,
          if (acceptBlockedByBusyOtherTrip) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.driverPostChargeExtensionAcceptBlockedBusyOtherTripHint,
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.s8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onRefreshDriverStatus,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(
                  l10n.driverPostChargeExtensionRefreshDriverStatusAction,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: actionState.isSubmitting
                      ? null
                      : () => actionController.respond(
                          trip: trip,
                          isAccepted: false,
                        ),
                  child: Text(l10n.driverPostChargeExtensionDeclineAction),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      actionState.isSubmitting || acceptBlockedByBusyOtherTrip
                      ? null
                      : () => actionController.respond(
                          trip: trip,
                          isAccepted: true,
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.surface,
                  ),
                  child: Text(l10n.driverPostChargeExtensionAcceptAction),
                ),
              ),
            ],
          ),
        ];
      case TripPostChargeExtensionStatus.active:
        return [
          Text(
            cycleRequestedMinutes == null
                ? l10n.driverPostChargeExtensionActiveDescription
                : l10n.driverPostChargeExtensionActiveDescriptionWithMinutes(
                    cycleRequestedMinutes,
                  ),
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s8),
          busyStatusWidget,
          const SizedBox(height: AppSpacing.s8),
          PostChargeExtensionCountdownText(
            targetAt: flow.currentCycle?.endsAt ?? flow.nextActionAt,
            prefix: l10n.driverPostChargeExtensionActiveCountdownPrefix,
            expiredText: l10n.driverPostChargeExtensionCountdownClosingCycle,
            style: AppTypography.bodySmall.copyWith(color: AppColors.brand),
          ),
        ];
      case TripPostChargeExtensionStatus.chargeApplying:
        return [
          Text(
            l10n.driverPostChargeExtensionChargeApplyingDescription,
            style: AppTypography.body,
          ),
        ];
      case TripPostChargeExtensionStatus.clientPrompt:
        return [
          Text(
            l10n.driverPostChargeExtensionClientPromptDescription,
            style: AppTypography.body,
          ),
        ];
      case TripPostChargeExtensionStatus.closed:
        final feedback = _driverPostChargeFeedbackMapper.buildFromClosedFlow(
          l10n: l10n,
          audience: PostChargeExtensionFeedbackAudience.driver,
          closedReason: flow.closedReason,
          errorCode: flow.lastErrorCode,
        );
        return [
          Text(
            feedback.message,
            style: AppTypography.body,
          ),
          if (feedback.detail != null) ...[
            const SizedBox(height: AppSpacing.s6),
            Text(
              feedback.detail!,
              style: AppTypography.bodySmall,
            ),
          ],
        ];
    }
  }
}

class _DriverPostChargeBusyStatusRow extends StatelessWidget {
  const _DriverPostChargeBusyStatusRow({required this.busyUiState});

  final _DriverPostChargeBusyUiState busyUiState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    late final String text;
    late final Color color;
    late final IconData icon;
    if (busyUiState.isLoading) {
      text = l10n.driverPostChargeExtensionDriverStatusLoading;
      color = AppColors.textSecondary;
      icon = Icons.sync;
    } else if (busyUiState.hasError) {
      text = l10n.driverPostChargeExtensionDriverStatusError;
      color = AppColors.warning;
      icon = Icons.sync_problem_outlined;
    } else if (busyUiState.isBusyForAnotherTrip) {
      text = l10n.driverPostChargeExtensionDriverStatusBusyOtherTrip;
      color = AppColors.warning;
      icon = Icons.block_outlined;
    } else if (busyUiState.isBusyForThisTrip) {
      text = l10n.driverPostChargeExtensionDriverStatusBusyThisTrip;
      color = AppColors.brand;
      icon = Icons.timer_outlined;
    } else if (busyUiState.isBusy) {
      text = l10n.driverPostChargeExtensionDriverStatusBusyOtherTrip;
      color = AppColors.warning;
      icon = Icons.block_outlined;
    } else {
      text = l10n.driverPostChargeExtensionDriverStatusAvailable;
      color = AppColors.success;
      icon = Icons.check_circle_outline;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

void _debugLogDriverPostChargeBusyInconsistency({
  required WidgetRef ref,
  required String tripId,
  required TripPostChargeExtensionStatus flowStatus,
  required _DriverPostChargeBusyUiState busyUiState,
}) {
  if (!kDebugMode) {
    return;
  }
  String? key;
  String? message;
  if (flowStatus == TripPostChargeExtensionStatus.active &&
      !busyUiState.isLoading &&
      !busyUiState.hasError &&
      !busyUiState.isBusyForThisTrip) {
    key =
        'active_busy_mismatch|$tripId|${busyUiState.currentTripId}|${busyUiState.isBusy}';
    message =
        'Inconsistência UI: flow ativo mas driverStatus não indica busy neste trip '
        '(trip=$tripId, currentTripId=${busyUiState.currentTripId}, '
        'isBusy=${busyUiState.isBusy}).';
  } else if (flowStatus == TripPostChargeExtensionStatus.driverPending &&
      !busyUiState.isLoading &&
      !busyUiState.hasError &&
      busyUiState.isBusyForThisTrip) {
    key =
        'pending_same_trip_busy|$tripId|${busyUiState.currentTripId}|${busyUiState.isBusy}';
    message =
        'Inconsistência UI: pedido pendente mas driverStatus já está busy neste trip '
        '(trip=$tripId).';
  } else if ((flowStatus == TripPostChargeExtensionStatus.driverPending ||
          flowStatus == TripPostChargeExtensionStatus.active) &&
      busyUiState.hasError) {
    key = 'driver_status_sync_error|$tripId|${flowStatus.name}';
    message =
        'Erro de sincronização de driverStatus durante prolongamento pós-cobrança '
        '(trip=$tripId, status=${flowStatus.name}).';
  }

  if (key == null || message == null) {
    return;
  }
  final lastKey = ref.read(_driverPostChargeDebugLogKeyProvider);
  if (lastKey == key) {
    return;
  }
  ref.read(_driverPostChargeDebugLogKeyProvider.notifier).state = key;
  developer.log(message, name: 'DriverHomeScreen');
}

String _driverPostChargeStatusLabel(
  AppLocalizations l10n,
  TripPostChargeExtensionStatus status,
) {
  switch (status) {
    case TripPostChargeExtensionStatus.clientPrompt:
      return l10n.driverPostChargeExtensionStatusClientPrompt;
    case TripPostChargeExtensionStatus.driverPending:
      return l10n.driverPostChargeExtensionStatusDriverPending;
    case TripPostChargeExtensionStatus.active:
      return l10n.driverPostChargeExtensionStatusActive;
    case TripPostChargeExtensionStatus.chargeApplying:
      return l10n.driverPostChargeExtensionStatusChargeApplying;
    case TripPostChargeExtensionStatus.closed:
      return l10n.driverPostChargeExtensionStatusClosed;
  }
}

Future<void> _handleDriverPostChargeWatcherDrop({
  required BuildContext context,
  required WidgetRef ref,
  required Trip previousTrip,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }

  final fallbackSignature = _driverPostChargeFeedbackSignature(
    tripId: previousTrip.id,
    updatedAt: previousTrip.postChargeExtension.updatedAt,
    closedReason: null,
    errorCode: null,
    suffix: 'drop_fallback',
  );

  try {
    final fetchedTrip = await ref.read(getTripByIdProvider)(previousTrip.id);
    if (!context.mounted) {
      return;
    }
    if (fetchedTrip == null ||
        fetchedTrip.postChargeExtension.status !=
            TripPostChargeExtensionStatus.closed) {
      _showDriverPostChargeDropFallback(
        ref: ref,
        messenger: messenger,
        l10n: l10n,
        signature: fallbackSignature,
      );
      if (kDebugMode) {
        developer.log(
          'One-shot fetch após watcher drop não devolveu flow fechado '
          '(trip=${previousTrip.id}).',
          name: 'DriverHomeScreen',
        );
      }
      return;
    }
    final flow = fetchedTrip.postChargeExtension;
    final signature = _driverPostChargeFeedbackSignature(
      tripId: fetchedTrip.id,
      updatedAt: flow.updatedAt,
      closedReason: flow.closedReason,
      errorCode: flow.lastErrorCode,
      suffix: 'closed',
    );
    final dedupKey = ref.read(_driverPostChargeFeedbackDedupKeyProvider);
    if (dedupKey == signature) {
      return;
    }
    final feedback = _driverPostChargeFeedbackMapper.buildFromClosedFlow(
      l10n: l10n,
      audience: PostChargeExtensionFeedbackAudience.driver,
      closedReason: flow.closedReason,
      errorCode: flow.lastErrorCode,
    );
    messenger.showSnackBar(
      SnackBar(content: Text(_postChargeFeedbackText(feedback))),
    );
    ref.read(_driverPostChargeFeedbackDedupKeyProvider.notifier).state =
        signature;
  } catch (error, stackTrace) {
    if (kDebugMode) {
      developer.log(
        'Falha no one-shot fetch após watcher drop do prolongamento (motorista): $error',
        name: 'DriverHomeScreen',
        stackTrace: stackTrace,
      );
    }
    _showDriverPostChargeDropFallback(
      ref: ref,
      messenger: messenger,
      l10n: l10n,
      signature: fallbackSignature,
    );
  }
}

void _showDriverPostChargeDropFallback({
  required WidgetRef ref,
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required String signature,
}) {
  final dedupKey = ref.read(_driverPostChargeFeedbackDedupKeyProvider);
  if (dedupKey == signature) {
    return;
  }
  messenger.showSnackBar(
    SnackBar(content: Text(l10n.driverPostChargeExtensionTerminalSyncFallback)),
  );
  ref.read(_driverPostChargeFeedbackDedupKeyProvider.notifier).state =
      signature;
}

String _postChargeFeedbackText(PostChargeExtensionFeedbackUiModel feedback) {
  final detail = feedback.detail?.trim();
  if (detail == null || detail.isEmpty) {
    return feedback.message;
  }
  return '${feedback.message}\n$detail';
}

String _driverPostChargeFeedbackSignature({
  required String tripId,
  required String suffix,
  required DateTime? updatedAt,
  required TripPostChargeExtensionClosedReason? closedReason,
  required TripPostChargeExtensionErrorCode? errorCode,
}) {
  return [
    tripId,
    suffix,
    updatedAt?.millisecondsSinceEpoch.toString() ?? 'null',
    closedReason?.name ?? 'null',
    errorCode?.name ?? 'null',
  ].join('|');
}

class ActiveTripBody extends StatelessWidget {
  const ActiveTripBody({
    super.key,
    required this.tripState,
    required this.headingCalculator,
    required this.onOpenNavigation,
    required this.onMarkArrived,
    required this.onStartTrip,
    required this.onMarkArrivedDestination,
    required this.onOpenSurcharge,
    required this.onCancelTrip,
    required this.onRetryActiveTripMap,
    required this.errorMessage,
    required this.isCriticalActionEnabled,
  });

  final DriverActiveTripState tripState;
  final DriverMarkerHeadingCalculator headingCalculator;
  final VoidCallback onOpenNavigation;
  final VoidCallback onMarkArrived;
  final VoidCallback onStartTrip;
  final VoidCallback onMarkArrivedDestination;
  final VoidCallback onOpenSurcharge;
  final VoidCallback onCancelTrip;
  final VoidCallback onRetryActiveTripMap;
  final String? errorMessage;
  final bool isCriticalActionEnabled;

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
    final routeTitle = _driverActiveTripRouteLabel(l10n, trip.state);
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
    final canOpenNavigation = tripState.canOpenExternalNavigation;

    final String? nextStepLabel;
    final VoidCallback? nextStepAction;
    final IconData? nextStepIcon;
    final Color? nextStepBackgroundColor;
    final Color? nextStepForegroundColor;
    if (canMarkArrived) {
      nextStepLabel = l10n.driverActiveTripMarkArrived;
      nextStepAction = onMarkArrived;
      nextStepIcon = Icons.flag_outlined;
      nextStepBackgroundColor = AppColors.warning;
      nextStepForegroundColor = AppColors.textPrimary;
    } else if (canStartTrip) {
      nextStepLabel = l10n.driverActiveTripStartTrip;
      nextStepAction = onStartTrip;
      nextStepIcon = Icons.play_arrow_rounded;
      nextStepBackgroundColor = AppColors.success;
      nextStepForegroundColor = AppColors.surface;
    } else if (canMarkArrivedDestination) {
      nextStepLabel = l10n.driverActiveTripArrivedDestination;
      nextStepAction = onMarkArrivedDestination;
      nextStepIcon = Icons.task_alt;
      nextStepBackgroundColor = AppColors.error;
      nextStepForegroundColor = AppColors.surface;
    } else {
      nextStepLabel = null;
      nextStepAction = null;
      nextStepIcon = null;
      nextStepBackgroundColor = null;
      nextStepForegroundColor = null;
    }

    return Column(
      children: [
        _StatusBanner(
          statusLabel: _driverTripStatusLabel(l10n, trip.state),
          trip: trip,
        ),
        Expanded(
          child: Stack(
            children: [
              _ActiveTripMapView(
                trip: trip,
                route: route,
                driverLocation: tripState.driverLocation,
                isLoading: tripState.isLoading,
                errorMessage: _mapErrorMessage(l10n, tripState.errorType),
                onRetry: onRetryActiveTripMap,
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
                        onPressed: isNavigationLaunching
                            ? null
                            : onOpenNavigation,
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
                        routeTitle: routeTitle,
                        routeLabel: routeLabel,
                        canOpenNavigation: canOpenNavigation,
                        isNavigationLaunching: isNavigationLaunching,
                        onOpenNavigation: onOpenNavigation,
                        canCancelTrip: canCancelTrip && isCriticalActionEnabled,
                        isActionLoading: isActionLoading,
                        onCancelTrip: onCancelTrip,
                        canProposeSurcharge:
                            canProposeSurcharge && isCriticalActionEnabled,
                        isSurchargeSubmitting: tripState.isSurchargeSubmitting,
                        onOpenSurcharge: onOpenSurcharge,
                      ),
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.brand,
                      tooltip: l10n.driverActiveTripActions,
                      child: const Icon(Icons.info_outline),
                    ),
                    if (nextStepLabel != null) ...[
                      const SizedBox(height: AppSpacing.s12),
                      FloatingActionButton.extended(
                        heroTag: 'driver-next-step',
                        onPressed: isActionLoading || !isCriticalActionEnabled
                            ? null
                            : nextStepAction,
                        label: Text(nextStepLabel),
                        icon: Icon(nextStepIcon),
                        backgroundColor: nextStepBackgroundColor,
                        foregroundColor: nextStepForegroundColor,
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
    required String routeTitle,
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
                routeTitle,
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                routeLabel,
                style: AppTypography.bodySmall.copyWith(color: AppColors.brand),
              ),
              if (canOpenNavigation) ...[
                const SizedBox(height: AppSpacing.s16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isNavigationLaunching ? null : onOpenNavigation,
                    child: Text(l10n.driverActiveTripOpenNavigation),
                  ),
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

String _driverActiveTripRouteLabel(
  AppLocalizations l10n,
  TripState tripState,
) {
  switch (tripState) {
    case TripState.inTrip:
    case TripState.arrivedDestination:
    case TripState.extensionWindow:
      return l10n.driverActiveTripRouteToDestinationLabel;
    case TripState.requested:
    case TripState.driverAssignedWaitingAcceptance:
    case TripState.driverAccepted:
    case TripState.driverEnRoute:
    case TripState.driverArrived:
    case TripState.driverDeclined:
    case TripState.completed:
    case TripState.chargeApplied:
    case TripState.noDriversAvailable:
    case TripState.cancelledByClient:
    case TripState.cancelledByDriver:
    case TripState.noShow:
      return l10n.driverActiveTripRouteLabel;
  }
}

class _ActiveTripMapView extends StatefulWidget {
  const _ActiveTripMapView({
    required this.trip,
    required this.route,
    required this.driverLocation,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.headingCalculator,
  });

  final Trip trip;
  final TripRouteEstimate? route;
  final DriverLocation? driverLocation;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final DriverMarkerHeadingCalculator headingCalculator;

  @override
  State<_ActiveTripMapView> createState() => _ActiveTripMapViewState();
}

enum _ActiveTripMapCameraMode { automatic, manual }

enum _ActiveTripMapFocusStage { pickupRoute, destinationRoute }

class _ActiveTripMapViewState extends State<_ActiveTripMapView> {
  static const _driverMarkerInterpolationTick = Duration(milliseconds: 90);
  static const _driverMarkerMotionInterpolator =
      DriverMarkerMotionInterpolator();

  GoogleMapController? _mapController;
  Set<Marker> _markers = const {};
  Set<Polyline> _polylines = const {};
  String? _routeSignature;
  _ActiveTripMapCameraMode _cameraMode = _ActiveTripMapCameraMode.automatic;
  bool _programmaticCameraMoveInFlight = false;
  _ActiveTripMapCameraMode? _cameraModeAfterProgrammaticMove;
  String? _lastObservedFocusContextSignature;
  _ActiveTripMapFocusStage? _lastObservedFocusStage;
  String? _pendingAutoFitFocusContextSignature;
  String? _pendingForcedFitFocusContextSignature;
  String? _lastAutoFittedFocusContextSignature;
  LatLng? _pickup;
  LatLng? _destination;
  LatLng? _driver;
  double? _driverHeading;
  DriverLocation? _displayDriverLocation;
  BitmapDescriptor? _driverMarkerIcon;
  bool _isLoadingDriverIcon = false;
  bool _shouldRefreshDriverIcon = false;
  BitmapDescriptor? _destinationMarkerIcon;
  bool _isLoadingDestinationIcon = false;
  bool _shouldRefreshDestinationIcon = false;
  Timer? _driverMarkerAnimationTimer;

  @override
  void initState() {
    super.initState();
    _displayDriverLocation = widget.driverLocation;
  }

  @override
  void dispose() {
    _driverMarkerAnimationTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _ActiveTripMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trip.id != widget.trip.id) {
      _resetCameraStateForNewTrip();
      _driverMarkerAnimationTimer?.cancel();
      _driverMarkerAnimationTimer = null;
      _displayDriverLocation = widget.driverLocation;
    } else if (!_sameRenderedDriverLocation(
      oldWidget.driverLocation,
      widget.driverLocation,
    )) {
      _updateDriverMarkerMotion(widget.driverLocation);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDriverMarkerIconIfNeeded();
    _loadDestinationMarkerIconIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
      return _MapPlaceholder(message: l10n.driverActiveTripMapMissingKey);
    }
    if (widget.errorMessage != null) {
      return _MapPlaceholder(
        message: widget.errorMessage!,
        actionLabel: AppLocalizations.of(context).retryAction,
        onAction: widget.onRetry,
      );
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
    final destination = LatLng(
      widget.trip.destination.latitude,
      widget.trip.destination.longitude,
    );
    if (widget.route != null) {
      _updateOverlaysIfNeeded(
        l10n: l10n,
        pickup: pickup,
        destination: destination,
        driverLocation: _displayDriverLocation,
        route: widget.route!,
      );
    } else {
      _updateOverlaysWithoutRoute(
        l10n: l10n,
        pickup: pickup,
        destination: destination,
        driverLocation: _displayDriverLocation,
      );
    }
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s16,
            AppSpacing.s72 + AppSpacing.s32,
            AppSpacing.s72 + AppSpacing.s48,
          ),
          markers: _markers,
          polylines: _polylines,
          onMapCreated: _handleMapCreated,
          onCameraMoveStarted: _handleCameraMoveStarted,
          onCameraIdle: _handleCameraIdle,
        ),
        if (_cameraMode == _ActiveTripMapCameraMode.manual)
          Positioned(
            left: AppSpacing.s16,
            bottom: AppSpacing.s16,
            child: FloatingActionButton.small(
              heroTag: 'driver-map-center',
              onPressed: _handleRecenterMap,
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.brand,
              tooltip: l10n.driverActiveTripCenterMap,
              child: const Icon(Icons.my_location),
            ),
          ),
      ],
    );
  }

  void _updateDriverMarkerMotion(DriverLocation? nextLocation) {
    final currentLocation = _displayDriverLocation;
    _driverMarkerAnimationTimer?.cancel();
    _driverMarkerAnimationTimer = null;
    if (nextLocation == null) {
      if (currentLocation != null) {
        developer.log(
          'Localização do motorista indisponível. A manter último marker conhecido para a viagem ${widget.trip.id}.',
          name: '_ActiveTripMapView',
        );
      }
      return;
    }
    if (currentLocation == null ||
        !_driverMarkerMotionInterpolator.shouldAnimate(
          from: currentLocation,
          to: nextLocation,
        )) {
      setState(() {
        _displayDriverLocation = nextLocation;
      });
      return;
    }
    final animationDuration = _driverMarkerMotionInterpolator.recommendDuration(
      from: currentLocation,
      to: nextLocation,
    );
    final startedAt = DateTime.now();
    _driverMarkerAnimationTimer = Timer.periodic(
      _driverMarkerInterpolationTick,
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        final elapsed = DateTime.now().difference(startedAt);
        final progress =
            elapsed.inMilliseconds / animationDuration.inMilliseconds;
        if (progress >= 1) {
          timer.cancel();
          setState(() {
            _displayDriverLocation = nextLocation;
          });
          return;
        }
        setState(() {
          _displayDriverLocation = _driverMarkerMotionInterpolator.interpolate(
            from: currentLocation,
            to: nextLocation,
            progress: progress,
          );
        });
      },
    );
  }

  bool _sameRenderedDriverLocation(
    DriverLocation? first,
    DriverLocation? second,
  ) {
    if (first == null && second == null) {
      return true;
    }
    if (first == null || second == null) {
      return false;
    }
    return first.latitude == second.latitude &&
        first.longitude == second.longitude &&
        first.heading == second.heading;
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController?.dispose();
    _mapController = controller;
    developer.log(
      'Mapa da viagem ativa pronto para ${widget.trip.id}. Sincronizar contexto inicial.',
      name: '_ActiveTripMapView',
    );
    _syncCameraForCurrentContext(
      pickup: LatLng(widget.trip.pickup.latitude, widget.trip.pickup.longitude),
      destination: LatLng(
        widget.trip.destination.latitude,
        widget.trip.destination.longitude,
      ),
      route: widget.route,
      driverLocation: widget.driverLocation,
    );
  }

  void _updateOverlaysIfNeeded({
    required AppLocalizations l10n,
    required LatLng pickup,
    required LatLng destination,
    required DriverLocation? driverLocation,
    required TripRouteEstimate route,
  }) {
    final routeSignature = _buildRouteSignature(route);
    final driver = driverLocation == null
        ? null
        : LatLng(driverLocation.latitude, driverLocation.longitude);
    final shouldUpdate =
        _routeSignature != routeSignature ||
        !_samePosition(_pickup, pickup) ||
        !_samePosition(_destination, destination) ||
        !_samePosition(_driver, driver) ||
        !_sameHeading(_driverHeading, driverLocation?.heading) ||
        _shouldRefreshDriverIcon ||
        _shouldRefreshDestinationIcon;
    if (!shouldUpdate) {
      _syncCameraForCurrentContext(
        pickup: pickup,
        destination: destination,
        route: route,
        driverLocation: driverLocation,
      );
      return;
    }
    _routeSignature = routeSignature;
    _pickup = pickup;
    _destination = destination;
    _driver = driver;
    _driverHeading = driverLocation?.heading;
    _shouldRefreshDriverIcon = false;
    _shouldRefreshDestinationIcon = false;
    final showDestination = _shouldShowDestinationMarker(widget.trip.state);
    _markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: pickup,
        infoWindow: InfoWindow(title: l10n.driverActiveTripPickupMarker),
      ),
      if (showDestination)
        Marker(
          markerId: const MarkerId('destination'),
          position: destination,
          icon: _destinationMarkerIcon ?? BitmapDescriptor.defaultMarker,
          infoWindow: InfoWindow(
            title: l10n.clientDashboardCurrentTripDestinationLabel,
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
          infoWindow: InfoWindow(title: l10n.driverActiveTripDriverMarker),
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
    _syncCameraForCurrentContext(
      pickup: pickup,
      destination: destination,
      route: route,
      driverLocation: driverLocation,
    );
  }

  void _updateOverlaysWithoutRoute({
    required AppLocalizations l10n,
    required LatLng pickup,
    required LatLng destination,
    required DriverLocation? driverLocation,
  }) {
    final driver = driverLocation == null
        ? null
        : LatLng(driverLocation.latitude, driverLocation.longitude);
    final shouldUpdate =
        _routeSignature != null ||
        !_samePosition(_pickup, pickup) ||
        !_samePosition(_destination, destination) ||
        !_samePosition(_driver, driver) ||
        !_sameHeading(_driverHeading, driverLocation?.heading) ||
        _shouldRefreshDriverIcon ||
        _shouldRefreshDestinationIcon;
    if (!shouldUpdate) {
      _syncCameraForCurrentContext(
        pickup: pickup,
        destination: destination,
        route: null,
        driverLocation: driverLocation,
      );
      return;
    }
    _routeSignature = null;
    _pickup = pickup;
    _destination = destination;
    _driver = driver;
    _driverHeading = driverLocation?.heading;
    _shouldRefreshDriverIcon = false;
    _shouldRefreshDestinationIcon = false;
    final showDestination = _shouldShowDestinationMarker(widget.trip.state);
    _markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: pickup,
        infoWindow: InfoWindow(title: l10n.driverActiveTripPickupMarker),
      ),
      if (showDestination)
        Marker(
          markerId: const MarkerId('destination'),
          position: destination,
          icon: _destinationMarkerIcon ?? BitmapDescriptor.defaultMarker,
          infoWindow: InfoWindow(
            title: l10n.clientDashboardCurrentTripDestinationLabel,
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
          infoWindow: InfoWindow(title: l10n.driverActiveTripDriverMarker),
        ),
    };
    _polylines = const <Polyline>{};
    _syncCameraForCurrentContext(
      pickup: pickup,
      destination: destination,
      route: null,
      driverLocation: driverLocation,
    );
  }

  void _syncCameraForCurrentContext({
    required LatLng pickup,
    required LatLng destination,
    required TripRouteEstimate? route,
    required DriverLocation? driverLocation,
  }) {
    final focusStage = _focusStageFor(widget.trip.state);
    final focusContextSignature = _buildFocusContextSignature(focusStage);
    _registerFocusContextIfNeeded(
      focusStage: focusStage,
      focusContextSignature: focusContextSignature,
    );
    final hasForcedFitPending =
        _pendingForcedFitFocusContextSignature == focusContextSignature;
    final hasAutoFitPending =
        _pendingAutoFitFocusContextSignature == focusContextSignature;
    if (hasForcedFitPending) {
      final shouldRestoreManualAfterFit =
          _cameraMode == _ActiveTripMapCameraMode.manual;
      if (route != null) {
        _fitRouteBounds(
          pickup: pickup,
          destination: destination,
          route: route,
          driverLocation: driverLocation,
          focusContextSignature: focusContextSignature,
          reason: 'Transição canónica para ${focusStage.name}.',
          cameraModeAfterMove: shouldRestoreManualAfterFit
              ? _ActiveTripMapCameraMode.manual
              : _ActiveTripMapCameraMode.automatic,
        );
      } else {
        _fitStaticContextBounds(
          pickup: pickup,
          destination: destination,
          driverLocation: driverLocation,
          focusContextSignature: focusContextSignature,
          reason: 'Transição canónica para ${focusStage.name} sem rota.',
          cameraModeAfterMove: shouldRestoreManualAfterFit
              ? _ActiveTripMapCameraMode.manual
              : _ActiveTripMapCameraMode.automatic,
        );
      }
      return;
    }
    if (_cameraMode != _ActiveTripMapCameraMode.automatic) {
      return;
    }
    if (!hasAutoFitPending &&
        focusContextSignature == _lastAutoFittedFocusContextSignature) {
      return;
    }
    if (route == null) {
      return;
    }
    _fitRouteBounds(
      pickup: pickup,
      destination: destination,
      route: route,
      driverLocation: driverLocation,
      focusContextSignature: focusContextSignature,
      reason: hasAutoFitPending
          ? 'Primeiro enquadramento do contexto ${focusStage.name}.'
          : 'Reaplicar contexto automático ${focusStage.name}.',
      cameraModeAfterMove: _ActiveTripMapCameraMode.automatic,
    );
  }

  void _fitRouteBounds({
    required LatLng pickup,
    required LatLng destination,
    required TripRouteEstimate route,
    required DriverLocation? driverLocation,
    required String focusContextSignature,
    required String reason,
    required _ActiveTripMapCameraMode cameraModeAfterMove,
  }) {
    final bounds = _buildRouteBounds(
      pickup: pickup,
      destination: destination,
      route: route,
      driverLocation: driverLocation,
    );
    _fitBounds(
      bounds,
      focusContextSignature: focusContextSignature,
      reason: reason,
      cameraModeAfterMove: cameraModeAfterMove,
    );
  }

  void _fitStaticContextBounds({
    required LatLng pickup,
    required LatLng destination,
    required DriverLocation? driverLocation,
    required String focusContextSignature,
    required String reason,
    required _ActiveTripMapCameraMode cameraModeAfterMove,
  }) {
    final bounds = _buildStaticContextBounds(
      pickup: pickup,
      destination: destination,
      driverLocation: driverLocation,
    );
    _fitBounds(
      bounds,
      focusContextSignature: focusContextSignature,
      reason: reason,
      cameraModeAfterMove: cameraModeAfterMove,
    );
  }

  void _fitBounds(
    LatLngBounds bounds, {
    required String focusContextSignature,
    required String reason,
    required _ActiveTripMapCameraMode cameraModeAfterMove,
  }) {
    if (_mapController == null) {
      developer.log(
        'Fit da câmara adiado porque o mapa ainda não está pronto ($reason).',
        name: '_ActiveTripMapView',
      );
      return;
    }
    _pendingAutoFitFocusContextSignature = null;
    _pendingForcedFitFocusContextSignature = null;
    _lastAutoFittedFocusContextSignature = focusContextSignature;
    developer.log(
      'Ajustar câmara da viagem ativa ($reason, contexto: $focusContextSignature, modo final: ${cameraModeAfterMove.name}).',
      name: '_ActiveTripMapView',
    );
    _animateCameraToBounds(
      bounds,
      reason: reason,
      cameraModeAfterMove: cameraModeAfterMove,
    );
  }

  void _animateCameraToBounds(
    LatLngBounds bounds, {
    required String reason,
    required _ActiveTripMapCameraMode cameraModeAfterMove,
  }) {
    _programmaticCameraMoveInFlight = true;
    _cameraModeAfterProgrammaticMove = cameraModeAfterMove;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _programmaticCameraMoveInFlight = false;
        _cameraModeAfterProgrammaticMove = null;
        return;
      }
      final controller = _mapController;
      if (controller == null) {
        _programmaticCameraMoveInFlight = false;
        _cameraModeAfterProgrammaticMove = null;
        return;
      }
      try {
        await controller.animateCamera(
          CameraUpdate.newLatLngBounds(bounds, AppSpacing.s32),
        );
      } catch (error, stackTrace) {
        _programmaticCameraMoveInFlight = false;
        _cameraModeAfterProgrammaticMove = null;
        developer.log(
          'Falha ao animar a câmara da viagem ativa ($reason).',
          name: '_ActiveTripMapView',
          error: error,
          stackTrace: stackTrace,
        );
      }
    });
  }

  void _handleCameraMoveStarted() {
    if (_programmaticCameraMoveInFlight) {
      developer.log(
        'Movimento programático da câmara iniciado.',
        name: '_ActiveTripMapView',
      );
      return;
    }
    if (_cameraMode == _ActiveTripMapCameraMode.manual) {
      return;
    }
    developer.log(
      'Utilizador assumiu controlo manual do mapa da viagem ativa.',
      name: '_ActiveTripMapView',
      level: 1000,
    );
    setState(() {
      _cameraMode = _ActiveTripMapCameraMode.manual;
    });
  }

  void _handleCameraIdle() {
    final nextCameraMode = _cameraModeAfterProgrammaticMove;
    final hadProgrammaticMove = _programmaticCameraMoveInFlight;
    _programmaticCameraMoveInFlight = false;
    _cameraModeAfterProgrammaticMove = null;
    if (!hadProgrammaticMove || nextCameraMode == null) {
      return;
    }
    if (_cameraMode == nextCameraMode) {
      return;
    }
    developer.log(
      'Movimento programático concluído. Modo final da câmara: ${nextCameraMode.name}.',
      name: '_ActiveTripMapView',
    );
    setState(() {
      _cameraMode = nextCameraMode;
    });
  }

  void _handleRecenterMap() {
    final pickup = LatLng(
      widget.trip.pickup.latitude,
      widget.trip.pickup.longitude,
    );
    final destination = LatLng(
      widget.trip.destination.latitude,
      widget.trip.destination.longitude,
    );
    final focusContextSignature = _buildFocusContextSignature(
      _focusStageFor(widget.trip.state),
    );
    developer.log(
      'Utilizador pediu recentrar mapa para ${widget.trip.id} (contexto: $focusContextSignature).',
      name: '_ActiveTripMapView',
      level: 1000,
    );
    setState(() {
      _cameraMode = _ActiveTripMapCameraMode.automatic;
    });
    if (widget.route != null) {
      _fitRouteBounds(
        pickup: pickup,
        destination: destination,
        route: widget.route!,
        driverLocation: widget.driverLocation,
        focusContextSignature: focusContextSignature,
        reason: 'Recentrar mapa por pedido do utilizador.',
        cameraModeAfterMove: _ActiveTripMapCameraMode.automatic,
      );
      return;
    }
    _fitStaticContextBounds(
      pickup: pickup,
      destination: destination,
      driverLocation: widget.driverLocation,
      focusContextSignature: focusContextSignature,
      reason: 'Recentrar mapa por pedido do utilizador sem rota.',
      cameraModeAfterMove: _ActiveTripMapCameraMode.automatic,
    );
  }

  void _registerFocusContextIfNeeded({
    required _ActiveTripMapFocusStage focusStage,
    required String focusContextSignature,
  }) {
    if (_lastObservedFocusContextSignature == focusContextSignature) {
      return;
    }
    final previousFocusStage = _lastObservedFocusStage;
    _lastObservedFocusContextSignature = focusContextSignature;
    _lastObservedFocusStage = focusStage;
    if (previousFocusStage == _ActiveTripMapFocusStage.pickupRoute &&
        focusStage == _ActiveTripMapFocusStage.destinationRoute) {
      _pendingForcedFitFocusContextSignature = focusContextSignature;
      _pendingAutoFitFocusContextSignature = null;
      developer.log(
        'Transição pickup -> destino detetada para ${widget.trip.id}. Armar fit único obrigatório.',
        name: '_ActiveTripMapView',
        level: 1000,
      );
      return;
    }
    _pendingAutoFitFocusContextSignature = focusContextSignature;
    developer.log(
      'Novo contexto automático do mapa para ${widget.trip.id}: ${focusStage.name}.',
      name: '_ActiveTripMapView',
    );
  }

  void _resetCameraStateForNewTrip() {
    _cameraMode = _ActiveTripMapCameraMode.automatic;
    _programmaticCameraMoveInFlight = false;
    _cameraModeAfterProgrammaticMove = null;
    _lastObservedFocusContextSignature = null;
    _lastObservedFocusStage = null;
    _pendingAutoFitFocusContextSignature = null;
    _pendingForcedFitFocusContextSignature = null;
    _lastAutoFittedFocusContextSignature = null;
    developer.log(
      'Nova viagem ativa detetada. Estado da câmara reiniciado para ${widget.trip.id}.',
      name: '_ActiveTripMapView',
      level: 1000,
    );
  }

  _ActiveTripMapFocusStage _focusStageFor(TripState state) {
    switch (state) {
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return _ActiveTripMapFocusStage.destinationRoute;
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.driverDeclined:
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return _ActiveTripMapFocusStage.pickupRoute;
    }
  }

  String _buildFocusContextSignature(_ActiveTripMapFocusStage focusStage) {
    return '${widget.trip.id}:${focusStage.name}';
  }

  LatLngBounds _buildRouteBounds({
    required LatLng pickup,
    required LatLng destination,
    required TripRouteEstimate route,
    required DriverLocation? driverLocation,
  }) {
    final points = <LatLng>[
      pickup,
      destination,
      for (final point in route.polylinePoints)
        LatLng(point.latitude, point.longitude),
      if (driverLocation != null)
        LatLng(driverLocation.latitude, driverLocation.longitude),
    ];
    return _buildBoundsForPoints(points);
  }

  LatLngBounds _buildStaticContextBounds({
    required LatLng pickup,
    required LatLng destination,
    required DriverLocation? driverLocation,
  }) {
    final points = <LatLng>[
      pickup,
      destination,
      if (driverLocation != null)
        LatLng(driverLocation.latitude, driverLocation.longitude),
    ];
    return _buildBoundsForPoints(points);
  }

  LatLngBounds _buildBoundsForPoints(List<LatLng> points) {
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;
    for (var index = 1; index < points.length; index += 1) {
      final point = points[index];
      if (point.latitude < minLat) {
        minLat = point.latitude;
      }
      if (point.latitude > maxLat) {
        maxLat = point.latitude;
      }
      if (point.longitude < minLng) {
        minLng = point.longitude;
      }
      if (point.longitude > maxLng) {
        maxLng = point.longitude;
      }
    }
    if (minLat == maxLat) {
      minLat -= 0.0005;
      maxLat += 0.0005;
    }
    if (minLng == maxLng) {
      minLng -= 0.0005;
      maxLng += 0.0005;
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  String _buildRouteSignature(TripRouteEstimate route) {
    final points = route.polylinePoints;
    final signature = StringBuffer()..write(points.length);
    if (points.isNotEmpty) {
      final first = points.first;
      final last = points.last;
      signature
        ..write(':')
        ..write(first.latitude)
        ..write(',')
        ..write(first.longitude)
        ..write('>')
        ..write(last.latitude)
        ..write(',')
        ..write(last.longitude);
    }
    return signature.toString();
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
      developer.log('Driver marker icon loaded.', name: '_ActiveTripMapView');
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

  Future<void> _loadDestinationMarkerIconIfNeeded() async {
    if (_destinationMarkerIcon != null || _isLoadingDestinationIcon) {
      return;
    }
    _isLoadingDestinationIcon = true;
    try {
      final configuration = createLocalImageConfiguration(context);
      final icon = await _loadResizedMarker(
        configuration,
        assetPath: 'assets/icons/race-flag-100.png',
        targetWidth: 48,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _destinationMarkerIcon = icon;
        _shouldRefreshDestinationIcon = true;
        _isLoadingDestinationIcon = false;
      });
    } catch (error, stackTrace) {
      _isLoadingDestinationIcon = false;
      developer.log(
        'Failed to load destination marker icon.',
        name: '_ActiveTripMapView',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<BitmapDescriptor> _loadResizedMarker(
    ImageConfiguration configuration, {
    required String assetPath,
    required int targetWidth,
  }) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: targetWidth,
    );
    final frame = await codec.getNextFrame();
    final bytes = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) {
      return BitmapDescriptor.defaultMarker;
    }
    return BitmapDescriptor.bytes(bytes.buffer.asUint8List());
  }

  bool _shouldShowDestinationMarker(TripState state) {
    switch (state) {
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return true;
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.driverDeclined:
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return false;
    }
  }
}

class _StatusBanner extends ConsumerWidget {
  const _StatusBanner({required this.statusLabel, required this.trip});

  final String statusLabel;
  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final timerAsync = ref.watch(tripStatusTimerStreamProvider(trip));
    final timerLabel = timerAsync.when(
      data: (timer) {
        final totalSeconds = timer.value.inSeconds;
        final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
        final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
        final suffix = timer.mode.name == 'countdown'
            ? l10n.tripRequestTimerRemainingSuffix
            : l10n.tripRequestTimerElapsedSuffix;
        return '$minutes:$seconds · $suffix';
      },
      loading: () => l10n.tripRequestTimerLoading,
      error: (error, stackTrace) => l10n.tripRequestTimerUnavailable,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s24,
        vertical: AppSpacing.s16,
      ),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            statusLabel,
            style: AppTypography.title.copyWith(color: AppColors.brand),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(timerLabel, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({
    required this.message,
    this.showLoader = false,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final bool showLoader;
  final String? actionLabel;
  final VoidCallback? onAction;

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
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.s12),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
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
