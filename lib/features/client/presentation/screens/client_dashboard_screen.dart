import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../../core/services/currency_formatter.dart';
import '../widgets/frosted_bottom_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../domain/entities/balance.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_closed_reason.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_cycle.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_cycle_charge_status.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_error_code.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_status.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/presentation/mappers/post_charge_extension_feedback_ui_mapper.dart';
import '../../../trips/presentation/models/post_charge_extension_feedback_ui_model.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../../../trips/presentation/providers/trip_status_timer_provider.dart';
import '../../../trips/presentation/widgets/post_charge_extension_countdown_text.dart';
import '../providers/client_active_trip_provider.dart';
import '../providers/client_balance_provider.dart';
import '../providers/client_post_charge_extension_action_controller.dart';
import '../providers/client_post_charge_extension_trip_provider.dart';

final _clientPostChargeFeedbackDedupKeyProvider = StateProvider<String?>(
  (ref) => null,
);
final _clientPostChargeSuppressDropTripIdProvider = StateProvider<String?>(
  (ref) => null,
);
const _clientPostChargeFeedbackMapper = PostChargeExtensionFeedbackUiMapper();

class ClientDashboardScreen extends ConsumerWidget {
  const ClientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final balanceState = ref.watch(clientBalanceProvider);
    final profileState = ref.watch(currentUserProfileProvider);
    ref.watch(clientActiveTripProvider);
    final currentTrip = ref.watch(currentTripProvider);
    final postChargeExtensionTripAsync = ref.watch(
      clientPostChargeExtensionTripProvider,
    );
    final postChargeExtensionTrip = postChargeExtensionTripAsync.maybeWhen(
      data: (trip) => trip,
      orElse: () => null,
    );
    final rawClientName = profileState.maybeWhen(
      data: (profile) => profile?.name.trim(),
      orElse: () => null,
    );
    final greetingClientName = (rawClientName?.isNotEmpty ?? false)
        ? rawClientName!
        : l10n.clientDashboardGreetingFallbackName;

    final isBlocked = balanceState.maybeWhen(
      data: (balance) => balance?.isBlockedByDebtLimit ?? false,
      orElse: () => false,
    );

