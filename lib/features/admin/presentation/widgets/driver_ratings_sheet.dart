import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/rating_stars.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/driver_ratings_summary.dart';
import '../providers/driver_ratings_provider.dart';

class DriverRatingsSheet extends ConsumerWidget {
  const DriverRatingsSheet({
    super.key,
    required this.driverId,
    required this.driverName,
  });

  final String driverId;
  final String driverName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summaryAsync = ref.watch(driverRatingsProvider(driverId));

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.adminDriverRatingsTitle,
            style: AppTypography.headline,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.adminDriverRatingsSubtitle(driverName),
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s16),
          summaryAsync.when(
            data: (summary) => _RatingsContent(summary: summary),
            loading: () => Row(
              children: [
                const SizedBox(
                  width: AppSpacing.s16,
                  height: AppSpacing.s16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  l10n.adminDriverRatingsLoading,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
            error: (error, _) => Text(
              l10n.adminDriverRatingsError,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingsContent extends StatelessWidget {
  const _RatingsContent({required this.summary});

  final DriverRatingsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (summary.totalRatings == 0) {
      return Text(
        l10n.adminDriverRatingsEmpty,
        style: AppTypography.bodySmall,
      );
    }
    final locale = Localizations.localeOf(context).toString();
    final formatter = NumberFormat('#0.0', locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            RatingStars(rating: summary.averageStars.round()),
            const SizedBox(width: AppSpacing.s8),
            Text(
              l10n.adminDriverRatingsAverage(
                formatter.format(summary.averageStars),
              ),
              style: AppTypography.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          l10n.adminDriverRatingsCount(summary.totalRatings),
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: AppSpacing.s16),
        ...summary.ratings.map((rating) {
          final date = rating.tripDate;
          final dateLabel = date == null
              ? l10n.adminDriverRatingsDateUnavailable
              : DateFormat.yMMMMd(locale).format(date);
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: AppSpacing.s12),
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.s12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RatingStars(rating: rating.rating.stars, size: 18),
                    Text(
                      dateLabel,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
                if (rating.clientName != null &&
                    rating.clientName!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    l10n.adminDriverRatingsClient(rating.clientName!.trim()),
                    style: AppTypography.bodySmall,
                  ),
                ],
                if (rating.rating.feedback != null &&
                    rating.rating.feedback!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    rating.rating.feedback!.trim(),
                    style: AppTypography.bodySmall,
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}
