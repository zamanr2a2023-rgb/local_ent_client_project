import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_availability.dart';
import '../../domain/entities/trip_package_meeting_point_status.dart';

class ClientTripPackageDepartureOptionCard extends StatelessWidget {
  const ClientTripPackageDepartureOptionCard({
    required this.departure,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final TripPackageDeparture departure;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final availability = departure.availabilityAt(DateTime.now());
    final formattedDate = DateFormat(
      'EEEE, dd/MM · HH:mm',
      locale,
    ).format(departure.startsAt.toLocal());
    final borderColor = isSelected ? AppColors.brand : AppColors.border;
    final backgroundColor = isSelected
        ? AppColors.brandContainer
        : AppColors.surface;
    final progressBackgroundColor = isSelected
        ? AppColors.surface.withValues(alpha: 0.75)
        : AppColors.brandContainer;
    final meetingPointLabel = switch (departure.meetingPointStatus) {
      TripPackageMeetingPointStatus.pending => 'Ponto de encontro por publicar',
      TripPackageMeetingPointStatus.published =>
        departure.meetingPoint?.label ?? 'Ponto de encontro publicado',
    };

    return Semantics(
      button: onTap != null,
      selected: isSelected,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        child: InkWell(
          key: ValueKey<String>(
            'client_trip_package_departure_${departure.id}',
          ),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.s16),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.s16),
              border: Border.all(color: borderColor),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              departure.slotLabel,
                              style: AppTypography.title,
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Text(formattedDate, style: AppTypography.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      _AvailabilityBadge(
                        label: _availabilityLabel(availability),
                        isSelected: isSelected,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    meetingPointLabel,
                    style: AppTypography.bodySmall.copyWith(
                      color: isSelected
                          ? AppColors.onBrandContainer
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${departure.seatsBooked}/${departure.seatsTotal} lugares reservados',
                          style: AppTypography.caption,
                        ),
                      ),
                      Text(
                        _remainingSeatsLabel(departure.seatsRemaining),
                        style: AppTypography.caption.copyWith(
                          color: isSelected
                              ? AppColors.onBrandContainer
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.s8),
                    child: LinearProgressIndicator(
                      value: departure.occupancyRatio.clamp(0, 1),
                      minHeight: 8,
                      backgroundColor: progressBackgroundColor,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        availability == TripPackageDepartureAvailability.soldOut
                            ? AppColors.error
                            : AppColors.brand,
                      ),
                    ),
                  ),
                  if (departure.isSubjectToConfirmation) ...<Widget>[
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      'Saida sujeita a confirmacao.',
                      style: AppTypography.caption.copyWith(
                        color: isSelected
                            ? AppColors.onBrandContainer
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _availabilityLabel(TripPackageDepartureAvailability availability) {
    return switch (availability) {
      TripPackageDepartureAvailability.open => 'Disponivel',
      TripPackageDepartureAvailability.soldOut => 'Esgotado',
      TripPackageDepartureAvailability.closed => 'Fechado',
    };
  }

  String _remainingSeatsLabel(int seatsRemaining) {
    final noun = seatsRemaining == 1 ? 'lugar' : 'lugares';
    return '$seatsRemaining $noun restantes';
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({
    required this.label,
    required this.isSelected,
  });

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.surface : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.s24),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(label, style: AppTypography.caption),
    );
  }
}
