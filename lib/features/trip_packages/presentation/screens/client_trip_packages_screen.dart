import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_availability.dart';
import '../../domain/entities/trip_package_departure_status.dart';
import '../../domain/entities/trip_package_slot_definition.dart';
import '../../domain/entities/trip_package_weekday.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_cover_image.dart';

class ClientTripPackagesScreen extends ConsumerWidget {
  const ClientTripPackagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final packagesAsync = ref.watch(activeTripPackagesProvider);
    final bookingsAsync = ref.watch(clientTripPackageBookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.clientTripPackagesTitle),
        actions: <Widget>[
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(activeTripPackagesProvider);
            ref.invalidate(clientTripPackageBookingsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            children: <Widget>[
              Text(
                l10n.clientTripPackagesHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.clientTripPackagesDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s24),
              Text(
                l10n.clientTripPackagesCatalogTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
              packagesAsync.when(
                data: (packages) {
                  if (packages.isEmpty) {
                    return Text(
                      l10n.clientTripPackagesEmpty,
                      style: AppTypography.bodySmall,
                    );
                  }
                  return Column(
                    children: packages
                        .map(
                          (package) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.s12,
                            ),
                            child: _TripPackageCatalogCard(package: package),
                          ),
                        )
                        .toList(growable: false),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Text(
                  l10n.clientTripPackagesLoadError,
                  style: AppTypography.bodySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              Text(
                l10n.clientTripPackagesBookingsTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
              bookingsAsync.when(
                data: (bookings) {
                  if (bookings.isEmpty) {
                    return Text(
                      l10n.clientTripPackagesBookingsEmpty,
                      style: AppTypography.bodySmall,
                    );
                  }
                  return Column(
                    children: bookings
                        .map(
                          (booking) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.s12,
                            ),
                            child: _TripPackageBookingCard(booking: booking),
                          ),
                        )
                        .toList(growable: false),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Text(
                  l10n.clientTripPackagesLoadError,
                  style: AppTypography.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripPackageCatalogCard extends ConsumerWidget {
  const _TripPackageCatalogCard({required this.package});

  final TripPackage package;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final departuresAsync = ref.watch(
      clientTripPackageDeparturesProvider(package.id),
    );
    final locale = Localizations.localeOf(context).toString();

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.clientTripPackageDetail(package.id),
          );
        },
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TripPackageCoverImage(
                imageUrl: package.photoUrl,
                height: 180,
                width: double.infinity,
                borderRadius: AppSpacing.s12,
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(package.name, style: AppTypography.title),
              const SizedBox(height: AppSpacing.s4),
              Text(
                package.destinationLabel,
                style: AppTypography.label,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                package.description,
                style: AppTypography.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: <Widget>[
                  _InfoChip(
                    label: _formatWeekdays(package.operatingWeekdays),
                  ),
                  _InfoChip(
                    label: _formatSlotSummary(package.slotDefinitions),
                  ),
                  _InfoChip(
                    label: euroCurrencyFormatter.formatMoney(
                      package.pricePerSeat,
                      locale: locale,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              departuresAsync.when(
                data: (departures) {
                  final reference = _selectReferenceDeparture(departures);
                  if (reference == null) {
                    return const Text(
                      'Sem saídas futuras disponíveis.',
                      style: AppTypography.caption,
                    );
                  }
                  final availability = reference.availabilityAt(DateTime.now());
                  return _DepartureAvailabilitySummary(
                    departure: reference,
                    availability: availability,
                  );
                },
                loading: () => const LinearProgressIndicator(minHeight: 6),
                error: (error, stackTrace) => const Text(
                  'Nao foi possivel carregar a ocupacao.',
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DepartureAvailabilitySummary extends StatelessWidget {
  const _DepartureAvailabilitySummary({
    required this.departure,
    required this.availability,
  });

  final TripPackageDeparture departure;
  final TripPackageDepartureAvailability availability;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final formattedDate = DateFormat('dd/MM HH:mm', locale).format(
      departure.startsAt.toLocal(),
    );
    final chipLabel = switch (availability) {
      TripPackageDepartureAvailability.open => 'Disponivel',
      TripPackageDepartureAvailability.soldOut => 'Esgotado',
      TripPackageDepartureAvailability.closed => 'Fechado',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Proxima saida: $formattedDate',
                style: AppTypography.bodySmall,
              ),
            ),
            Chip(label: Text(chipLabel)),
          ],
        ),
        Text(
          '${departure.seatsBooked}/${departure.seatsTotal} lugares reservados',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.s8),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.s8),
          child: LinearProgressIndicator(
            value: departure.occupancyRatio.clamp(0, 1),
            minHeight: 8,
            backgroundColor: AppColors.brandContainer,
            valueColor: AlwaysStoppedAnimation<Color>(
              availability == TripPackageDepartureAvailability.soldOut
                  ? AppColors.error
                  : AppColors.brand,
            ),
          ),
        ),
        if (departure.isSubjectToConfirmation) ...<Widget>[
          const SizedBox(height: AppSpacing.s8),
          const Text(
            'Saida sujeita a confirmacao.',
            style: AppTypography.caption,
          ),
        ],
      ],
    );
  }
}

class _TripPackageBookingCard extends StatelessWidget {
  const _TripPackageBookingCard({required this.booking});

  final TripPackageBooking booking;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final departureDate = DateFormat('dd/MM/yyyy HH:mm', locale).format(
      booking.departureSnapshot.startsAt.toLocal(),
    );

    return Card(
      child: ListTile(
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.clientTripPackageBookingDetail(booking.id),
          );
        },
        title: Text(booking.packageSnapshot.name),
        subtitle: Text(
          '$departureDate · ${_bookingStatusLabel(booking.status)} · '
          '${booking.seatCount} lugar${booking.seatCount == 1 ? '' : 'es'}',
        ),
        trailing: Text(
          euroCurrencyFormatter.formatMoney(
            booking.chargedAmount,
            locale: locale,
          ),
          style: AppTypography.label,
        ),
      ),
    );
  }

  String _bookingStatusLabel(TripPackageBookingStatus status) {
    return switch (status) {
      TripPackageBookingStatus.confirmed => 'Confirmado',
      TripPackageBookingStatus.cancelled => 'Cancelado',
      TripPackageBookingStatus.completed => 'Concluido',
    };
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.brandContainer,
        borderRadius: BorderRadius.circular(AppSpacing.s24),
      ),
      child: Text(label, style: AppTypography.caption),
    );
  }
}

TripPackageDeparture? _selectReferenceDeparture(
  List<TripPackageDeparture> departures,
) {
  final now = DateTime.now();
  final scheduled =
      departures
          .where(
            (departure) =>
                departure.status == TripPackageDepartureStatus.scheduled,
          )
          .where((departure) => departure.endsAt.isAfter(now))
          .toList(growable: false)
        ..sort((left, right) => left.startsAt.compareTo(right.startsAt));
  if (scheduled.isEmpty) {
    return null;
  }
  final open = scheduled.where(
    (departure) =>
        departure.availabilityAt(now) == TripPackageDepartureAvailability.open,
  );
  return open.isNotEmpty ? open.first : scheduled.first;
}

String _formatWeekdays(List<TripPackageWeekday> weekdays) {
  if (weekdays.isEmpty) {
    return 'Sem agenda';
  }
  final ordered = weekdays.toList(growable: false)
    ..sort((left, right) => left.isoWeekday.compareTo(right.isoWeekday));
  return ordered.map(_weekdayLabel).join(', ');
}

String _weekdayLabel(TripPackageWeekday weekday) {
  return switch (weekday) {
    TripPackageWeekday.monday => 'Seg',
    TripPackageWeekday.tuesday => 'Ter',
    TripPackageWeekday.wednesday => 'Qua',
    TripPackageWeekday.thursday => 'Qui',
    TripPackageWeekday.friday => 'Sex',
    TripPackageWeekday.saturday => 'Sab',
    TripPackageWeekday.sunday => 'Dom',
  };
}

String _formatSlotSummary(List<TripPackageSlotDefinition> slotDefinitions) {
  if (slotDefinitions.isEmpty) {
    return 'Sem horarios';
  }
  final slots = slotDefinitions
      .map(
        (slot) => _formatMinutes(slot.startMinutesLocal, slot.endMinutesLocal),
      )
      .join(' ou ');
  return slots;
}

String _formatMinutes(int startMinutes, int endMinutes) {
  final startHours = (startMinutes ~/ 60).toString().padLeft(2, '0');
  final startMins = (startMinutes % 60).toString().padLeft(2, '0');
  final endHours = (endMinutes ~/ 60).toString().padLeft(2, '0');
  final endMins = (endMinutes % 60).toString().padLeft(2, '0');
  return '$startHours:$startMins-$endHours:$endMins';
}
