import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../features/pricing/domain/entities/tariff.dart';
import '../../../../features/pricing/domain/entities/trip_price_breakdown.dart';
import '../../../../l10n/app_localizations.dart';

class TripPreviewPriceDetailsPanel extends StatelessWidget {
  const TripPreviewPriceDetailsPanel({
    required this.breakdown,
    required this.tariff,
    required this.multiplierLabel,
    required this.locale,
    required this.moneyFormatter,
    required this.l10n,
    super.key,
  });

  final TripPriceBreakdown breakdown;
  final Tariff tariff;
  final String multiplierLabel;
  final String locale;
  final CurrencyFormatter moneyFormatter;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final distanceLabel = _buildDistanceLabel();
    final timeLabel = _buildTimeLabel();
    return ExpansionTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      tilePadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      childrenPadding: const EdgeInsets.only(
        left: AppSpacing.s12,
        right: AppSpacing.s12,
        bottom: AppSpacing.s12,
      ),
      title: Text(
        l10n.clientTripPreviewPriceDetailsToggle,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      children: <Widget>[
        _DetailLine(
          label: l10n.clientTripPreviewPriceBase,
          value: _formatMinor(breakdown.baseMinor),
        ),
        const SizedBox(height: AppSpacing.s8),
        _DetailLine(
          label: distanceLabel,
          value: _formatMinor(breakdown.distanceMinor),
        ),
        const SizedBox(height: AppSpacing.s8),
        _DetailLine(
          label: timeLabel,
          value: _formatMinor(breakdown.timeMinor),
        ),
        const SizedBox(height: AppSpacing.s8),
        _DetailLine(
          label: l10n.clientTripPreviewPriceSubtotal,
          value: _formatMinor(breakdown.subtotalMinor),
        ),
        const SizedBox(height: AppSpacing.s8),
        _DetailLine(
          label: '$multiplierLabel (×${_multiplierText()})',
          value: _formatMinor(breakdown.multiplierChargeMinor),
        ),
        const Divider(height: AppSpacing.s24),
        _DetailLine(
          label: l10n.clientTripPreviewPriceTotal,
          value: _formatMinor(breakdown.totalMinor),
          valueStyle: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(color: AppColors.brand),
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          l10n.clientTripPreviewPriceWaitingHint,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          l10n.clientTripPreviewPricePenaltiesHint,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          l10n.clientTripPreviewPriceFooterDisclaimer,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  String _buildDistanceLabel() {
    final distance = NumberFormat('#0.0', locale).format(breakdown.distanceKm);
    if (tariff.resolvedDistanceTiers.length > 1) {
      return l10n.clientTripPreviewPriceDistanceWithKm(distance);
    }
    final perKm = _formatMinor(
      tariff.perKm.amountMinor,
      sourceCurrency: tariff.perKm.currency,
    );
    return l10n.clientTripPreviewPriceDistanceFormula(distance, perKm);
  }

  String _buildTimeLabel() {
    final perMinute = _formatMinor(
      tariff.perMinute.amountMinor,
      sourceCurrency: tariff.perMinute.currency,
    );
    return l10n.clientTripPreviewPriceTimeFormula(
      breakdown.durationMinutes,
      perMinute,
    );
  }

  String _multiplierText() {
    return NumberFormat('0.00', locale).format(breakdown.multiplier);
  }

  String _formatMinor(
    int amountMinor, {
    CurrencyCode sourceCurrency = CurrencyCode.eur,
  }) {
    return moneyFormatter.formatMinor(
      amountMinor,
      locale: locale,
      sourceCurrency: sourceCurrency,
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Text(
          value,
          style: valueStyle ?? Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
