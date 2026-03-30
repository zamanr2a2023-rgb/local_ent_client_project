import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../app/config/environment_config.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/rating_stars.dart';
import '../../../../app/presentation/providers/display_currency_controller.dart';
import '../../../../core/domain/entities/share_anchor_bounds.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../../admin/presentation/providers/admin_balance_adjustment_controller.dart';
import '../../../admin/presentation/providers/admin_balance_adjustment_state.dart';
import '../../../admin/presentation/widgets/admin_balance_adjustment_sheet.dart';
import '../../../currency/application/providers/currency_fx_domain_providers.dart';
import '../../../trips/domain/entities/geo_bounds.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_event.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_payment_status.dart';
import '../../../trips/domain/entities/trip_receipt.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/presentation/formatters/trip_detail_participant_identity_formatter.dart';
import '../../../trips/presentation/providers/critical_trip_action_availability_provider.dart';
import '../formatters/trip_receipt_content_builder.dart';
import '../models/trip_receipt_content.dart';
import '../providers/client_trip_receipt_export_controller.dart';
import '../providers/trip_rating_controller.dart';
import '../providers/client_trip_events_provider.dart';
import '../providers/client_trip_detail_provider.dart';
import '../providers/client_trip_route_provider.dart';

class ClientTripDetailScreen extends ConsumerWidget {
  const ClientTripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profileState = ref.watch(currentUserProfileProvider);
    final currentUserId = profileState.maybeWhen(
      data: (profile) => profile?.uid,
      orElse: () => null,
    );
    final isAdmin = profileState.maybeWhen(
      data: (profile) => profile?.role == ProfileRole.admin,
      orElse: () => false,
    );
    final isClient = profileState.maybeWhen(
      data: (profile) => profile?.role == ProfileRole.client,
      orElse: () => false,
    );
    if (isAdmin) {
      ref.listen(adminBalanceAdjustmentControllerProvider, (previous, next) {
        if (next.status == AdminBalanceAdjustmentStatus.success) {
          _showSnackBar(
            context,
            l10n.adminBalancesAdjustSuccess,
            isError: false,
          );
          ref.read(adminBalanceAdjustmentControllerProvider.notifier).reset();
        }
        if (next.status == AdminBalanceAdjustmentStatus.error) {
          final message =
              _adjustmentErrorMessage(l10n, next.error) ??
              l10n.adminBalancesAdjustRequestFailed;
          _showSnackBar(context, message, isError: true);
        }
      });
    }
    ref.listen<ClientTripReceiptExportState>(
      clientTripReceiptExportControllerProvider(tripId),
      (previous, next) {
        if (next.hasError && next.status != previous?.status) {
          _showSnackBar(
            context,
            l10n.clientTripDetailReceiptExportError,
            isError: true,
          );
          ref
              .read(clientTripReceiptExportControllerProvider(tripId).notifier)
              .clear();
        }
      },
    );
    final tripState = ref.watch(clientTripDetailProvider(tripId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.clientTripDetailTitle)),
      body: tripState.when(
        data: (trip) {
          if (trip == null) {
            return _EmptyState(
              title: l10n.clientTripDetailMissingTitle,
              description: l10n.clientTripDetailMissingBody,
            );
          }
          ref.listen<TripRatingState>(tripRatingControllerProvider(trip.id), (
            previous,
            next,
          ) {
            if (next.didSubmit && next.didSubmit != previous?.didSubmit) {
              _showSnackBar(
                context,
                l10n.clientTripRatingSuccess,
                isError: false,
              );
              ref
                  .read(tripRatingControllerProvider(trip.id).notifier)
                  .clearOutcome();
              ref.invalidate(clientTripDetailProvider(trip.id));
            }
            if (next.errorCode != null &&
                next.errorCode != previous?.errorCode) {
              _showSnackBar(
                context,
                _ratingErrorMessage(l10n, next.errorCode!),
                isError: true,
              );
              ref
                  .read(tripRatingControllerProvider(trip.id).notifier)
                  .clearOutcome();
            }
          });
          final summary = ref.watch(buildClientTripSummaryProvider)(trip);
          final payment = trip.payment;
          final isPackageCovered =
              trip.packageCoverage?.isIncludedFare ?? false;
          final shouldShowPaymentStatus =
              (trip.state == TripState.completed ||
                  trip.state == TripState.chargeApplied) &&
              payment.status != TripPaymentStatus.none &&
              !isPackageCovered;
          final shouldShowReceipt = shouldShowPaymentStatus && payment.isPaid;
          final canShowRating =
              isClient &&
              (trip.state == TripState.completed ||
                  trip.state == TripState.chargeApplied) &&
              (payment.isPaid ||
                  payment.isPending ||
                  payment.status == TripPaymentStatus.none);
          final ratingState = canShowRating
              ? ref.watch(tripRatingControllerProvider(trip.id))
              : const TripRatingState();
          final exportState = ref.watch(
            clientTripReceiptExportControllerProvider(tripId),
          );
          final TripReceipt? receipt = shouldShowReceipt
              ? ref.watch(buildTripReceiptProvider)(trip)
              : null;
          final isCriticalActionEnabled = ref.watch(
            criticalTripActionAvailabilityProvider,
          );
          final retryActorId = payment.isFailed
              ? (isAdmin ? currentUserId : trip.participants.clientId)
              : null;
          final routeState = ref.watch(clientTripRouteProvider(tripId));
          final eventsState = ref.watch(clientTripEventsProvider(tripId));
          final dateLabel = _tripDateLabel(summary?.date, l10n);
          final statusLabel = _tripStatusLabel(l10n, trip.state);
          final locale = Localizations.localeOf(context).toString();
          final moneyFormatter = euroCurrencyFormatter;
          final receiptLabels = TripReceiptLabels(
            base: l10n.clientTripDetailReceiptBase,
            distance: l10n.clientTripDetailReceiptDistance,
            waiting: l10n.clientTripDetailReceiptWaiting,
            penalties: l10n.clientTripDetailReceiptPenalties,
            surcharge: l10n.clientTripDetailReceiptSurcharge,
            multiplier: l10n.clientTripDetailReceiptMultiplier,
            subtotal: l10n.clientTripDetailReceiptSubtotal,
            discount: l10n.clientTripDetailReceiptDiscount,
            total: l10n.clientTripDetailReceiptTotal,
            noMetering: l10n.clientTripDetailReceiptNoMetering,
          );
          final receiptContent = shouldShowReceipt && receipt != null
              ? const TripReceiptContentBuilder().build(
                  receipt: receipt,
                  moneyFormatter: moneyFormatter,
                  locale: locale,
                  labels: receiptLabels,
                  multiplierDetailLabel: _multiplierCompositionLabel(
                    trip,
                    l10n,
                  ),
                )
              : null;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            children: <Widget>[
              _DetailCard(
                title: dateLabel,
                status: statusLabel,
                pickup: trip.pickup.address,
                destination: trip.destination.address,
                finalCost: summary?.finalCostMinor == null
                    ? null
                    : moneyFormatter.formatMinor(
                        summary!.finalCostMinor!,
                        locale: locale,
                        sourceCurrency: CurrencyCode.eur,
                      ),
              ),
              if (isPackageCovered) ...<Widget>[
                const SizedBox(height: AppSpacing.s16),
                _PackageCoverageCard(
                  message: l10n.clientTripPackageIncludedBanner,
                ),
              ],
              const SizedBox(height: AppSpacing.s16),
              _TripParticipantsSection(trip: trip),
              const SizedBox(height: AppSpacing.s16),
              _TripMapSection(
                title: l10n.clientTripDetailMapTitle,
                pickup: trip.pickup,
                destination: trip.destination,
                routeState: routeState,
                emptyMessage: l10n.clientTripDetailMapEmpty,
                loadingMessage: l10n.clientTripDetailMapLoading,
                errorMessage: l10n.clientTripDetailMapError,
                noKeyMessage: l10n.clientTripDetailMapUnavailable,
              ),
              const SizedBox(height: AppSpacing.s16),
              _TripTimelineSection(
                title: l10n.clientTripDetailTimelineTitle,
                eventsState: eventsState,
                emptyMessage: l10n.clientTripDetailTimelineEmpty,
                statusLabelBuilder: (state) => _tripStatusLabel(l10n, state),
                dateFormatter: _tripEventDateLabel,
              ),
              const SizedBox(height: AppSpacing.s16),
              if (shouldShowPaymentStatus && !shouldShowReceipt)
                _PaymentStatusCard(
                  status: payment.status,
                  pendingTitle: l10n.tripPaymentPendingTitle,
                  pendingMessage: l10n.tripPaymentPendingMessage,
                  failedTitle: l10n.tripPaymentFailedTitle,
                  failedMessage: l10n.tripPaymentFailedMessage,
                  retryLabel: l10n.tripPaymentRetryAction,
                  onRetry: retryActorId == null || !isCriticalActionEnabled
                      ? null
                      : () => _retryPayment(
                          context,
                          ref,
                          trip,
                          actorId: retryActorId,
                        ),
                ),
              if (isAdmin) ...[
                const SizedBox(height: AppSpacing.s16),
                _AdminActionsCard(
                  onRetryPayment:
                      retryActorId == null || !isCriticalActionEnabled
                      ? null
                      : () => _retryPayment(
                          context,
                          ref,
                          trip,
                          actorId: retryActorId,
                        ),
                  onAdjustBalance: trip.participants.clientId.isEmpty
                      ? null
                      : () => _openBalanceAdjustmentSheet(
                          context,
                          ref,
                          clientId: trip.participants.clientId,
                          clientName: l10n.adminBalancesAnonymousClient,
                        ),
                ),
              ],
              if (shouldShowReceipt && receipt != null) ...[
                _TripReceiptSection(
                  title: l10n.clientTripDetailReceiptTitle,
                  content: receiptContent!,
                  exportLabel: l10n.clientTripDetailReceiptExportAction,
                  isExporting: exportState.isLoading,
                  onExportPressed: (buttonContext) {
                    ref
                        .read(
                          clientTripReceiptExportControllerProvider(
                            tripId,
                          ).notifier,
                        )
                        .export(
                          trip: trip,
                          receiptContent: receiptContent,
                          title: l10n.clientTripDetailReceiptTitle,
                          referenceLabel:
                              l10n.clientTripDetailReceiptReferenceLabel,
                          dateLabel: dateLabel,
                          pickupLabel: l10n.clientTripsPickupLabel,
                          destinationLabel: l10n.clientTripsDestinationLabel,
                          shareAnchorBounds: _buildShareAnchorBounds(
                            buttonContext,
                          ),
                        );
                  },
                ),
              ],
              if (canShowRating) ...[
                const SizedBox(height: AppSpacing.s16),
                _TripRatingSection(
                  trip: trip,
                  ratingState: ratingState,
                  isSubmitting: ratingState.isSubmitting,
                  onRatingChanged: (value) => ref
                      .read(tripRatingControllerProvider(trip.id).notifier)
                      .updateRating(value),
                  onFeedbackChanged: (value) => ref
                      .read(tripRatingControllerProvider(trip.id).notifier)
                      .updateFeedback(value),
                  onSubmit: currentUserId == null
                      ? null
                      : () => ref
                            .read(
                              tripRatingControllerProvider(trip.id).notifier,
                            )
                            .submit(trip: trip, clientId: currentUserId),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          developer.log(
            'Erro ao carregar detalhe da viagem $tripId: $error',
            name: 'ClientTripDetailScreen',
            stackTrace: stackTrace,
          );
          return _ErrorState(
            message: l10n.clientTripDetailError,
            onRetry: () => ref.invalidate(clientTripDetailProvider(tripId)),
          );
        },
      ),
    );
  }

  Future<void> _retryPayment(
    BuildContext context,
    WidgetRef ref,
    Trip trip, {
    required String? actorId,
  }) async {
    if (!trip.payment.isFailed) {
      return;
    }
    if (actorId == null || actorId.trim().isEmpty) {
      developer.log(
        'Actor em falta para reprocessar pagamento da viagem ${trip.id}.',
        name: 'ClientTripDetailScreen',
      );
      return;
    }
    final clientId = trip.participants.clientId;
    if (clientId.isEmpty) {
      developer.log(
        'Cliente em falta para reprocessar pagamento da viagem ${trip.id}.',
        name: 'ClientTripDetailScreen',
      );
      return;
    }
    try {
      developer.log(
        'A pedir reprocessamento de pagamento para ${trip.id} '
        '(actor: $actorId).',
        name: 'ClientTripDetailScreen',
      );
      await ref.read(requestTripPaymentRetryProvider)(
        trip: trip,
        actorId: actorId,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao pedir reprocessamento do pagamento: $error',
        name: 'ClientTripDetailScreen',
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).tripPaymentRetryFailed),
          ),
        );
      }
    }
  }

  void _openBalanceAdjustmentSheet(
    BuildContext context,
    WidgetRef ref, {
    required String clientId,
    required String clientName,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(adminBalanceAdjustmentControllerProvider);
            final selectedCurrency =
                ref.watch(displayCurrencyControllerProvider).valueOrNull ??
                CurrencyCode.cve;
            final fxSnapshot = ref
                .watch(currencyFxSnapshotProvider)
                .valueOrNull;
            final locale = Localizations.localeOf(context).toString();
            return AdminBalanceAdjustmentSheet(
              clientName: clientName,
              clientId: clientId,
              selectedCurrency: selectedCurrency,
              buildEurEquivalent: (amountText) {
                final eurMinor = ref
                    .read(adminBalanceAdjustmentControllerProvider.notifier)
                    .previewEurMinor(
                      amountText: amountText,
                      inputCurrency: selectedCurrency,
                      snapshot: fxSnapshot,
                    );
                if (eurMinor == null) {
                  return null;
                }
                return euroCurrencyFormatter.formatMinor(
                  eurMinor,
                  locale: locale,
                  sourceCurrency: CurrencyCode.eur,
                  currency: CurrencyCode.eur,
                );
              },
              isSubmitting: state.isLoading,
              errorMessage: _adjustmentErrorMessage(
                AppLocalizations.of(context),
                state.error,
              ),
              onSubmit:
                  ({
                    required String amountText,
                    required String reason,
                    required bool isCredit,
                  }) {
                    return ref
                        .read(adminBalanceAdjustmentControllerProvider.notifier)
                        .submitAdjustment(
                          clientId: clientId,
                          amountText: amountText,
                          reason: reason,
                          isCredit: isCredit,
                          inputCurrency: selectedCurrency,
                        );
                  },
            );
          },
        );
      },
    );
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    final color = isError
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  String? _adjustmentErrorMessage(
    AppLocalizations l10n,
    AdminBalanceAdjustmentError? error,
  ) {
    switch (error) {
      case AdminBalanceAdjustmentError.missingFields:
        return l10n.adminBalancesAdjustMissingFields;
      case AdminBalanceAdjustmentError.invalidAmount:
        return l10n.adminBalancesAdjustInvalidAmount;
      case AdminBalanceAdjustmentError.missingFx:
        return l10n.adminBalancesAdjustMissingFx;
      case AdminBalanceAdjustmentError.missingAdmin:
        return l10n.adminBalancesAdjustMissingAdmin;
      case AdminBalanceAdjustmentError.requestFailed:
        return l10n.adminBalancesAdjustRequestFailed;
      case null:
        return null;
    }
  }

  ShareAnchorBounds? _buildShareAnchorBounds(BuildContext context) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }
    final origin = renderObject.localToGlobal(Offset.zero);
    final size = renderObject.size;
    return ShareAnchorBounds(
      left: origin.dx,
      top: origin.dy,
      width: size.width,
      height: size.height,
    );
  }

  String _tripDateLabel(DateTime? date, AppLocalizations l10n) {
    if (date == null) {
      return l10n.clientTripsDateUnknown;
    }
    final dateFormat = DateFormat.yMMMMd(l10n.localeName);
    final timeFormat = DateFormat.Hm(l10n.localeName);
    return '${dateFormat.format(date)} · ${timeFormat.format(date)}';
  }

  String _tripEventDateLabel(DateTime? date, AppLocalizations l10n) {
    if (date == null) {
      return l10n.clientTripsDateUnknown;
    }
    final dateFormat = DateFormat.yMMMd(l10n.localeName);
    final timeFormat = DateFormat.Hm(l10n.localeName);
    return '${dateFormat.format(date)} · ${timeFormat.format(date)}';
  }

  String _multiplierCompositionLabel(Trip trip, AppLocalizations l10n) {
    final labels = <String>[];
    if (trip.pricingSnapshot.pricingScheduleId != null) {
      labels.add(l10n.clientTripPreviewMultiplierTimeRange);
    }
    if (trip.pricingSnapshot.specialDayId != null) {
      labels.add(l10n.clientTripPreviewMultiplierHoliday);
    }
    if (labels.isEmpty) {
      return l10n.clientTripPreviewMultiplierFallback;
    }
    return labels.join(' × ');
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
}

