import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/domain/services/europe_lisbon_time.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking_request.dart';
import '../../domain/entities/trip_package_transport_snapshot.dart';
import '../../domain/exceptions/trip_package_booking_exceptions.dart';
import '../providers/trip_package_providers.dart';
import '../widgets/trip_package_cover_image.dart';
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
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedTransportTypeId;
  bool _isSubmitting = false;
  DateTime? _scheduledAt;
  Object? _scheduledAtError;

  @override
  Widget build(BuildContext context) {
    final packageAsync = ref.watch(tripPackageProvider(widget.packageId));
    final l10n = AppLocalizations.of(context);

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
        _selectedTransportTypeId ??= package.allowedTransportTypes.first.id;
        _rebuildScheduledAt();
        final selectedTransportType = _resolveSelectedTransportType(package);
        final adjustedTotal = _resolveAdjustedPackageTotal(
          package: package,
          transportType: selectedTransportType,
        );
        final priceAdjustmentMinor =
            adjustedTotal.amountMinor - package.price.amountMinor;
        return _buildScaffold(
          l10n: l10n,
          body: SafeArea(
            child: ListView(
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
                Text(package.destination.address, style: AppTypography.label),
                const SizedBox(height: AppSpacing.s8),
                Text(package.description, style: AppTypography.body),
                const SizedBox(height: AppSpacing.s16),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: <Widget>[
                    Chip(
                      label: Text(
                        euroCurrencyFormatter.formatMoney(
                          package.price,
                          locale: Localizations.localeOf(context).toString(),
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(l10n.clientTripPackageFixedDestinationChip),
                    ),
                    Chip(label: Text(l10n.clientTripPackageNoMinSeatsChip)),
                  ],
                ),
                const SizedBox(height: AppSpacing.s24),
                Text(
                  l10n.clientTripPackageBuySectionTitle,
                  style: AppTypography.title,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.clientTripPackagePurchaseDescription,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s16),
                _PurchaseFieldTile(
                  label: l10n.clientTripPackagePickupLabel,
                  value: _pickup?.address,
                  hint: l10n.clientTripPackageSelectPickupHint,
                  onTap: _isSubmitting ? null : _pickPickup,
                ),
                const SizedBox(height: AppSpacing.s12),
                _PurchaseFieldTile(
                  label: l10n.clientTripPackageDateLabel,
                  value: _selectedDate == null
                      ? null
                      : _formatDateOnly(_selectedDate!),
                  hint: l10n.clientTripPackageSelectDateHint,
                  onTap: _isSubmitting ? null : _pickDate,
                ),
                const SizedBox(height: AppSpacing.s12),
                _PurchaseFieldTile(
                  label: l10n.clientTripPackageTimeLabel,
                  value: _selectedTime?.format(context),
                  hint: l10n.clientTripPackageSelectTimeHint,
                  onTap: _isSubmitting ? null : _pickTime,
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  l10n.clientTripPackageTransportLabel,
                  style: AppTypography.label,
                ),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: package.allowedTransportTypes
                      .map(
                        (transportType) => ChoiceChip(
                          label: Text(transportType.name),
                          selected:
                              _selectedTransportTypeId == transportType.id,
                          onSelected: _isSubmitting
                              ? null
                              : (selected) {
                                  if (!selected) {
                                    return;
                                  }
                                  setState(() {
                                    _selectedTransportTypeId = transportType.id;
                                  });
                                },
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.s16),
                if (_scheduledAtError != null)
                  Text(
                    l10n.clientTripPackageScheduleTimezoneError,
                    style: AppTypography.bodySmall,
                  )
                else if (_scheduledAt != null) ...<Widget>[
                  _PurchaseSummaryRow(
                    label: l10n.clientTripPackagePortugalScheduleLabel,
                    value: _formatLisbonDateTime(_scheduledAt!),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  _PurchaseSummaryRow(
                    label: l10n.clientTripPackageBasePriceLabel,
                    value: euroCurrencyFormatter.formatMoney(
                      package.price,
                      locale: Localizations.localeOf(context).toString(),
                    ),
                  ),
                  if (selectedTransportType != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.s8),
                    _PurchaseSummaryRow(
                      label: l10n.clientTripPackageTransportLabel,
                      value:
                          '${selectedTransportType.name} · '
                          '${_formatPackageMultiplier(selectedTransportType)}',
                    ),
                  ],
                  if (priceAdjustmentMinor != 0) ...<Widget>[
                    const SizedBox(height: AppSpacing.s8),
                    _PurchaseSummaryRow(
                      label: l10n.clientTripPackageAdjustmentLabel,
                      value: _formatAdjustmentAmount(priceAdjustmentMinor),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s8),
                  _PurchaseSummaryRow(
                    label: l10n.clientTripPackageTotalChargeLabel,
                    value: euroCurrencyFormatter.formatMoney(
                      adjustedTotal,
                      locale: Localizations.localeOf(context).toString(),
                    ),
                  ),
                  if (_showLateCancellationWarning(_scheduledAt!)) ...<Widget>[
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      l10n.clientTripPackageLateCancellationWarning,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ],
                const SizedBox(height: AppSpacing.s16),
                _CopyBox(
                  title: l10n.clientTripPackageAboutTransportTitle,
                  body: l10n.clientTripPackageAboutTransportBody,
                ),
                const SizedBox(height: AppSpacing.s12),
                _CopyBox(
                  title: l10n.clientTripPackageCancellationTitle,
                  body: l10n.clientTripPackageCancellationBody,
                ),
                const SizedBox(height: AppSpacing.s24),
                FilledButton(
                  onPressed: _isSubmitting ? null : () => _confirm(package),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.clientTripPackageConfirmPurchaseAction),
                ),
              ],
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

  TripLocation? get _pickup => _selectedPickup;
  TripLocation? _selectedPickup;

  Scaffold _buildScaffold({
    required AppLocalizations l10n,
    required Widget body,
  }) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.clientTripPackagesTitle)),
      body: body,
    );
  }

  Future<void> _pickPickup() async {
    final l10n = AppLocalizations.of(context);
    final pickup = await showModalBottomSheet<TripLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => TripPackageLocationPickerSheet(
        title: l10n.clientTripPackageSelectPickupTitle,
        searchLabel: l10n.clientTripPackagePickupLabel,
        searchHint: l10n.clientTripPackageSelectPickupHint,
      ),
    );
    if (pickup == null || !mounted) {
      return;
    }
    setState(() {
      _selectedPickup = pickup;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initialDate = _selectedDate ?? now;
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      initialDate: initialDate,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) {
      return;
    }
    setState(() {
      _selectedDate = date;
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (time == null || !mounted) {
      return;
    }
    setState(() {
      _selectedTime = time;
    });
  }

  Future<void> _confirm(TripPackage package) async {
    final l10n = AppLocalizations.of(context);
    final pickup = _pickup;
    final scheduledAt = _scheduledAt;
    if (pickup == null) {
      _showMessage(l10n.clientTripPackagePickupRequiredError);
      return;
    }
    if (scheduledAt == null || _scheduledAtError != null) {
      _showMessage(l10n.clientTripPackageScheduleRequiredError);
      return;
    }
    final transportType = package.allowedTransportTypes.firstWhere(
      (item) => item.id == _selectedTransportTypeId,
      orElse: () => package.allowedTransportTypes.first,
    );
    setState(() {
      _isSubmitting = true;
    });
    try {
      developer.log(
        'A confirmar compra do package ${package.id} para ${scheduledAt.toUtc().toIso8601String()}.',
        name: 'ClientTripPackageDetailScreen',
      );
      final bookingId = await ref
          .read(tripPackageRepositoryProvider)
          .confirmBooking(
            TripPackageBookingRequest(
              packageId: package.id,
              pickup: pickup,
              scheduledAt: scheduledAt,
              transportType: transportType,
              idempotencyKey: _buildIdempotencyKey(
                packageId: package.id,
                scheduledAt: scheduledAt,
                transportType: transportType,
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
        'Falha ao confirmar compra do package.',
        name: 'ClientTripPackageDetailScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      final message = switch (error) {
        TripPackageBookingLateAvailabilityException(:final message) => message,
        TripPackageBookingSubmissionException(:final message) => message,
        _ => l10n.clientTripPackageConfirmError,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  TripPackageTransportSnapshot? _resolveSelectedTransportType(
    TripPackage package,
  ) {
    final selectedId = _selectedTransportTypeId;
    if (selectedId == null) {
      return null;
    }
    for (final transportType in package.allowedTransportTypes) {
      if (transportType.id == selectedId) {
        return transportType;
      }
    }
    return null;
  }

  Money _resolveAdjustedPackageTotal({
    required TripPackage package,
    required TripPackageTransportSnapshot? transportType,
  }) {
    final basisPoints =
        transportType?.packagePriceMultiplierBasisPoints ?? 10000;
    final amountMinor = _roundHalfUp(
      numerator:
          BigInt.from(package.price.amountMinor) * BigInt.from(basisPoints),
      denominator: BigInt.from(10000),
    ).toInt();
    return Money(amountMinor: amountMinor, currency: package.price.currency);
  }

  String _formatPackageMultiplier(TripPackageTransportSnapshot transportType) {
    return '${(transportType.packagePriceMultiplierBasisPoints / 10000).toStringAsFixed(2)}x';
  }

  String _formatAdjustmentAmount(int amountMinor) {
    final absoluteMoney = Money(
      amountMinor: amountMinor.abs(),
      currency: CurrencyCode.eur,
    );
    final formatted = euroCurrencyFormatter.formatMoney(
      absoluteMoney,
      locale: Localizations.localeOf(context).toString(),
    );
    return amountMinor >= 0 ? '+$formatted' : '-$formatted';
  }

  BigInt _roundHalfUp({
    required BigInt numerator,
    required BigInt denominator,
  }) {
    final quotient = numerator ~/ denominator;
    final remainder = numerator % denominator;
    if (remainder == BigInt.zero) {
      return quotient;
    }
    return remainder * BigInt.from(2) >= denominator
        ? quotient + BigInt.one
        : quotient;
  }

  void _rebuildScheduledAt() {
    _scheduledAtError = null;
    _scheduledAt = null;
    final selectedDate = _selectedDate;
    final selectedTime = _selectedTime;
    if (selectedDate == null || selectedTime == null) {
      return;
    }
    try {
      _scheduledAt = europeLisbonLocalDateTimeToInstant(
        year: selectedDate.year,
        month: selectedDate.month,
        day: selectedDate.day,
        hour: selectedTime.hour,
        minute: selectedTime.minute,
      );
    } catch (error) {
      _scheduledAtError = error;
    }
  }

  bool _showLateCancellationWarning(DateTime scheduledAt) {
    final minutesUntilTrip = scheduledAt
        .difference(DateTime.now().toUtc())
        .inMinutes;
    return minutesUntilTrip >= 15 && minutesUntilTrip < 60;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _buildIdempotencyKey({
    required String packageId,
    required DateTime scheduledAt,
    required TripPackageTransportSnapshot transportType,
  }) {
    final now = DateTime.now().microsecondsSinceEpoch;
    return '$packageId-${transportType.id}-${scheduledAt.toUtc().toIso8601String()}-$now';
  }
}

class _PurchaseFieldTile extends StatelessWidget {
  const _PurchaseFieldTile({
    required this.label,
    required this.value,
    required this.hint,
    required this.onTap,
  });

  final String label;
  final String? value;
  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.s12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.chevron_right),
        ),
        child: Text(value?.trim().isNotEmpty ?? false ? value! : hint),
      ),
    );
  }
}

class _PurchaseSummaryRow extends StatelessWidget {
  const _PurchaseSummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: AppTypography.label)),
        Text(value, style: AppTypography.body),
      ],
    );
  }
}

class _CopyBox extends StatelessWidget {
  const _CopyBox({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: AppTypography.label),
          const SizedBox(height: AppSpacing.s8),
          Text(body, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}

String _formatDateOnly(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString().padLeft(4, '0');
  return '$day/$month/$year';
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
