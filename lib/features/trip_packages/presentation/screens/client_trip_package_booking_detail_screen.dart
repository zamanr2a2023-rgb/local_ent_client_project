import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/domain/services/europe_lisbon_time.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_cancellation.dart';
import '../formatters/trip_package_booking_labels.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_cover_image.dart';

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
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(
      tripPackageBookingProvider(widget.bookingId),
    );
    final l10n = AppLocalizations.of(context);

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
            return _BookingDetailContent(
              booking: booking,
              isSubmitting: _isSubmitting,
              onCancel: booking.canSelfCancelAt(DateTime.now().toUtc())
                  ? () => _cancelBooking(booking.id)
                  : null,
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

  Future<void> _cancelBooking(String bookingId) async {
    setState(() {
      _isSubmitting = true;
    });
    try {
      await ref.read(tripPackageRepositoryProvider).cancelBooking(bookingId);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).clientTripPackageBookingCancelSuccess,
          ),
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao cancelar booking do package.',
        name: 'ClientTripPackageBookingDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).clientTripPackageBookingCancelError,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}

class _BookingDetailContent extends StatelessWidget {
  const _BookingDetailContent({
    required this.booking,
    required this.isSubmitting,
    required this.onCancel,
  });

  final TripPackageBooking booking;
  final bool isSubmitting;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s24),
      children: <Widget>[
        TripPackageCoverImage(
          imageUrl: booking.packageSnapshot.photoUrl,
          height: 220,
          width: double.infinity,
        ),
        const SizedBox(height: AppSpacing.s16),
        Text(booking.packageSnapshot.name, style: AppTypography.headline),
        const SizedBox(height: AppSpacing.s8),
        Text(
          tripPackageBookingStatusLabel(booking.status),
          style: AppTypography.label,
        ),
        const SizedBox(height: AppSpacing.s24),
        Text(
          l10n.clientTripPackageBookingCommercialSectionTitle,
          style: AppTypography.title,
        ),
        const SizedBox(height: AppSpacing.s12),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingStatusLabel,
          value: tripPackageBookingStatusLabel(booking.status),
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingScheduleLabel,
          value: _formatLisbonDateTime(booking.scheduledAt),
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingPickupLabel,
          value: booking.pickup.address,
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingDestinationLabel,
          value: booking.destinationSnapshot.address,
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingTransportLabel,
          value: booking.transportType.name,
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingPriceLabel,
          value: euroCurrencyFormatter.formatMoney(
            booking.price,
            locale: locale,
          ),
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingTotalChargedLabel,
          value: euroCurrencyFormatter.formatMoney(
            booking.chargedAmount,
            locale: locale,
          ),
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingTotalRefundedLabel,
          value: euroCurrencyFormatter.formatMoney(
            booking.refundedAmount,
            locale: locale,
          ),
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingCancellationUntilLabel,
          value: _formatLisbonDateTime(booking.clientCancellationClosesAt),
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingTeamDecisionLabel,
          value: tripPackageApprovalDecisionLabel(booking.approval.decision),
        ),
        if (booking.approval.requestedAt != null)
          _BookingInfoRow(
            label: l10n.clientTripPackageBookingApprovalRequestLabel,
            value: _formatLisbonDateTime(booking.approval.requestedAt!),
          ),
        if (booking.approval.decidedAt != null)
          _BookingInfoRow(
            label: l10n.clientTripPackageBookingDecisionDateLabel,
            value: _formatLisbonDateTime(booking.approval.decidedAt!),
          ),
        if (booking.approval.reason?.trim().isNotEmpty ?? false)
          _BookingInfoRow(
            label: l10n.clientTripPackageBookingDecisionReasonLabel,
            value: booking.approval.reason!.trim(),
          ),
        if (booking.cancellation != null)
          _BookingInfoRow(
            label: l10n.clientTripPackageBookingCancellationReasonLabel,
            value: _cancellationLabel(booking.cancellation!),
          ),
        const SizedBox(height: AppSpacing.s24),
        Text(
          l10n.clientTripPackageBookingOperationalSectionTitle,
          style: AppTypography.title,
        ),
        const SizedBox(height: AppSpacing.s12),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingReservationLabel,
          value: booking.reservationId,
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingTripLabel,
          value: booking.tripId ?? l10n.clientTripPackageBookingTripNotCreated,
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingOperationalStateLabel,
          value: tripPackageOperationalStatusLabel(booking),
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingOpsQueueLabel,
          value: tripPackageOpsQueueBucketLabel(booking.opsQueueBucket),
        ),
        _BookingInfoRow(
          label: l10n.clientTripPackageBookingOpsIncidentLabel,
          value: tripPackageOpsIssueCodeLabel(booking.opsLastIssueCode),
        ),
        const SizedBox(height: AppSpacing.s16),
        if (onCancel != null)
          AppPrimaryButton(
            label: l10n.clientTripPackageBookingCancelAction,
            onPressed: isSubmitting ? null : onCancel,
          )
        else
          Text(
            l10n.clientTripPackageBookingCancelUnavailable,
            style: AppTypography.bodySmall,
          ),
      ],
    );
  }

  String _cancellationLabel(TripPackageCancellation cancellation) {
    return cancellation.reasonLabel?.trim().isNotEmpty ?? false
        ? cancellation.reasonLabel!
        : cancellation.reasonCode.code;
  }
}

class _BookingInfoRow extends StatelessWidget {
  const _BookingInfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: AppTypography.label),
          const SizedBox(height: AppSpacing.s4),
          Text(value, style: AppTypography.body),
        ],
      ),
    );
  }
}

String _formatLisbonDateTime(DateTime instant) {
  final projected = projectInstantToEuropeLisbon(instant);
  final day = projected.day.toString().padLeft(2, '0');
  final month = projected.month.toString().padLeft(2, '0');
  final year = projected.year.toString().padLeft(4, '0');
  final hour = projected.hour.toString().padLeft(2, '0');
  final minute = projected.minute.toString().padLeft(2, '0');
  return '$day/$month/$year $hour:$minute';
}