class _PaymentStatusCard extends StatelessWidget {
  const _PaymentStatusCard({
    required this.status,
    required this.pendingTitle,
    required this.pendingMessage,
    required this.failedTitle,
    required this.failedMessage,
    required this.retryLabel,
    this.onRetry,
  });

  final TripPaymentStatus status;
  final String pendingTitle;
  final String pendingMessage;
  final String failedTitle;
  final String failedMessage;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (status == TripPaymentStatus.paid) {
      return const SizedBox.shrink();
    }
    final isFailed = status == TripPaymentStatus.failed;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFailed ? failedTitle : pendingTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            isFailed ? failedMessage : pendingMessage,
            style: AppTypography.body,
          ),
          if (isFailed && onRetry != null) ...[
            const SizedBox(height: AppSpacing.s16),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: onRetry, child: Text(retryLabel)),
            ),
          ],
        ],
      ),
    );
  }
}

class _AdminActionsCard extends StatelessWidget {
  const _AdminActionsCard({
    required this.onRetryPayment,
    required this.onAdjustBalance,
  });

  final VoidCallback? onRetryPayment;
  final VoidCallback? onAdjustBalance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.adminBalancesTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onRetryPayment,
              child: Text(l10n.tripPaymentRetryAction),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onAdjustBalance,
              child: Text(l10n.adminBalancesAdjustAction),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.title,
    required this.status,
    required this.pickup,
    required this.destination,
    required this.finalCost,
  });

  final String title;
  final String status;
  final String pickup;
  final String destination;
  final String? finalCost;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _StatusPill(label: status),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          _DetailRow(label: l10n.clientTripsPickupLabel, value: pickup),
          const SizedBox(height: AppSpacing.s12),
          _DetailRow(
            label: l10n.clientTripsDestinationLabel,
            value: destination,
          ),
          if (finalCost != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            Text(
              '${l10n.clientTripsFinalCostLabel}: $finalCost',
              style: AppTypography.body,
            ),
          ],
        ],
      ),
    );
  }
}

