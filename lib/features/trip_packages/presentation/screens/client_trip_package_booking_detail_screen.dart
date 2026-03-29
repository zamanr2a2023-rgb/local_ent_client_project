import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_status.dart';
import '../../domain/entities/trip_package_meeting_point_status.dart';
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
            final departureAsync = ref.watch(
              tripPackageDepartureProvider(booking.departureId),
            );
            return departureAsync.when(
              data: (departure) => _BookingDetailContent(
                booking: booking,
                departure: departure,
                isSubmitting: _isSubmitting,
                onCancel: booking.canSelfCancelAt(DateTime.now())
                    ? () => _cancelBooking(booking.id)
                    : null,
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _BookingDetailContent(
                booking: booking,
                departure: null,
                isSubmitting: _isSubmitting,
                onCancel: booking.canSelfCancelAt(DateTime.now())
                    ? () => _cancelBooking(booking.id)
                    : null,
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
        const SnackBar(content: Text('Reserva cancelada com sucesso.')),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao cancelar reserva do pacote.',
        name: 'ClientTripPackageBookingDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nao foi possivel cancelar a reserva.')),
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
    required this.departure,
    required this.isSubmitting,
    required this.onCancel,
  });

  final TripPackageBooking booking;
  final TripPackageDeparture? departure;
  final bool isSubmitting;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final activeMeetingPoint =
        departure?.meetingPointStatus == TripPackageMeetingPointStatus.published
        ? departure?.meetingPoint?.label
        : booking.departureSnapshot.meetingPoint?.label;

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
        Text(_bookingStatusLabel(booking.status), style: AppTypography.label),
        const SizedBox(height: AppSpacing.s16),
        _BookingInfoRow(
          label: 'Saida',
          value: DateFormat(
            'dd/MM/yyyy HH:mm',
            locale,
          ).format(booking.departureSnapshot.startsAt.toLocal()),
        ),
        _BookingInfoRow(
          label: 'Lugares',
          value: booking.seatCount.toString(),
        ),
        _BookingInfoRow(
          label: 'Preco por pessoa',
          value: euroCurrencyFormatter.formatMoney(
            booking.pricePerSeat,
            locale: locale,
          ),
        ),
        _BookingInfoRow(
          label: 'Total cobrado',
          value: euroCurrencyFormatter.formatMoney(
            booking.chargedAmount,
            locale: locale,
          ),
        ),
        if (booking.refundedAmount.amountMinor > 0)
          _BookingInfoRow(
            label: 'Total reembolsado',
            value: euroCurrencyFormatter.formatMoney(
              booking.refundedAmount,
              locale: locale,
            ),
          ),
        _BookingInfoRow(
          label: 'Ponto de encontro',
          value: activeMeetingPoint ?? 'Ainda por publicar',
        ),
        _BookingInfoRow(
          label: 'Limite para cancelamento',
          value:
              DateFormat(
                'dd/MM/yyyy HH:mm',
                locale,
              ).format(
                booking.departureSnapshot.minimumConfirmedSeatsDeadlineAt
                    .toLocal(),
              ),
        ),
        if (departure != null)
          _BookingInfoRow(
            label: 'Estado da saida',
            value: _departureStatusLabel(departure!.status),
          ),
        if (booking.cancellation != null)
          _BookingInfoRow(
            label: 'Motivo do cancelamento',
            value: booking.cancellation!.reasonCode,
          ),
        const SizedBox(height: AppSpacing.s16),
        if (onCancel != null)
          AppPrimaryButton(
            label: 'Cancelar reserva',
            onPressed: isSubmitting ? null : onCancel,
          )
        else
          const Text(
            'Esta reserva ja nao pode ser cancelada pelo cliente.',
            style: AppTypography.bodySmall,
          ),
      ],
    );
  }

  String _bookingStatusLabel(TripPackageBookingStatus status) {
    return switch (status) {
      TripPackageBookingStatus.confirmed => 'Confirmado',
      TripPackageBookingStatus.cancelled => 'Cancelado',
      TripPackageBookingStatus.completed => 'Concluido',
    };
  }

  String _departureStatusLabel(TripPackageDepartureStatus status) {
    return switch (status) {
      TripPackageDepartureStatus.scheduled => 'Agendada',
      TripPackageDepartureStatus.cancelled => 'Cancelada',
      TripPackageDepartureStatus.completed => 'Concluida',
    };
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
