import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_availability.dart';

class ClientTripPackageBookingBar extends StatelessWidget {
  const ClientTripPackageBookingBar({
    required this.departure,
    required this.availability,
    required this.seatCount,
    required this.maxSeatCount,
    required this.totalMinor,
    required this.isSubmitting,
    required this.onSeatCountChanged,
    required this.onConfirm,
    super.key,
  });

  final TripPackageDeparture departure;
  final TripPackageDepartureAvailability availability;
  final int seatCount;
  final int maxSeatCount;
  final int totalMinor;
  final bool isSubmitting;
  final ValueChanged<int> onSeatCountChanged;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final isOpen = availability == TripPackageDepartureAvailability.open;
    final formattedSchedule = DateFormat(
      'EEEE, dd/MM · HH:mm',
      locale,
    ).format(departure.startsAt.toLocal());

    return Container(
      key: const Key('client_trip_package_booking_bar'),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.s24),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s24,
            AppSpacing.s16,
            AppSpacing.s24,
            AppSpacing.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Reserva', style: AppTypography.label),
              const SizedBox(height: AppSpacing.s4),
              Text(
                '${departure.slotLabel} · $formattedSchedule',
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Lugares', style: AppTypography.label),
                        const SizedBox(height: AppSpacing.s8),
                        _SeatStepper(
                          seatCount: seatCount,
                          maxSeatCount: maxSeatCount,
                          isEnabled: isOpen && !isSubmitting,
                          onChanged: onSeatCountChanged,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text('Total', style: AppTypography.label),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        euroCurrencyFormatter.formatMinor(
                          totalMinor,
                          locale: locale,
                        ),
                        style: AppTypography.title,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                _supportingCopy(),
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                key: const Key('client_trip_package_booking_button'),
                label: _buttonLabel(),
                onPressed: isOpen && !isSubmitting ? onConfirm : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buttonLabel() {
    final noun = seatCount == 1 ? 'lugar' : 'lugares';
    return 'Reservar $seatCount $noun';
  }

  String _supportingCopy() {
    return switch (availability) {
      TripPackageDepartureAvailability.open => _remainingSeatsCopy(),
      TripPackageDepartureAvailability.soldOut =>
        'Esta saida ja esgotou os lugares disponiveis.',
      TripPackageDepartureAvailability.closed =>
        'As reservas para esta saida ja fecharam.',
    };
  }

  String _remainingSeatsCopy() {
    final noun = departure.seatsRemaining == 1 ? 'lugar' : 'lugares';
    final adjective = departure.seatsRemaining == 1 ? 'restante' : 'restantes';
    return '${departure.seatsRemaining} $noun $adjective nesta saida.';
  }
}

class _SeatStepper extends StatelessWidget {
  const _SeatStepper({
    required this.seatCount,
    required this.maxSeatCount,
    required this.isEnabled,
    required this.onChanged,
  });

  final int seatCount;
  final int maxSeatCount;
  final bool isEnabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s6,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.s24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            onPressed: !isEnabled || seatCount <= 1
                ? null
                : () => onChanged(seatCount - 1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$seatCount', style: AppTypography.title),
          IconButton(
            onPressed: !isEnabled || seatCount >= maxSeatCount
                ? null
                : () => onChanged(seatCount + 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