class _PackageCoverageCard extends StatelessWidget {
  const _PackageCoverageCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.brandContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Row(
          children: <Widget>[
            const Icon(Icons.luggage_outlined, color: AppColors.brand),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                message,
                style: AppTypography.body.copyWith(color: AppColors.brand),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripParticipantsSection extends StatelessWidget {
  const _TripParticipantsSection({required this.trip});

  static const TripDetailParticipantIdentityFormatter _identityFormatter =
      TripDetailParticipantIdentityFormatter();

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clientIdentity = _identityFormatter.person(
      displayName: trip.participants.clientSummary?.displayName,
      fullName: trip.clientSupport?.displayName,
      phone: trip.clientSupport?.phone,
      unavailableLabel: l10n.tripParticipantUnavailable,
      logContext: 'ClientTripDetailScreen',
    );
    final driverIdentity = _identityFormatter.person(
      displayName: trip.participants.driverSummary?.displayName,
      unavailableLabel: l10n.tripParticipantUnavailable,
      logContext: 'ClientTripDetailScreen',
    );
    final vehicleIdentity = _identityFormatter.vehicle(
      plate: trip.participants.vehicleSummary?.plate,
      unavailableLabel: l10n.tripParticipantUnavailable,
      logContext: 'ClientTripDetailScreen',
    );
    return _SectionCard(
      title: l10n.tripParticipantsSectionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _ParticipantLine(
            label: l10n.tripParticipantClientLabel,
            title: clientIdentity.title,
            subtitle: clientIdentity.subtitle,
          ),
          const SizedBox(height: AppSpacing.s8),
          _ParticipantLine(
            label: l10n.tripParticipantDriverLabel,
            title: driverIdentity.title,
            subtitle: driverIdentity.subtitle,
          ),
          const SizedBox(height: AppSpacing.s8),
          _ParticipantLine(
            label: l10n.tripParticipantVehicleLabel,
            title: vehicleIdentity.title,
            subtitle: vehicleIdentity.subtitle,
          ),
        ],
      ),
    );
  }
}

