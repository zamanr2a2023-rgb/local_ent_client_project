import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/domain/services/europe_lisbon_time.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../formatters/trip_package_booking_labels.dart';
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
                l10n.clientTripPackagesPurchaseDescription,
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

class _TripPackageCatalogCard extends StatelessWidget {
  const _TripPackageCatalogCard({required this.package});

  final TripPackage package;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);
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
              Text(package.destination.address, style: AppTypography.label),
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
                  Chip(
                    label: Text(
                      euroCurrencyFormatter.formatMoney(
                        package.price,
                        locale: locale,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(l10n.clientTripPackagesFlexChip),
                  ),
                  Chip(
                    label: Text(
                      l10n.clientTripPackageTransportOptionsCount(
                        package.allowedTransportTypes.length,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripPackageBookingCard extends StatelessWidget {
  const _TripPackageBookingCard({required this.booking});

  final TripPackageBooking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.s16),
        title: Text(booking.packageSnapshot.name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(_formatLisbonDateTime(booking.scheduledAt)),
              const SizedBox(height: AppSpacing.s4),
              Text(booking.pickup.address),
              const SizedBox(height: AppSpacing.s4),
              Text(
                l10n.clientTripPackageCommercialStatusLabel(
                  _bookingStatusLabel(booking.status),
                ),
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.clientTripPackageBookingDetail(booking.id),
          );
        },
      ),
    );
  }

  String _bookingStatusLabel(TripPackageBookingStatus status) {
    return tripPackageBookingStatusLabel(status);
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