    ref.listen<ClientPostChargeExtensionActionState>(
      clientPostChargeExtensionActionControllerProvider,
      (previous, next) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        if (messenger == null) {
          return;
        }
        if (next.errorMessage != null &&
            next.errorMessage != previous?.errorMessage) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.clientPostChargeExtensionActionErrorSnack),
            ),
          );
          ref
              .read(clientPostChargeExtensionActionControllerProvider.notifier)
              .clearOutcome();
        }
        if (next.success != null && next.success != previous?.success) {
          final resultChanged = next.lastResult != previous?.lastResult;
          final result = resultChanged ? next.lastResult : null;
          if (result != null && result.isClosedTerminal) {
            ref
                    .read(_clientPostChargeSuppressDropTripIdProvider.notifier)
                    .state =
                result.tripId;
          }
          final message = result == null
              ? switch (next.success!) {
                  ClientPostChargeExtensionActionSuccess.requestSubmitted =>
                    l10n.clientPostChargeExtensionRequestSubmittedSnack,
                  ClientPostChargeExtensionActionSuccess.closed =>
                    l10n.clientPostChargeExtensionClosedSnack,
                  ClientPostChargeExtensionActionSuccess.endEarlySubmitted =>
                    l10n.clientPostChargeExtensionEndEarlySubmittedSnack,
                }
              : _postChargeFeedbackText(
                  _clientPostChargeFeedbackMapper.buildFromActionResult(
                    l10n: l10n,
                    audience: PostChargeExtensionFeedbackAudience.client,
                    result: result,
                  ),
                );
          messenger.showSnackBar(
            SnackBar(content: Text(message)),
          );
          ref
              .read(clientPostChargeExtensionActionControllerProvider.notifier)
              .clearOutcome();
        }
      },
    );

    ref.listen<AsyncValue<Trip?>>(clientPostChargeExtensionTripProvider, (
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
        _clientPostChargeSuppressDropTripIdProvider,
      );
      if (suppressedTripId == previousTrip.id) {
        ref.read(_clientPostChargeSuppressDropTripIdProvider.notifier).state =
            null;
        if (kDebugMode) {
          developer.log(
            'Watcher drop de extensão pós-cobrança suprimido por ação local '
            '(trip=${previousTrip.id}).',
            name: 'ClientDashboardScreen',
          );
        }
        return;
      }
      unawaited(
        _handleClientPostChargeWatcherDrop(
          context: context,
          ref: ref,
          previousTrip: previousTrip,
        ),
      );
    });

    Future<void> onRefresh() async {
      // Conservative refresh approach that won’t assume provider types.
      ref.invalidate(clientBalanceProvider);
      ref.invalidate(currentTripProvider);
      ref.invalidate(clientPostChargeExtensionTripProvider);
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar.large(
                pinned: true,
                backgroundColor: AppColors.background,
                surfaceTintColor: Colors.transparent,
                title: Text(l10n.clientDashboardGreeting(greetingClientName)),
                actions: [
                  _ProfileAvatar(profileState: profileState),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    tooltip: l10n.settingsAction,
                    onPressed: () {
                      developer.log(
                        'Navegar para configurações.',
                        name: 'ClientDashboardScreen',
                      );
                      Navigator.of(context).pushNamed(AppRoutes.settings);
                    },
                  ),
                  const SizedBox(width: AppSpacing.s8),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s24,
                  AppSpacing.s4,
                  AppSpacing.s24,
                  AppSpacing.s24,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _BalanceCard(
                      balanceState: balanceState,
                      onRetry: () => ref.invalidate(clientBalanceProvider),
                    ),
                    const SizedBox(height: AppSpacing.s16),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: currentTrip == null
                          ? _CurrentTripEmptyCard(
                              key: const ValueKey('empty'),
                              title: l10n.clientDashboardCurrentTripTitle,
                              description: l10n.clientDashboardCurrentTripEmpty,
                            )
                          : _CurrentTripCard(
                              key: const ValueKey('active'),
                              title: l10n.clientDashboardCurrentTripTitle,
                              trip: currentTrip,
                              statusLabel: _tripStatusLabel(
                                l10n,
                                currentTrip.state,
                              ),
                              onViewTrip: () {
                                developer.log(
                                  'CRITICAL: A navegar para /client/trip/current. Estado: ${currentTrip.state.name}.',
                                  name: 'ClientDashboardScreen',
                                  level: 1000,
                                );
                                Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.clientTripCurrent);
                              },
                            ),
                    ),

                    if (currentTrip == null) ...[
                      if (postChargeExtensionTrip != null) ...[
                        const SizedBox(height: AppSpacing.s16),
                        _PostChargeExtensionCard(trip: postChargeExtensionTrip),
                      ] else if (postChargeExtensionTripAsync.hasError) ...[
                        const SizedBox(height: AppSpacing.s16),
                        _CurrentTripEmptyCard(
                          key: const ValueKey('post_charge_extension_error'),
                          title: l10n.clientPostChargeExtensionCardTitle,
                          description: l10n
                              .clientPostChargeExtensionSyncErrorDescription,
                        ),
                      ],
                    ],

                    const SizedBox(height: AppSpacing.s16),

                    if (isBlocked) ...[
                      _DebtWarningCard(
                        title: l10n.clientDashboardDebtWarningTitle,
                        description: l10n.clientDashboardDebtWarningDescription,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                    ],

                    _QuickActions(
                      tripsLabel: l10n.clientDashboardTripsCta,
                      reservationsLabel: l10n.clientDashboardReservationsCta,
                      onTrips: () {
                        developer.log(
                          'Aceder às viagens do cliente.',
                          name: 'ClientDashboardScreen',
                        );
                        Navigator.of(context).pushNamed(AppRoutes.clientTrips);
                      },
                      onReservations: () {
                        developer.log(
                          'Aceder às reservas do cliente.',
                          name: 'ClientDashboardScreen',
                        );
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.clientReservations);
                      },
                    ),

                    const SizedBox(height: AppSpacing.s16),

                    _QuickAccessSection(
                      favoritesTitle: l10n.clientDashboardFavoritesTitle,
                      scheduleTitle: l10n.clientDashboardScheduleTitle,
                      scheduleDescription:
                          l10n.clientDashboardScheduleDescription,
                      onFavoriteTap: (label) {
                        developer.log(
                          'Atalho selecionado: $label.',
                          name: 'ClientDashboardScreen',
                        );
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.clientTripDestination);
                      },
                      onSchedule: () {
                        developer.log(
                          'Agendar para amanhã selecionado.',
                          name: 'ClientDashboardScreen',
                        );
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.clientReservations);
                      },
                      favorites: [
                        l10n.clientDashboardFavoriteHome,
                        l10n.clientDashboardFavoriteWork,
                        l10n.clientDashboardFavoriteAirport,
                      ],
                    ),

                    // Add extra bottom padding so the scroll content doesn’t hide behind the pinned CTA bar.
                    const SizedBox(height: AppSpacing.s72),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),

      // Pinned primary CTA (modern, predictable, ergonomic)
      bottomNavigationBar: FrostedBottomBar(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isBlocked
                    ? null
                    : () {
                        developer.log(
                          'CTA principal acionado.',
                          name: 'ClientDashboardScreen',
                        );
                        Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.clientTripDestination);
                      },
                child: Text(l10n.clientDashboardPrimaryCta),
              ),
            ),
            if (isBlocked) ...[
              const SizedBox(height: AppSpacing.s8),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: colorScheme.error),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      l10n.clientDashboardDebtWarningTitle,
                      style: AppTypography.caption.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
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

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balanceState, required this.onRetry});

  final AsyncValue<Balance?> balanceState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: balanceState.when(
          loading: () => Row(
            children: [
              const SizedBox(
                height: AppSpacing.s24,
                width: AppSpacing.s24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  l10n.clientDashboardBalanceLoading,
                  style: AppTypography.body,
                ),
              ),
            ],
          ),
          error: (error, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.error_outline, color: colorScheme.error),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      l10n.clientDashboardBalanceError,
                      style: AppTypography.body,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonal(
                  onPressed: onRetry,
                  child: Text(l10n.clientDashboardBalanceRetry),
                ),
              ),
            ],
          ),
          data: (balance) {
            final label = l10n.clientDashboardBalanceLabel;

            if (balance == null) {
              return _BalanceContent(
                label: label,
                value: l10n.clientDashboardBalanceEmpty,
                valueStyle: AppTypography.body,
                icon: Icons.account_balance_wallet_outlined,
              );
            }

            final formatted = _formatCurrency(context, balance);
            return _BalanceContent(
              label: label,
              value: formatted,
              valueStyle: AppTypography.headline,
              icon: Icons.account_balance_wallet_outlined,
            );
          },
        ),
      ),
    );
  }

  static String _formatCurrency(BuildContext context, Balance balance) {
    final locale = Localizations.localeOf(context).toString();
    return euroCurrencyFormatter.formatMoney(balance.balance, locale: locale);
  }
}