class _ParticipantLine extends StatelessWidget {
  const _ParticipantLine({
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

class _TripMapSection extends StatelessWidget {
  const _TripMapSection({
    required this.title,
    required this.pickup,
    required this.destination,
    required this.routeState,
    required this.emptyMessage,
    required this.loadingMessage,
    required this.errorMessage,
    required this.noKeyMessage,
  });

  final String title;
  final TripLocation pickup;
  final TripLocation destination;
  final AsyncValue<ClientTripRouteSnapshot?> routeState;
  final String emptyMessage;
  final String loadingMessage;
  final String errorMessage;
  final String noKeyMessage;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: title,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        child: SizedBox(
          height: 220,
          child: _TripMapContent(
            pickup: pickup,
            destination: destination,
            routeState: routeState,
            emptyMessage: emptyMessage,
            loadingMessage: loadingMessage,
            errorMessage: errorMessage,
            noKeyMessage: noKeyMessage,
          ),
        ),
      ),
    );
  }
}

class _TripMapContent extends StatelessWidget {
  const _TripMapContent({
    required this.pickup,
    required this.destination,
    required this.routeState,
    required this.emptyMessage,
    required this.loadingMessage,
    required this.errorMessage,
    required this.noKeyMessage,
  });

  final TripLocation pickup;
  final TripLocation destination;
  final AsyncValue<ClientTripRouteSnapshot?> routeState;
  final String emptyMessage;
  final String loadingMessage;
  final String errorMessage;
  final String noKeyMessage;

