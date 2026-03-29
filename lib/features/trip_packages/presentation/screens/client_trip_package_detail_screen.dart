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
import '../../domain/entities/trip_package_booking_request.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_availability.dart';
import '../../domain/entities/trip_package_meeting_point_mode.dart';
import '../../domain/entities/trip_package_meeting_point_status.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_cover_image.dart';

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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.clientTripPackagesTitle)),
      body: SafeArea(
        child: packageAsync.when(
          data: (package) {
            if (package == null) {
              return Center(
                child: Text(
                  l10n.clientTripPackagesLoadError,
                  style: AppTypography.body,
                ),
              );
            }

            return departuresAsync.when(
              data: (departures) {
                final selectedDeparture = _resolveSelectedDeparture(departures);
                final selectedAvailability = selectedDeparture?.availabilityAt(
                  DateTime.now(),
                );
                final selectedTotalMinor =
                    package.pricePerSeat.amountMinor * _seatCount;

                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.s24),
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
                    _PackageInfoSection(
                      title: 'Experiencia',
                      body: package.experience,
                    ),
                    _PackageInfoSection(
                      title: 'Atividades',
                      body: package.activities,
                    ),
                    _PackageInfoSection(
                      title: 'Inclui',
                      body: package.includesText,
                    ),
                    _PackageInfoSection(
                      title: 'Nao inclui',
                      body: package.excludesText,
                    ),
                    _PackageInfoSection(
                      title: 'Recomendacoes',
                      body: package.recommendationsText,
                    ),
                    _PackageInfoSection(
                      title: 'Reservas',
                      body: package.bookingAdvice,
                    ),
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
                    Text(
                      'Saidas disponiveis',
                      style: AppTypography.title,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    if (departures.isEmpty)
                      const Text(
                        'Nao existem saidas disponiveis para este pacote.',
                        style: AppTypography.bodySmall,
                      )
                    else
                      ...departures.map(
                        (departure) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.s12,
                          ),
                          child: _DepartureSelectionCard(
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
                    const SizedBox(height: AppSpacing.s12),
                    if (selectedDeparture != null &&
                        selectedAvailability ==
                            TripPackageDepartureAvailability.open) ...<Widget>[
                      _SeatSelector(
                        seatCount: _seatCount,
                        maxSeatCount: selectedDeparture.seatsRemaining,
                        onChanged: (value) {
                          setState(() {
                            _seatCount = value;
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Text(
                        'Total: ${euroCurrencyFormatter.formatMinor(selectedTotalMinor, locale: locale)}',
                        style: AppTypography.title,
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        '${selectedDeparture.seatsRemaining} lugar${selectedDeparture.seatsRemaining == 1 ? '' : 'es'} ainda disponive${selectedDeparture.seatsRemaining == 1 ? 'l' : 'is'}.',
                        style: AppTypography.caption,
                      ),
                    ] else if (selectedDeparture != null) ...<Widget>[
                      Text(
                        _unavailableCopy(selectedAvailability),
                        style: AppTypography.bodySmall,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s16),
                    AppPrimaryButton(
                      label: 'Reservar pacote',
                      onPressed:
                          _isSubmitting ||
                              selectedDeparture == null ||
                              selectedAvailability !=
                                  TripPackageDepartureAvailability.open
                          ? null
                          : () => _confirm(
                              packageId: package.id,
                              departureId: selectedDeparture.id,
                            ),
                    ),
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

  String _unavailableCopy(TripPackageDepartureAvailability? availability) {
    return switch (availability) {
      TripPackageDepartureAvailability.soldOut =>
        'Esta saida ja esgotou os lugares disponiveis.',
      TripPackageDepartureAvailability.closed =>
        'As reservas para esta saida ja fecharam.',
      _ => 'Selecione uma saida para continuar.',
    };
  }

  Future<void> _confirm({
    required String packageId,
    required String departureId,
  }) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _isSubmitting = true;
    });
    try {
      final bookingId = await ref
          .read(tripPackageRepositoryProvider)
          .confirmBooking(
            TripPackageBookingRequest(
              packageId: packageId,
              departureId: departureId,
              seatCount: _seatCount,
              idempotencyKey: _buildIdempotencyKey(
                packageId: packageId,
                departureId: departureId,
              ),
            ),
          );
      if (!mounted) {
        return;
      }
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
  }) {
    final now = DateTime.now().microsecondsSinceEpoch;
    return '$packageId-$departureId-$_seatCount-$now';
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

class _DepartureSelectionCard extends StatelessWidget {
  const _DepartureSelectionCard({
    required this.departure,
    required this.isSelected,
    required this.onTap,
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
    final formattedMeetingPoint = switch (departure.meetingPointStatus) {
      TripPackageMeetingPointStatus.pending => 'Ponto de encontro por publicar',
      TripPackageMeetingPointStatus.published =>
        departure.meetingPoint?.label ?? 'Ponto de encontro publicado',
    };

    return Material(
      color: isSelected ? AppColors.brandContainer : AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.s16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      departure.slotLabel,
                      style: AppTypography.title,
                    ),
                  ),
                  Chip(label: Text(_availabilityLabel(availability))),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(formattedDate, style: AppTypography.bodySmall),
              const SizedBox(height: AppSpacing.s4),
              Text(formattedMeetingPoint, style: AppTypography.caption),
              const SizedBox(height: AppSpacing.s8),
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
}

class _SeatSelector extends StatelessWidget {
  const _SeatSelector({
    required this.seatCount,
    required this.maxSeatCount,
    required this.onChanged,
  });

  final int seatCount;
  final int maxSeatCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text('Lugares', style: AppTypography.title),
        const Spacer(),
        IconButton(
          onPressed: seatCount <= 1 ? null : () => onChanged(seatCount - 1),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('$seatCount', style: AppTypography.title),
        IconButton(
          onPressed: seatCount >= maxSeatCount
              ? null
              : () => onChanged(seatCount + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
