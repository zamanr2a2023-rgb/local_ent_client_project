import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';

class ClientTripPreviewSummarySheet extends StatelessWidget {
  const ClientTripPreviewSummarySheet({
    required this.pickupAddress,
    required this.destinationAddress,
    required this.transportType,
    required this.distanceText,
    required this.etaText,
    required this.priceText,
    required this.priceLabel,
    required this.summaryTitle,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.transportTypeLabel,
    required this.distanceLabel,
    required this.etaLabel,
    required this.contextText,
    required this.requestTimeLabel,
    required this.requestTimeText,
    required this.confirmLabel,
    required this.errorMessage,
    required this.onConfirm,
    this.multiplierBadgeText,
    this.updatedAgoText,
    this.recalculateLabel,
    this.onRecalculate,
    this.priceDetails,
    super.key,
  });

  final String pickupAddress;
  final String destinationAddress;
  final String transportType;
  final String distanceText;
  final String etaText;
  final String priceText;
  final String priceLabel;
  final String summaryTitle;
  final String pickupLabel;
  final String destinationLabel;
  final String transportTypeLabel;
  final String distanceLabel;
  final String etaLabel;
  final String contextText;
  final String requestTimeLabel;
  final String requestTimeText;
  final String confirmLabel;
  final String? multiplierBadgeText;
  final String? updatedAgoText;
  final String? recalculateLabel;
  final String? errorMessage;
  final VoidCallback? onConfirm;
  final VoidCallback? onRecalculate;
  final Widget? priceDetails;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.s24),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.overlay,
              blurRadius: 12,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  summaryTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.s16),
                _RouteLineItem(
                  icon: Icons.radio_button_checked,
                  label: pickupLabel,
                  value: pickupAddress,
                ),
                const SizedBox(height: AppSpacing.s12),
                _RouteLineItem(
                  icon: Icons.location_on,
                  label: destinationLabel,
                  value: destinationAddress,
                ),
                const SizedBox(height: AppSpacing.s16),
                _InfoRow(label: transportTypeLabel, value: transportType),
                const SizedBox(height: AppSpacing.s8),
                _InfoRow(label: distanceLabel, value: distanceText),
                const SizedBox(height: AppSpacing.s8),
                _InfoRow(label: etaLabel, value: etaText),
                const SizedBox(height: AppSpacing.s8),
                _InfoRow(
                  label: priceLabel,
                  value: priceText,
                  valueStyle: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.brand),
                ),
                if (multiplierBadgeText != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s12),
                  _MultiplierBadge(text: multiplierBadgeText!),
                ],
                const SizedBox(height: AppSpacing.s8),
                Text(
                  contextText,
                  style:
                      Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: AppSpacing.s8),
                _InfoRow(label: requestTimeLabel, value: requestTimeText),
                if (updatedAgoText != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s6),
                  Row(
                    children: <Widget>[
                      Text(
                        updatedAgoText!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (onRecalculate != null &&
                          recalculateLabel != null) ...[
                        const SizedBox(width: AppSpacing.s12),
                        TextButton(
                          onPressed: onRecalculate,
                          child: Text(recalculateLabel!),
                        ),
                      ],
                    ],
                  ),
                ],
                if (priceDetails != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s8),
                  priceDetails!,
                ],
                if (errorMessage != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(label: confirmLabel, onPressed: onConfirm),
                const SizedBox(height: AppSpacing.s8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteLineItem extends StatelessWidget {
  const _RouteLineItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: AppColors.brand, size: 20),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(value, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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

class _MultiplierBadge extends StatelessWidget {
  const _MultiplierBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.brand),
      ),
    );
  }
}