  @override
  Widget build(BuildContext context) {
    if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
      return _MapPlaceholder(message: noKeyMessage);
    }
    return routeState.when(
      data: (routeSnapshot) {
        if (routeSnapshot == null) {
          return _MapPlaceholder(message: emptyMessage);
        }
        return _TripMapSnapshot(
          pickup: pickup,
          destination: destination,
          route: routeSnapshot.route,
          routeBounds: routeSnapshot.routeBounds,
        );
      },
      loading: () => _MapPlaceholder(message: loadingMessage, showLoader: true),
      error: (error, stackTrace) {
        developer.log(
          'Erro ao carregar mapa da viagem: $error',
          name: 'ClientTripDetailScreen',
          stackTrace: stackTrace,
        );
        return _MapPlaceholder(message: errorMessage);
      },
    );
  }
}

class _TripMapSnapshot extends StatefulWidget {
  const _TripMapSnapshot({
    required this.pickup,
    required this.destination,
    required this.route,
    required this.routeBounds,
  });

  final TripLocation pickup;
  final TripLocation destination;
  final TripRouteEstimate route;
  final GeoBounds? routeBounds;

  @override
  State<_TripMapSnapshot> createState() => _TripMapSnapshotState();
}

class _TripMapSnapshotState extends State<_TripMapSnapshot> {
  GoogleMapController? _mapController;
  TripRouteEstimate? _lastRoute;

