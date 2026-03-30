import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package_booking_request.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_availability.dart';
import '../../domain/entities/trip_package_meeting_point_mode.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/client_trip_package_booking_bar.dart';
import '../widgets/client_trip_package_departure_option_card.dart';
import '../widgets/trip_package_cover_image.dart';
import '../widgets/trip_package_info_tag.dart';

class ClientTripPackageDetailScreen extends ConsumerStatefulWidget {
  const ClientTripPackageDetailScreen({super.key, required this.packageId});

  final String packageId;

  @override
  ConsumerState<ClientTripPackageDetailScreen> createState() =>
      _ClientTripPackageDetailScreenState();
}

class _ClientTripPackageDetailScreenState
    extends ConsumerState<ClientTripPackageDetailScreen> {
  String? _selectedDepartureId;
  int _seatCount = 1;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final packageAsync = ref.watch(tripPackageProvider(widget.packageId));
    final departuresAsync = ref.watch(
      clientTripPackageDeparturesProvider(widget.packageId),
    );
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return packageAsync.when(
      data: (package) {
        if (package == null) {
          return _buildScaffold(
            l10n: l10n,
            body: Center(
              child: Text(
                l10n.clientTripPackagesLoadError,
                style: AppTypography.body,
              ),
            ),
          );
        }

        return departuresAsync.when(
          data: (departures) {
            final sortedDepartures = _sortDepartures(departures);
            final selectedDeparture = _resolveSelectedDeparture(
              sortedDepartures,
            );
            final selectedAvailability = selectedDeparture?.availabilityAt(
              DateTime.now(),
            );
            final selectedSeatCount = _selectedSeatCount(selectedDeparture);
            final selectedTotalMinor =
                package.pricePerSeat.amountMinor * selectedSeatCount;
            final openDeparturesCount = sortedDepartures
                .where(
                  (departure) =>
                      departure.availabilityAt(DateTime.now()) ==
                      TripPackageDepartureAvailability.open,
                )
                .length;

            return _buildScaffold(
              l10n: l10n,
              body: SafeArea(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s24,
                    AppSpacing.s24,
                    AppSpacing.s24,
                    sortedDepartures.isEmpty ? AppSpacing.s24 : 220,
                  ),
                  children: <Widget>[
                    TripPackageCoverImage(
                      imageUrl: package.photoUrl,
                      height: 220,
                      width: double.infinity,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(package.name, style: AppTypography.headline),
                    const SizedBox(height: AppSpacing.s8),
                    Text(package.destinationLabel, style: AppTypography.label),
                    const SizedBox(height: AppSpacing.s8),
                    Text(package.description, style: AppTypography.body),
                    const SizedBox(height: AppSpacing.s16),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: <Widget>[
                        TripPackageInfoTag(
                          label: euroCurrencyFormatter.formatMoney(
                            package.pricePerSeat,
                            locale: locale,
                          ),
                        ),
                        TripPackageInfoTag(
                          label:
                              '$openDeparturesCount ${openDeparturesCount == 1 ? 'saida aberta' : 'saidas abertas'}',
                        ),
                        TripPackageInfoTag(
                          label:
                              package.meetingPointMode ==
                                  TripPackageMeetingPointMode.fixed
                              ? 'Ponto de encontro fixo'
                              : 'Ponto apos reserva',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _PackageInfoSection(
                      title: 'Ponto de encontro',
                      body:
                          package.meetingPointMode ==
                              TripPackageMeetingPointMode.fixed
                          ? package.fixedMeetingPoint?.label ??
                                'Definido pelo gestor.'
                          : 'Definido apos a reserva.',
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text('Escolha a saida', style: AppTypography.title),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      'Selecione um horario para ver o total e confirmar a reserva sem perder o botao de acao.',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    if (sortedDepartures.isEmpty)
                      const Text(
                        'Nao existem saidas disponiveis para este pacote.',
                        style: AppTypography.bodySmall,
                      )
                    else
                      ...sortedDepartures.map(
                        (departure) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.s12,
                          ),
                          child: ClientTripPackageDepartureOptionCard(
                            departure: departure,
                            isSelected: selectedDeparture?.id == departure.id,
                            onTap: _isSubmitting
                                ? null
                                : () {
                                    setState(() {
                                      _selectedDepartureId = departure.id;
                                      _seatCount = 1;
                                    });
                                  },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              bottomNavigationBar:
                  selectedDeparture == null || selectedAvailability == null
                  ? null
                  : ClientTripPackageBookingBar(
                      departure: selectedDeparture,
                      availability: selectedAvailability,
                      seatCount: selectedSeatCount,
                      maxSeatCount: selectedDeparture.seatsRemaining,
                      totalMinor: selectedTotalMinor,
                      isSubmitting: _isSubmitting,
                      onSeatCountChanged: (value) {
                        setState(() {
                          _seatCount = value;
                        });
                      },
                      onConfirm:
                          selectedAvailability ==
                              TripPackageDepartureAvailability.open
                          ? () => _confirm(
                              packageId: package.id,
                              departureId: selectedDeparture.id,
                              seatCount: selectedSeatCount,
                            )
                          : null,
                    ),
            );
          },
          loading: () => _buildScaffold(
            l10n: l10n,
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => _buildScaffold(
            l10n: l10n,
            body: Center(
              child: Text(
                l10n.clientTripPackagesLoadError,
                style: AppTypography.body,
              ),
            ),
          ),
        );
      },
      loading: () => _buildScaffold(
        l10n: l10n,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => _buildScaffold(
        l10n: l10n,
        body: Center(
          child: Text(
            l10n.clientTripPackagesLoadError,
            style: AppTypography.body,
          ),
        ),
      ),
    );
  }

  Scaffold _buildScaffold({
    required AppLocalizations l10n,
    required Widget body,
    Widget? bottomNavigationBar,
  }) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.clientTripPackagesTitle)),
      body: body,
      bottomNavigationBar: bottomNavigationBar,
    );
  }

  List<TripPackageDeparture> _sortDepartures(
    List<TripPackageDeparture> departures,
  ) {
    final sortedDepartures = List<TripPackageDeparture>.of(departures);
    sortedDepartures.sort(
      (first, second) => first.startsAt.compareTo(second.startsAt),
    );
    return sortedDepartures;
  }

  TripPackageDeparture? _resolveSelectedDeparture(
    List<TripPackageDeparture> departures,
  ) {
    if (departures.isEmpty) {
      return null;
    }
    final selected = departures.where(
      (departure) => departure.id == _selectedDepartureId,
    );
    if (selected.isNotEmpty) {
      return selected.first;
    }
    final open = departures.where(
      (departure) =>
          departure.availabilityAt(DateTime.now()) ==
          TripPackageDepartureAvailability.open,
    );
    return open.isNotEmpty ? open.first : departures.first;
  }

  Future<void> _confirm({
    required String packageId,
    required String departureId,
    required int seatCount,
  }) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _isSubmitting = true;
    });
    try {
      developer.log(
        'A confirmar a reserva do pacote $packageId para a saida $departureId com $seatCount lugares.',
        name: 'ClientTripPackageDetailScreen',
      );
      final bookingId = await ref
          .read(tripPackageRepositoryProvider)
          .confirmBooking(
            TripPackageBookingRequest(
              packageId: packageId,
              departureId: departureId,
              seatCount: seatCount,
              idempotencyKey: _buildIdempotencyKey(
                packageId: packageId,
                departureId: departureId,
                seatCount: seatCount,
              ),
            ),
          );
      if (!mounted) {
        return;
      }
      developer.log(
        'Reserva do pacote confirmada com o booking $bookingId.',
        name: 'ClientTripPackageDetailScreen',
      );
      await Navigator.of(context).pushReplacementNamed(
        AppRoutes.clientTripPackageBookingDetail(bookingId),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao confirmar a reserva do pacote.',
        name: 'ClientTripPackageDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.clientTripPackageConfirmError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String _buildIdempotencyKey({
    required String packageId,
    required String departureId,
    required int seatCount,
  }) {
    final now = DateTime.now().microsecondsSinceEpoch;
    return '$packageId-$departureId-$seatCount-$now';
  }

  int _selectedSeatCount(TripPackageDeparture? departure) {
    if (departure == null) {
      return _seatCount;
    }
    final maximumSeatCount = departure.seatsRemaining < 1
        ? 1
        : departure.seatsRemaining;
    return _seatCount.clamp(1, maximumSeatCount);
  }
}

class _PackageInfoSection extends StatelessWidget {
  const _PackageInfoSection({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    if (body.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: AppTypography.label),
          const SizedBox(height: AppSpacing.s4),
          Text(body, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}
