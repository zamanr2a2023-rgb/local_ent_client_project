import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../providers/trip_package_providers.dart';

class ClientTripPackagesScreen extends ConsumerWidget {
  const ClientTripPackagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final packagesAsync = ref.watch(activeTripPackagesProvider);
    final bookingsAsync = ref.watch(clientTripPackageBookingsProvider);
    final locale = Localizations.localeOf(context).toString();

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
                            child: _TripPackageCard(
                              package: package,
                              priceLabel: euroCurrencyFormatter.formatMoney(
                                package.oneWayPrice,
                                locale: locale,
                              ),
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.clientTripPackageDetail(package.id),
                                );
                              },
                            ),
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
                            child: _TripPackageBookingCard(
                              booking: booking,
                              onTap: () {
                                developer.log(
                                  'A abrir booking de pacote ${booking.id}.',
                                  name: 'ClientTripPackagesScreen',
                                );
                                Navigator.of(context).pushNamed(
                                  AppRoutes.clientTripPackageBookingDetail(
                                    booking.id,
                                  ),
                                );
                              },
                            ),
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

class _TripPackageCard extends StatelessWidget {
  const _TripPackageCard({
    required this.package,
    required this.priceLabel,
    required this.onTap,
  });

  final TripPackage package;
  final String priceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.s12),
                child: Image.network(
                  package.photoUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(package.name, style: AppTypography.title),
              const SizedBox(height: AppSpacing.s4),
              Text(
                package.description,
                style: AppTypography.bodySmall,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(priceLabel, style: AppTypography.label),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripPackageBookingCard extends StatelessWidget {
  const _TripPackageBookingCard({
    required this.booking,
    required this.onTap,
  });

  final TripPackageBooking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(booking.packageSnapshot.name),
        subtitle: Text(
          '${_bookingStatusLabel(l10n, booking.status)} · '
          '${_bookingModeLabel(l10n, booking.mode)}',
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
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

  String _bookingModeLabel(
    AppLocalizations l10n,
    TripPackageBookingMode mode,
  ) {
    return mode == TripPackageBookingMode.roundTrip
        ? l10n.tripPackageBookingModeRoundTrip
        : l10n.tripPackageBookingModeOneWay;
  }
}