class _BalanceContent extends StatelessWidget {
  const _BalanceContent({
    required this.label,
    required this.value,
    required this.valueStyle,
    required this.icon,
  });

  final String label;
  final String value;
  final TextStyle valueStyle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: AppColors.brandContainer,
            borderRadius: BorderRadius.circular(AppSpacing.s12),
          ),
          child: Icon(icon, color: AppColors.brand),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption),
              const SizedBox(height: AppSpacing.s6),
              Text(value, style: valueStyle),
            ],
          ),
        ),
      ],
    );
  }
}

String _tripStatusLabel(AppLocalizations l10n, TripState state) {
  switch (state) {
    case TripState.requested:
      return l10n.clientDashboardCurrentTripStatusRequested;
    case TripState.driverAssignedWaitingAcceptance:
      return l10n.clientDashboardCurrentTripStatusDriverAssigned;
    case TripState.driverAccepted:
      return l10n.clientDashboardCurrentTripStatusDriverAccepted;
    case TripState.driverDeclined:
      return l10n.clientDashboardCurrentTripStatusDriverDeclined;
    case TripState.driverEnRoute:
      return l10n.clientDashboardCurrentTripStatusDriverEnRoute;
    case TripState.driverArrived:
      return l10n.clientDashboardCurrentTripStatusDriverArrived;
    case TripState.inTrip:
      return l10n.clientDashboardCurrentTripStatusInTrip;
    case TripState.arrivedDestination:
      return l10n.clientDashboardCurrentTripStatusArrivedDestination;
    case TripState.extensionWindow:
      return l10n.clientDashboardCurrentTripStatusExtensionWindow;
    case TripState.cancelledByClient:
      return l10n.clientDashboardCurrentTripStatusCancelledByClient;
    case TripState.cancelledByDriver:
      return l10n.clientDashboardCurrentTripStatusCancelledByDriver;
    case TripState.noShow:
      return l10n.clientDashboardCurrentTripStatusNoShow;
    case TripState.completed:
      return l10n.clientDashboardCurrentTripStatusCompleted;
    case TripState.chargeApplied:
      return l10n.clientDashboardCurrentTripStatusChargeApplied;
    case TripState.noDriversAvailable:
      return l10n.clientDashboardCurrentTripStatusNoDriversAvailable;
  }
}