  @override
  void didUpdateWidget(_TripMapSnapshot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _fitRouteIfNeeded(widget.route, widget.routeBounds);
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pickup = LatLng(widget.pickup.latitude, widget.pickup.longitude);
    final destination = LatLng(
      widget.destination.latitude,
      widget.destination.longitude,
    );
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: pickup,
        infoWindow: InfoWindow(title: l10n.clientTripsPickupLabel),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: destination,
        infoWindow: InfoWindow(title: l10n.clientTripsDestinationLabel),
      ),
    };
    final polylines = <Polyline>{
      Polyline(
        polylineId: const PolylineId('route'),
        points: widget.route.polylinePoints
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList(),
        color: AppColors.brand,
        width: 4,
      ),
    };
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      scrollGesturesEnabled: false,
      zoomGesturesEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      markers: markers,
      polylines: polylines,
      onMapCreated: _handleMapCreated,
    );
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _fitRouteIfNeeded(widget.route, widget.routeBounds);
  }

  void _fitRouteIfNeeded(TripRouteEstimate route, GeoBounds? routeBounds) {
    if (_mapController == null || route == _lastRoute || routeBounds == null) {
      return;
    }
    _lastRoute = route;
    final bounds = LatLngBounds(
      southwest: LatLng(routeBounds.minLat, routeBounds.minLng),
      northeast: LatLng(routeBounds.maxLat, routeBounds.maxLng),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController?.moveCamera(
        CameraUpdate.newLatLngBounds(bounds, AppSpacing.s48),
      );
    });
  }
}

