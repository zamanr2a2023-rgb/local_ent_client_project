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
import '../../../trips/domain/entities/trip_location.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_request.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_location_picker_sheet.dart';

class ClientTripPackageDetailScreen extends ConsumerStatefulWidget {
  const ClientTripPackageDetailScreen({super.key, required this.packageId});

  final String packageId;

  @override
  ConsumerState<ClientTripPackageDetailScreen> createState() =>
      _ClientTripPackageDetailScreenState();
}

class _ClientTripPackageDetailScreenState
    extends ConsumerState<ClientTripPackageDetailScreen> {
  TripPackageBookingMode _mode = TripPackageBookingMode.oneWay;
  TripLocation? _pickup;
  DateTime? _outboundPickupAt;
  DateTime? _returnPickupAt;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final packageAsync = ref.watch(tripPackageProvider(widget.packageId));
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
            final selectedPrice = _mode == TripPackageBookingMode.roundTrip
                ? package.roundTripPrice
                : package.oneWayPrice;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.s24),
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.s16),
                  child: Image.network(
                    package.photoUrl,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(package.name, style: AppTypography.headline),
                const SizedBox(height: AppSpacing.s8),
                Text(package.description, style: AppTypography.body),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  package.destination.address,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s16),
                _PackagePriceSummary(
                  oneWayLabel: euroCurrencyFormatter.formatMoney(
                    package.oneWayPrice,
                    locale: locale,
                  ),
                  roundTripLabel: euroCurrencyFormatter.formatMoney(
                    package.roundTripPrice,
                    locale: locale,
                  ),
                ),
                const SizedBox(height: AppSpacing.s24),
                Text(
                  l10n.clientTripPackageBookingSectionTitle,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s12),
                SegmentedButton<TripPackageBookingMode>(
                  segments: <ButtonSegment<TripPackageBookingMode>>[
                    ButtonSegment<TripPackageBookingMode>(
                      value: TripPackageBookingMode.oneWay,
                      label: Text(l10n.tripPackageBookingModeOneWay),
                    ),
                    ButtonSegment<TripPackageBookingMode>(
                      value: TripPackageBookingMode.roundTrip,
                      label: Text(l10n.tripPackageBookingModeRoundTrip),
                    ),
                  ],
                  selected: <TripPackageBookingMode>{_mode},
                  onSelectionChanged: _isSubmitting
                      ? null
                      : (selection) {
                          setState(() {
                            _mode = selection.first;
                            if (_mode == TripPackageBookingMode.oneWay) {
                              _returnPickupAt = null;
                            }
                          });
                        },
                ),
                const SizedBox(height: AppSpacing.s12),
                _SelectionTile(
                  label: l10n.clientTripPackagePickupLocationLabel,
                  value:
                      _pickup?.address ??
                      l10n.clientTripPackagePickupLocationPlaceholder,
                  onTap: _isSubmitting ? null : _pickPickup,
                ),
                const SizedBox(height: AppSpacing.s12),
                _SelectionTile(
                  label: l10n.clientTripPackageOutboundTimeLabel,
                  value: _outboundPickupAt == null
                      ? l10n.clientTripPackageTimePlaceholder
                      : DateFormat('dd/MM/yyyy HH:mm', locale).format(
                          _outboundPickupAt!,
                        ),
                  onTap: _isSubmitting
                      ? null
                      : () => _pickDateTime(isReturn: false),
                ),
                if (_mode == TripPackageBookingMode.roundTrip) ...<Widget>[
                  const SizedBox(height: AppSpacing.s12),
                  _SelectionTile(
                    label: l10n.clientTripPackageReturnTimeLabel,
                    value: _returnPickupAt == null
                        ? l10n.clientTripPackageTimePlaceholder
                        : DateFormat('dd/MM/yyyy HH:mm', locale).format(
                            _returnPickupAt!,
                          ),
                    onTap: _isSubmitting
                        ? null
                        : () => _pickDateTime(isReturn: true),
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                Text(
                  '${l10n.clientTripPackageSelectedPriceLabel}: '
                  '${euroCurrencyFormatter.formatMoney(selectedPrice, locale: locale)}',
                  style: AppTypography.label,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(package.checkoutCopy, style: AppTypography.caption),
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: l10n.clientTripPackageConfirmAction,
                  onPressed: _isSubmitting ? null : () => _confirm(package.id),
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
        ),
      ),
    );
  }

  Future<void> _pickPickup() async {
    final result = await showModalBottomSheet<TripLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => TripPackageLocationPickerSheet(
        title: AppLocalizations.of(
          context,
        ).clientTripPackagePickupLocationLabel,
        searchLabel: AppLocalizations.of(
          context,
        ).clientTripPackagePickupLocationLabel,
        searchHint: AppLocalizations.of(context).clientTripLocationSearchHint,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _pickup = result;
    });
  }

  Future<void> _pickDateTime({required bool isReturn}) async {
    final now = DateTime.now();
    final initialDate = (isReturn ? _returnPickupAt : _outboundPickupAt) ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (time == null || !mounted) {
      return;
    }
    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isReturn) {
        _returnPickupAt = dateTime;
      } else {
        _outboundPickupAt = dateTime;
        if (_returnPickupAt != null && !_returnPickupAt!.isAfter(dateTime)) {
          _returnPickupAt = null;
        }
      }
    });
  }

  Future<void> _confirm(String packageId) async {
    final l10n = AppLocalizations.of(context);
    if (_pickup == null || _outboundPickupAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.clientTripPackageValidationError)),
      );
      return;
    }
    if (_mode == TripPackageBookingMode.roundTrip && _returnPickupAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.clientTripPackageValidationError)),
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
    });
    try {
      final bookingId = await ref
          .read(tripPackageRepositoryProvider)
          .confirmBooking(
            TripPackageBookingRequest(
              packageId: packageId,
              pickup: _pickup!,
              outboundPickupAt: _outboundPickupAt!,
              mode: _mode,
              returnPickupAt: _returnPickupAt,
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
        'Falha ao confirmar booking de pacote.',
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
}

class _PackagePriceSummary extends StatelessWidget {
  const _PackagePriceSummary({
    required this.oneWayLabel,
    required this.roundTripLabel,
  });

  final String oneWayLabel;
  final String roundTripLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${l10n.tripPackageBookingModeOneWay}: $oneWayLabel',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              '${l10n.tripPackageBookingModeRoundTrip}: $roundTripLabel',
              style: AppTypography.body,
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectionTile extends StatelessWidget {
  const _SelectionTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.s12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                value,
                style: AppTypography.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            const Icon(Icons.edit_calendar_outlined, color: AppColors.icon),
          ],
        ),
      ),
    );
  }
}