class _CurrentTripCard extends ConsumerWidget {
  const _CurrentTripCard({
    super.key,
    required this.title,
    required this.trip,
    required this.statusLabel,
    required this.onViewTrip,
  });

  final String title;
  final Trip trip;
  final String statusLabel;
  final VoidCallback onViewTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final timerAsync = ref.watch(tripStatusTimerStreamProvider(trip));
    final timerText = timerAsync.when(
      data: (timer) {
        final totalSeconds = timer.value.inSeconds;
        final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
        final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
        final suffix = timer.mode.name == 'countdown'
            ? 'restante'
            : 'decorrido';
        return '$minutes:$seconds · $suffix';
      },
      loading: () => 'A carregar temporizador…',
      error: (error, stackTrace) => 'Temporizador indisponível.',
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppTypography.title)),
                Chip(
                  label: Text(
                    statusLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.brand,
                    ),
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            _AddressRow(
              label: l10n.clientDashboardCurrentTripPickupLabel,
              address: trip.pickup.address,
              icon: Icons.my_location_outlined,
            ),
            const SizedBox(height: AppSpacing.s12),
            _AddressRow(
              label: l10n.clientDashboardCurrentTripDestinationLabel,
              address: trip.destination.address,
              icon: Icons.location_on_outlined,
            ),
            const SizedBox(height: AppSpacing.s12),
            Text(timerText, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.s8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onViewTrip,
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text('Ver viagem'),
                style: TextButton.styleFrom(
                  textStyle: AppTypography.label,
                  foregroundColor: AppColors.brand,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostChargeExtensionCard extends ConsumerWidget {
  const _PostChargeExtensionCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = trip.postChargeExtension;
    final l10n = AppLocalizations.of(context);
    final currentCycle = flow.currentCycle;
    final actionState = ref.watch(
      clientPostChargeExtensionActionControllerProvider,
    );
    final actionController = ref.read(
      clientPostChargeExtensionActionControllerProvider.notifier,
    );
    final locale = Localizations.localeOf(context).toString();
    final moneyFormatter = euroCurrencyFormatter;

    final lastHistoryCycle = flow.history.isEmpty ? null : flow.history.last;
    final showLastChargeSummary =
        lastHistoryCycle?.chargeStatus ==
            TripPostChargeExtensionCycleChargeStatus.succeeded &&
        lastHistoryCycle?.chargedAmount != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.clientPostChargeExtensionCardTitle,
                    style: AppTypography.title,
                  ),
                ),
                Chip(
                  label: Text(
                    _statusLabel(l10n, flow.status),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.brand,
                    ),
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
            if (showLastChargeSummary) ...[
              const SizedBox(height: AppSpacing.s12),
              _ExtensionChargeSummaryRow(
                cycle: lastHistoryCycle!,
                locale: locale,
                moneyFormatter: moneyFormatter,
              ),
            ],
            const SizedBox(height: AppSpacing.s12),
            ..._buildStatusBody(
              context: context,
              ref: ref,
              actionState: actionState,
              actionController: actionController,
              trip: trip,
              currentCycle: currentCycle,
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
                    l10n.clientPostChargeExtensionUpdating,
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStatusBody({
    required BuildContext context,
    required WidgetRef ref,
    required ClientPostChargeExtensionActionState actionState,
    required ClientPostChargeExtensionActionController actionController,
    required Trip trip,
    required TripPostChargeExtensionCycle? currentCycle,
  }) {
    final flow = trip.postChargeExtension;
    final l10n = AppLocalizations.of(context);
    switch (flow.status) {
      case TripPostChargeExtensionStatus.clientPrompt:
        return [
          Text(
            l10n.clientPostChargeExtensionClientPromptDescription,
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final minutes in const [5, 10, 15, 30])
                FilledButton.tonal(
                  onPressed: actionState.isSubmitting
                      ? null
                      : () => actionController.requestDuration(
                          trip: trip,
                          durationMinutes: minutes,
                        ),
                  child: Text(
                    l10n.clientPostChargeExtensionPresetMinutes(minutes),
                  ),
                ),
              OutlinedButton(
                onPressed: actionState.isSubmitting
                    ? null
                    : () => _promptCustomMinutes(
                        context: context,
                        onSubmit: (minutes) => actionController.requestDuration(
                          trip: trip,
                          durationMinutes: minutes,
                        ),
                      ),
                child: Text(l10n.clientPostChargeExtensionCustomDurationAction),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: actionState.isSubmitting
                  ? null
                  : () => actionController.closeFlow(tripId: trip.id),
              icon: const Icon(Icons.close, size: 16),
              label: Text(l10n.clientPostChargeExtensionCloseAction),
            ),
          ),
        ];
      case TripPostChargeExtensionStatus.driverPending:
        return [
          Text(
            currentCycle == null
                ? l10n.clientPostChargeExtensionDriverPendingRequested
                : l10n.clientPostChargeExtensionDriverPendingRequestedWithMinutes(
                    currentCycle.requestedMinutes,
                  ),
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s8),
          PostChargeExtensionCountdownText(
            targetAt: flow.nextActionAt,
            prefix: l10n.clientPostChargeExtensionDriverPendingCountdownPrefix,
            expiredText: l10n.clientPostChargeExtensionCountdownExpiring,
            style: AppTypography.bodySmall.copyWith(color: AppColors.brand),
          ),
          const SizedBox(height: AppSpacing.s12),
          OutlinedButton(
            onPressed: actionState.isSubmitting
                ? null
                : () => actionController.closeFlow(tripId: trip.id),
            child: Text(l10n.clientPostChargeExtensionCancelRequestAction),
          ),
        ];
      case TripPostChargeExtensionStatus.active:
        return [
          Text(
            currentCycle == null
                ? l10n.clientPostChargeExtensionActiveDescription
                : l10n.clientPostChargeExtensionActiveDescriptionWithMinutes(
                    currentCycle.requestedMinutes,
                  ),
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s6),
          Text(
            l10n.clientPostChargeExtensionDriverBusyHint,
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s8),
          PostChargeExtensionCountdownText(
            targetAt: currentCycle?.endsAt ?? flow.nextActionAt,
            prefix: l10n.clientPostChargeExtensionActiveCountdownPrefix,
            expiredText: l10n.clientPostChargeExtensionCountdownClosingCycle,
            style: AppTypography.bodySmall.copyWith(color: AppColors.brand),
          ),
          const SizedBox(height: AppSpacing.s12),
          FilledButton(
            onPressed: actionState.isSubmitting
                ? null
                : () => actionController.endEarly(tripId: trip.id),
            child: Text(l10n.clientPostChargeExtensionEndNowAction),
          ),
        ];
      case TripPostChargeExtensionStatus.chargeApplying:
        return [
          Text(
            l10n.clientPostChargeExtensionChargeApplyingDescription,
            style: AppTypography.body,
          ),
        ];
      case TripPostChargeExtensionStatus.closed:
        final feedback = _clientPostChargeFeedbackMapper.buildFromClosedFlow(
          l10n: l10n,
          audience: PostChargeExtensionFeedbackAudience.client,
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

  String _statusLabel(
    AppLocalizations l10n,
    TripPostChargeExtensionStatus status,
  ) {
    switch (status) {
      case TripPostChargeExtensionStatus.clientPrompt:
        return l10n.clientPostChargeExtensionStatusClientPrompt;
      case TripPostChargeExtensionStatus.driverPending:
        return l10n.clientPostChargeExtensionStatusDriverPending;
      case TripPostChargeExtensionStatus.active:
        return l10n.clientPostChargeExtensionStatusActive;
      case TripPostChargeExtensionStatus.chargeApplying:
        return l10n.clientPostChargeExtensionStatusChargeApplying;
      case TripPostChargeExtensionStatus.closed:
        return l10n.clientPostChargeExtensionStatusClosed;
    }
  }

  Future<void> _promptCustomMinutes({
    required BuildContext context,
    required Future<void> Function(int minutes) onSubmit,
  }) async {
    final minutes = await showDialog<int>(
      context: context,
      builder: (dialogContext) => const _CustomExtensionMinutesDialog(),
    );
    if (minutes == null) {
      return;
    }
    if (!context.mounted) {
      return;
    }
    if (minutes < 5 || minutes > 60) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.clientPostChargeExtensionInvalidDurationRange),
        ),
      );
      return;
    }
    await onSubmit(minutes);
  }
}

class _CustomExtensionMinutesDialog extends StatefulWidget {
  const _CustomExtensionMinutesDialog();

  @override
  State<_CustomExtensionMinutesDialog> createState() =>
      _CustomExtensionMinutesDialogState();
}

class _CustomExtensionMinutesDialogState
    extends State<_CustomExtensionMinutesDialog> {
  final _formKey = GlobalKey<FormState>();
  final _minutesFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _textController;
  late final FocusNode _minutesFocusNode;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _minutesFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _textController.dispose();
    _minutesFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.clientPostChargeExtensionCustomDialogTitle),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: TextFormField(
          key: _minutesFieldKey,
          focusNode: _minutesFocusNode,
          controller: _textController,
          keyboardType: TextInputType.number,
          inputFormatters: [AppInputFormatters.integerOnly],
          autofocus: true,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            labelText: l10n.clientPostChargeExtensionCustomDialogFieldLabel,
            hintText: l10n.clientPostChargeExtensionCustomDialogFieldHint,
          ),
          validator: AppValidators.intRange(
            min: 5,
            max: 60,
            requiredMessage: l10n.clientPostChargeExtensionInvalidDurationRange,
            invalidMessage: l10n.clientPostChargeExtensionInvalidDurationRange,
            outOfRangeMessage:
                l10n.clientPostChargeExtensionInvalidDurationRange,
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.clientPostChargeExtensionCustomDialogCancel),
        ),
        FilledButton(
          onPressed: _canSubmit() ? _handleSubmit : null,
          child: Text(l10n.clientPostChargeExtensionCustomDialogSubmit),
        ),
      ],
    );
  }

  Future<void> _handleSubmit() async {
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _minutesFieldKey,
          focusNode: _minutesFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }
    final value = int.tryParse(_textController.text.trim());
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(value);
  }

  bool _canSubmit() {
    final value = int.tryParse(_textController.text.trim());
    return value != null && value >= 5 && value <= 60;
  }
}