class _TripTimelineSection extends StatelessWidget {
  const _TripTimelineSection({
    required this.title,
    required this.eventsState,
    required this.emptyMessage,
    required this.statusLabelBuilder,
    required this.dateFormatter,
  });

  final String title;
  final AsyncValue<List<TripEvent>> eventsState;
  final String emptyMessage;
  final String Function(TripState) statusLabelBuilder;
  final String Function(DateTime?, AppLocalizations) dateFormatter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionCard(
      title: title,
      child: eventsState.when(
        data: (events) {
          if (events.isEmpty) {
            return Text(emptyMessage, style: AppTypography.body);
          }
          return Column(
            children: events
                .map(
                  (event) => _TimelineItem(
                    title: statusLabelBuilder(event.toState),
                    subtitle: dateFormatter(event.createdAt, l10n),
                  ),
                )
                .toList(),
          );
        },
        loading: () => const _InlineLoader(),
        error: (error, stackTrace) {
          developer.log(
            'Erro ao carregar linha temporal: $error',
            name: 'ClientTripDetailScreen',
            stackTrace: stackTrace,
          );
          return Text(
            l10n.clientTripDetailTimelineError,
            style: AppTypography.body,
          );
        },
      ),
    );
  }
}

class _TripReceiptSection extends StatelessWidget {
  const _TripReceiptSection({
    required this.title,
    required this.content,
    required this.exportLabel,
    required this.isExporting,
    required this.onExportPressed,
  });

