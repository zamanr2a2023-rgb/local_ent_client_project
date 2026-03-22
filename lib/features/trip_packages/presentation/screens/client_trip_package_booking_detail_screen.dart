import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_leg.dart';
import '../providers/trip_package_providers.dart';

class ClientTripPackageBookingDetailScreen extends ConsumerStatefulWidget {
  const ClientTripPackageBookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  final String bookingId;

  @override
  ConsumerState<ClientTripPackageBookingDetailScreen> createState() =>
      _ClientTripPackageBookingDetailScreenState();
}

class _ClientTripPackageBookingDetailScreenState
    extends ConsumerState<ClientTripPackageBookingDetailScreen> {
  bool _isCancelling = false;

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(
      tripPackageBookingProvider(widget.bookingId),
    );
    final legsAsync = ref.watch(
      tripPackageBookingLegsProvider(widget.bookingId),
    );
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.clientTripPackageBookingDetailTitle)),
      body: SafeArea(
        child: bookingAsync.when(
          data: (booking) {
            if (booking == null) {
              return Center(
                child: Text(
                  l10n.clientTripPackagesLoadError,
                  style: AppTypography.body,
                ),
              );
            }
            return legsAsync.when(
              data: (legs) {
                final outboundLeg = legs
                    .where((leg) => leg.legType == TripPackageLegType.outbound)
                    .cast<TripPackageBookingLeg?>()
                    .firstWhere((leg) => leg != null, orElse: () => null);
                final returnLeg = legs
                    .where((leg) => leg.legType == TripPackageLegType.returnLeg)
                    .cast<TripPackageBookingLeg?>()
                    .firstWhere((leg) => leg != null, orElse: () => null);
                final canCancelFull =
                    booking.status == TripPackageBookingStatus.confirmed &&
                    outboundLeg?.status == TripPackageLegStatus.reserved;
                final canCancelReturn =
                    booking.mode == TripPackageBookingMode.roundTrip &&
                    booking.status == TripPackageBookingStatus.partiallyUsed &&
                    returnLeg?.status == TripPackageLegStatus.reserved &&
                    outboundLeg?.status == TripPackageLegStatus.completed;

                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.s24),
                  children: <Widget>[
                    Text(
                      booking.packageSnapshot.name,
                      style: AppTypography.headline,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      _bookingStatusLabel(l10n, booking.status),
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      '${l10n.clientTripPackageSelectedPriceLabel}: '
                      '${euroCurrencyFormatter.formatMoney(booking.chargedAmount, locale: locale)}',
                      style: AppTypography.body,
                    ),
                    if (booking.refundedAmount.amountMinor > 0) ...<Widget>[
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        '${l10n.clientTripPackageRefundedLabel}: '
                        '${euroCurrencyFormatter.formatMoney(booking.refundedAmount, locale: locale)}',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s16),
                    ...legs.map(
                      (leg) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                        child: _TripPackageLegCard(
                          leg: leg,
                          statusLabel: _legStatusLabel(l10n, leg.status),
                          onViewTrip: leg.tripId == null
                              ? null
                              : () {
                                  Navigator.of(context).pushNamed(
                                    AppRoutes.clientTripDetail(leg.tripId!),
                                  );
                                },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    if (canCancelFull)
                      AppPrimaryButton(
                        label: l10n.clientTripPackageCancelBookingAction,
                        onPressed: _isCancelling ? null : _cancelFull,
                      ),
                    if (canCancelReturn) ...<Widget>[
                      const SizedBox(height: AppSpacing.s12),
                      OutlinedButton(
                        onPressed: _isCancelling ? null : _cancelReturn,
                        child: Text(l10n.clientTripPackageCancelReturnAction),
                      ),
                    ],
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Text(
                  l10n.clientTripPackagesLoadError,
                  style: AppTypography.body,
                ),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Text(
              l10n.clientTripPackagesLoadError,
              style: AppTypography.body,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _cancelFull() async {
    await _runCancellation(
      action: () => ref
          .read(tripPackageRepositoryProvider)
          .cancelBooking(
            widget.bookingId,
          ),
    );
  }

  Future<void> _cancelReturn() async {
    await _runCancellation(
      action: () => ref
          .read(tripPackageRepositoryProvider)
          .cancelReturnLeg(
            widget.bookingId,
          ),
    );
  }

  Future<void> _runCancellation({
    required Future<void> Function() action,
  }) async {
    setState(() {
      _isCancelling = true;
    });
    try {
      await action();
      ref.invalidate(tripPackageBookingProvider(widget.bookingId));
      ref.invalidate(tripPackageBookingLegsProvider(widget.bookingId));
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveSuccessLabel)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao cancelar booking de pacote.',
        name: 'ClientTripPackageBookingDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveErrorLabel)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCancelling = false;
        });
      }
    }
  }

  String _bookingStatusLabel(
    AppLocalizations l10n,
    TripPackageBookingStatus status,
  ) {
    switch (status) {
      case TripPackageBookingStatus.confirmed:
        return l10n.tripPackageBookingStatusConfirmed;
      case TripPackageBookingStatus.partiallyUsed:
        return l10n.tripPackageBookingStatusPartiallyUsed;
      case TripPackageBookingStatus.partiallyCancelled:
        return l10n.tripPackageBookingStatusPartiallyCancelled;
      case TripPackageBookingStatus.completed:
        return l10n.tripPackageBookingStatusCompleted;
      case TripPackageBookingStatus.cancelled:
        return l10n.tripPackageBookingStatusCancelled;
      case TripPackageBookingStatus.opsException:
        return l10n.tripPackageBookingStatusOpsException;
    }
  }

  String _legStatusLabel(AppLocalizations l10n, TripPackageLegStatus status) {
    switch (status) {
      case TripPackageLegStatus.reserved:
        return l10n.tripPackageLegStatusReserved;
      case TripPackageLegStatus.activating:
        return l10n.tripPackageLegStatusActivating;
      case TripPackageLegStatus.tripCreated:
        return l10n.tripPackageLegStatusTripCreated;
      case TripPackageLegStatus.cancelled:
        return l10n.tripPackageLegStatusCancelled;
      case TripPackageLegStatus.completed:
        return l10n.tripPackageLegStatusCompleted;
      case TripPackageLegStatus.opsException:
        return l10n.tripPackageLegStatusOpsException;
    }
  }
}

class _TripPackageLegCard extends StatelessWidget {
  const _TripPackageLegCard({
    required this.leg,
    required this.statusLabel,
    required this.onViewTrip,
  });

  final TripPackageBookingLeg leg;
  final String statusLabel;
  final VoidCallback? onViewTrip;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    leg.legType == TripPackageLegType.returnLeg
                        ? l10n.clientTripPackageReturnTimeLabel
                        : l10n.clientTripPackageOutboundTimeLabel,
                    style: AppTypography.title,
                  ),
                ),
                Chip(label: Text(statusLabel)),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              DateFormat('dd/MM/yyyy HH:mm', locale).format(leg.pickupAt),
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(leg.pickup.address, style: AppTypography.bodySmall),
            const SizedBox(height: AppSpacing.s4),
            Text(leg.dropoff.address, style: AppTypography.bodySmall),
            if (onViewTrip != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s12),
              OutlinedButton(
                onPressed: onViewTrip,
                child: Text(l10n.clientTripPackageViewTripAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