class _ExtensionChargeSummaryRow extends StatelessWidget {
  const _ExtensionChargeSummaryRow({
    required this.cycle,
    required this.locale,
    required this.moneyFormatter,
  });

  final TripPostChargeExtensionCycle cycle;
  final String locale;
  final CurrencyFormatter moneyFormatter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chargedAmount = cycle.chargedAmount;
    if (chargedAmount == null) {
      return const SizedBox.shrink();
    }
    final amountLabel = moneyFormatter.formatMoney(
      chargedAmount,
      locale: locale,
      currency: chargedAmount.currency,
    );
    final billedMinutes = cycle.billedMinutes ?? cycle.requestedMinutes;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.brandContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.receipt_long_outlined, color: AppColors.brand),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              l10n.clientPostChargeExtensionLastChargeSummary(
                amountLabel,
                billedMinutes,
              ),
              style: AppTypography.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.label,
    required this.address,
    required this.icon,
  });

  final String label;
  final String address;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption),
              const SizedBox(height: AppSpacing.s4),
              Text(address, style: AppTypography.body),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrentTripEmptyCard extends StatelessWidget {
  const _CurrentTripEmptyCard({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: AppColors.brandContainer,
                borderRadius: BorderRadius.circular(AppSpacing.s12),
              ),
              child: const Icon(
                Icons.directions_car_filled_outlined,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.title),
                  const SizedBox(height: AppSpacing.s6),
                  Text(description, style: AppTypography.body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _handleClientPostChargeWatcherDrop({
  required BuildContext context,
  required WidgetRef ref,
  required Trip previousTrip,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }

  final fallbackSignature = _postChargeFeedbackSignature(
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
      _showClientPostChargeDropFallback(
        ref: ref,
        messenger: messenger,
        l10n: l10n,
        signature: fallbackSignature,
      );
      if (kDebugMode) {
        developer.log(
          'One-shot fetch após watcher drop não devolveu flow fechado '
          '(trip=${previousTrip.id}).',
          name: 'ClientDashboardScreen',
        );
      }
      return;
    }
    final flow = fetchedTrip.postChargeExtension;
    final signature = _postChargeFeedbackSignature(
      tripId: fetchedTrip.id,
      updatedAt: flow.updatedAt,
      closedReason: flow.closedReason,
      errorCode: flow.lastErrorCode,
      suffix: 'closed',
    );
    final dedupKey = ref.read(_clientPostChargeFeedbackDedupKeyProvider);
    if (dedupKey == signature) {
      return;
    }
    final feedback = _clientPostChargeFeedbackMapper.buildFromClosedFlow(
      l10n: l10n,
      audience: PostChargeExtensionFeedbackAudience.client,
      closedReason: flow.closedReason,
      errorCode: flow.lastErrorCode,
    );
    messenger.showSnackBar(
      SnackBar(content: Text(_postChargeFeedbackText(feedback))),
    );
    ref.read(_clientPostChargeFeedbackDedupKeyProvider.notifier).state =
        signature;
  } catch (error, stackTrace) {
    if (kDebugMode) {
      developer.log(
        'Falha no one-shot fetch após watcher drop do prolongamento: $error',
        name: 'ClientDashboardScreen',
        stackTrace: stackTrace,
      );
    }
    _showClientPostChargeDropFallback(
      ref: ref,
      messenger: messenger,
      l10n: l10n,
      signature: fallbackSignature,
    );
  }
}

void _showClientPostChargeDropFallback({
  required WidgetRef ref,
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required String signature,
}) {
  final dedupKey = ref.read(_clientPostChargeFeedbackDedupKeyProvider);
  if (dedupKey == signature) {
    return;
  }
  messenger.showSnackBar(
    SnackBar(content: Text(l10n.clientPostChargeExtensionTerminalSyncFallback)),
  );
  ref.read(_clientPostChargeFeedbackDedupKeyProvider.notifier).state =
      signature;
}

String _postChargeFeedbackText(PostChargeExtensionFeedbackUiModel feedback) {
  final detail = feedback.detail?.trim();
  if (detail == null || detail.isEmpty) {
    return feedback.message;
  }
  return '${feedback.message}\n$detail';
}

String _postChargeFeedbackSignature({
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

class _DebtWarningCard extends StatelessWidget {
  const _DebtWarningCard({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, color: colorScheme.error),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.title.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    description,
                    style: AppTypography.body.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.tripsLabel,
    required this.reservationsLabel,
    required this.onTrips,
    required this.onReservations,
  });

  final String tripsLabel;
  final String reservationsLabel;
  final VoidCallback onTrips;
  final VoidCallback onReservations;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.history,
            title: tripsLabel,
            onTap: onTrips,
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: _ActionCard(
            icon: Icons.event_outlined,
            title: reservationsLabel,
            onTap: onReservations,
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: AppColors.brandContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.s12),
                ),
                child: Icon(icon, color: AppColors.brand),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAccessSection extends StatelessWidget {
  const _QuickAccessSection({
    required this.favoritesTitle,
    required this.scheduleTitle,
    required this.scheduleDescription,
    required this.favorites,
    required this.onFavoriteTap,
    required this.onSchedule,
  });

  final String favoritesTitle;
  final String scheduleTitle;
  final String scheduleDescription;
  final List<String> favorites;
  final ValueChanged<String> onFavoriteTap;
  final VoidCallback onSchedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = [
      for (final label in favorites)
        _QuickDestination(label: label, icon: _iconForDestination(label, l10n)),
      _QuickDestination(
        label: l10n.clientDashboardFavoriteAdd,
        icon: Icons.add,
      ),
    ];

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(favoritesTitle, style: AppTypography.title),
                const SizedBox(height: AppSpacing.s12),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: destinations.length,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4,
                    ),
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: AppSpacing.s8),
                    itemBuilder: (context, index) {
                      final destination = destinations[index];
                      return ActionChip(
                        label: Text(destination.label),
                        avatar: destination.icon == null
                            ? null
                            : Icon(destination.icon, size: 18),
                        onPressed: () => onFavoriteTap(destination.label),
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        Card(
          child: ListTile(
            onTap: onSchedule,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s8,
            ),
            leading: Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: AppColors.brandContainer,
                borderRadius: BorderRadius.circular(AppSpacing.s12),
              ),
              child: const Icon(
                Icons.event_available_outlined,
                color: AppColors.brand,
              ),
            ),
            title: Text(scheduleTitle, style: AppTypography.title),
            subtitle: Text(
              scheduleDescription,
              style: AppTypography.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        ),
      ],
    );
  }
}

class _QuickDestination {
  const _QuickDestination({required this.label, required this.icon});

  final String label;
  final IconData? icon;
}

IconData? _iconForDestination(String label, AppLocalizations l10n) {
  if (label == l10n.clientDashboardFavoriteHome) {
    return Icons.home_outlined;
  }
  if (label == l10n.clientDashboardFavoriteWork) {
    return Icons.work_outline;
  }
  if (label == l10n.clientDashboardFavoriteAirport) {
    return Icons.flight_outlined;
  }
  return null;
}
