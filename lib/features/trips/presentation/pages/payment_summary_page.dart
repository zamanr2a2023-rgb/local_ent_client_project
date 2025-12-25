import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../domain/entities/payment_details.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/trip.dart';
import '../../domain/usecases/fetch_payment_details.dart';
import '../../domain/usecases/select_payment_method.dart';
import '../bloc/payment_summary_cubit.dart';
import '../bloc/payment_summary_state.dart';
import 'trip_rating_page.dart';

class PaymentSummaryArguments {
  const PaymentSummaryArguments({required this.trip});

  final Trip trip;
}

class PaymentSummaryPage extends StatelessWidget {
  const PaymentSummaryPage({
    super.key,
    required this.trip,
  });

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentSummaryCubit(
        fetchPaymentDetailsUseCase: serviceLocator<FetchPaymentDetailsUseCase>(),
        selectPaymentMethodUseCase:
            serviceLocator<SelectPaymentMethodUseCase>(),
      )..load(trip),
      child: BlocBuilder<PaymentSummaryCubit, PaymentSummaryState>(
        builder: (context, state) {
          if (state.status == PaymentSummaryStatus.loading &&
              state.details == null) {
            return const Center(child: AppLoadingIndicator());
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.paymentSummaryTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.paymentSummarySubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (state.status == PaymentSummaryStatus.failure &&
                      state.failureReason != null)
                    AppBanner(
                      title: context.l10n.paymentSummaryFailedTitle,
                      message: _paymentFailureMessage(
                        context,
                        state.failureReason,
                      ),
                      variant: AppBannerVariant.error,
                    ),
                  if (state.details != null) ...[
                    _PaymentBreakdown(details: state.details!),
                    const SizedBox(height: AppSpacing.lg),
                    _PaymentMethodSelector(
                      details: state.details!,
                      isUpdating:
                          state.status == PaymentSummaryStatus.updating,
                      onMethodSelected: (method) {
                        context.read<PaymentSummaryCubit>().selectMethod(method);
                      },
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: context.l10n.paymentContinueCta,
                    isFullWidth: true,
                    onPressed: state.details == null
                        ? null
                        : () {
                            log(
                              'PaymentSummaryPage: continuing to rating for tripId=${trip.id}.',
                              name: 'PaymentSummaryPage',
                            );
                            Navigator.of(context).pushNamed(
                              AppRoutes.tripRating,
                              arguments:
                                  TripRatingArguments(tripId: trip.id),
                            );
                          },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PaymentBreakdown extends StatelessWidget {
  const _PaymentBreakdown({required this.details});

  final PaymentDetails details;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.paymentBreakdownTitle,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          _BreakdownRow(
            label: context.l10n.paymentDistanceLabel,
            value: context.l10n.distanceValue(
              formatDecimal(context, details.distanceKm, 2),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          _BreakdownRow(
            label: context.l10n.paymentDurationLabel,
            value: context.l10n.durationMinutesValue(
              formatDecimal(context, details.durationMinutes.toDouble(), 0),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.paymentTotalLabel,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.priceValue(formatCurrency(context, details.totalFare)),
            style: textTheme.priceLarge,
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: textTheme.titleMedium,
        ),
      ],
    );
  }
}

class _PaymentMethodSelector extends StatelessWidget {
  const _PaymentMethodSelector({
    required this.details,
    required this.isUpdating,
    required this.onMethodSelected,
  });

  final PaymentDetails details;
  final bool isUpdating;
  final ValueChanged<PaymentMethod> onMethodSelected;

  @override
  Widget build(BuildContext context) {
    final selectedId = details.selectedMethod.id;

    return AppCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: RadioGroup<String>(
        groupValue: selectedId,
        onChanged: (value) {
          if (isUpdating || value == null) {
            return;
          }
          final selectedMethod = details.availableMethods.firstWhere(
            (method) => method.id == value,
          );
          onMethodSelected(selectedMethod);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                context.l10n.paymentMethodSectionTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (var index = 0;
                index < details.availableMethods.length;
                index++)
              _PaymentMethodTile(
                method: details.availableMethods[index],
                isUpdating: isUpdating,
                showDivider: index != details.availableMethods.length - 1,
                onSelected: onMethodSelected,
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.isUpdating,
    required this.showDivider,
    required this.onSelected,
  });

  final PaymentMethod method;
  final bool isUpdating;
  final bool showDivider;
  final ValueChanged<PaymentMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppListTile(
          title: _paymentMethodLabel(context, method),
          trailing: Radio<String>(
            value: method.id,
            enabled: !isUpdating,
          ),
          onTap: isUpdating ? null : () => onSelected(method),
          size: AppListTileSize.compact,
        ),
        if (showDivider)
          const Divider(
            height: 1,
            indent: AppSpacing.lg,
            endIndent: AppSpacing.lg,
          ),
      ],
    );
  }
}

String _paymentMethodLabel(BuildContext context, PaymentMethod method) {
  final l10n = context.l10n;
  switch (method.type) {
    case PaymentMethodType.card:
      return l10n.paymentMethodCardLabel(method.lastFour ?? '');
    case PaymentMethodType.cash:
      return l10n.paymentMethodCashLabel;
    case PaymentMethodType.wallet:
      return l10n.paymentMethodWalletLabel;
  }
}

String _paymentFailureMessage(
  BuildContext context,
  PaymentSummaryFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? PaymentSummaryFailureReason.loadFailed) {
    case PaymentSummaryFailureReason.loadFailed:
      return l10n.paymentDetailsLoadFailedMessage;
    case PaymentSummaryFailureReason.updateFailed:
      return l10n.paymentMethodUpdateFailedMessage;
  }
}