  final String title;
  final TripReceiptContent content;
  final String exportLabel;
  final bool isExporting;
  final ValueChanged<BuildContext> onExportPressed;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: title,
      headerAction: Builder(
        builder: (buttonContext) {
          return TextButton.icon(
            onPressed: isExporting
                ? null
                : () => onExportPressed(buttonContext),
            icon: isExporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(exportLabel),
          );
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (content.note != null &&
              content.note!.trim().isNotEmpty) ...<Widget>[
            Text(content.note!, style: AppTypography.body),
            const SizedBox(height: AppSpacing.s12),
          ],
          for (var index = 0; index < content.lines.length; index++) ...[
            if (index > 0)
              SizedBox(
                height: content.lines[index].isHighlighted
                    ? AppSpacing.s16
                    : AppSpacing.s8,
              ),
            if (index > 0 &&
                (content.lines[index].isHighlighted ||
                    content.lines[index - 1].isHighlighted))
              const Divider(height: AppSpacing.s8),
            _ReceiptLineItem(
              label: content.lines[index].label,
              value: content.lines[index].value,
              valueStyle: content.lines[index].isHighlighted
                  ? Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: AppColors.brand)
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _ReceiptLineItem extends StatelessWidget {
  const _ReceiptLineItem({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Text(
          value,
          style: valueStyle ?? Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.right,
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.headerAction,
  });

  final String title;
  final Widget child;
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (headerAction != null) ...[
                const SizedBox(width: AppSpacing.s12),
                headerAction!,
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          child,
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: AppSpacing.s4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.brand,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineLoader extends StatelessWidget {
  const _InlineLoader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: AppSpacing.s12),
        Text(
          AppLocalizations.of(context).clientTripDetailTimelineLoading,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(value, style: AppTypography.body),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.brand.withAlpha(26),
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.brand),
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.message, this.showLoader = false});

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
            children: <Widget>[
              if (showLoader) ...<Widget>[
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.s16),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _ratingErrorMessage(AppLocalizations l10n, String code) {
  switch (code) {
    case 'missing_rating':
      return l10n.clientTripRatingMissing;
    case 'invalid_rating':
      return l10n.clientTripRatingInvalid;
    case 'missing_client':
      return l10n.clientTripRatingClientMissing;
    default:
      return l10n.clientTripRatingError;
  }
}

class _TripRatingSection extends StatelessWidget {
  const _TripRatingSection({
    required this.trip,
    required this.ratingState,
    required this.isSubmitting,
    required this.onRatingChanged,
    required this.onFeedbackChanged,
    required this.onSubmit,
  });

  final Trip trip;
  final TripRatingState ratingState;
  final bool isSubmitting;
  final ValueChanged<int> onRatingChanged;
  final ValueChanged<String> onFeedbackChanged;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rating = trip.rating;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: rating == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.clientTripRatingTitle, style: AppTypography.title),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.clientTripRatingDescription,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s12),
                RatingStars(
                  rating: ratingState.rating,
                  onChanged: onRatingChanged,
                ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  maxLines: 4,
                  maxLength: 500,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  onChanged: onFeedbackChanged,
                  decoration: InputDecoration(
                    labelText: l10n.clientTripRatingFeedbackLabel,
                    hintText: l10n.clientTripRatingFeedbackHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                AppPrimaryButton(
                  label: l10n.clientTripRatingSubmit,
                  onPressed: isSubmitting || ratingState.rating == 0
                      ? null
                      : onSubmit,
                ),
                if (isSubmitting) ...[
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
                        l10n.clientTripRatingSubmitting,
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ],
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.clientTripRatingSummaryTitle,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s8),
                RatingStars(rating: rating.stars),
                if (rating.feedback != null &&
                    rating.feedback!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s12),
                  Text(rating.feedback!.trim(), style: AppTypography.bodySmall),
                ],
              ],
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(title, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s8),
            Text(description, style: AppTypography.body),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s16),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).authErrorRetry),
            ),
          ],
        ),
      ),
    );
  }
}
