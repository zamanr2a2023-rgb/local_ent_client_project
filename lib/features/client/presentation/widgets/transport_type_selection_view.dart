import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transport_type.dart';
import '../mappers/transport_type_copy_presenter.dart';
import '../providers/transport_step_provider.dart';
import '../../../../app/ui/components/app_button.dart';

class TransportTypeSelectionView extends StatelessWidget {
  const TransportTypeSelectionView({
    required this.state,
    required this.canProceed,
    required this.onSelect,
    required this.onContinue,
    required this.title,
    required this.description,
    required this.continueLabel,
    super.key,
  });

  static const TransportTypeCopyPresenter _copyPresenter =
      TransportTypeCopyPresenter();

  final TransportStepState state;
  final bool canProceed;
  final ValueChanged<TransportType> onSelect;
  final VoidCallback? onContinue;
  final String title;
  final String description;
  final String continueLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    final errorMessage = _copyPresenter.errorMessage(l10n, state.failure);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (errorMessage != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    errorMessage,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                Expanded(
                  child: state.types.isEmpty
                      ? _EmptyTransportState(fallbackType: state.fallbackType)
                      : ListView.separated(
                          itemCount: state.types.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: AppSpacing.s12),
                          itemBuilder: (context, index) {
                            final type = state.types[index];
                            final multiplierText = numberFormat.format(
                              type.multiplier,
                            );
                            return _TransportTypeCard(
                              type: type,
                              description: _copyPresenter.description(
                                l10n,
                                type,
                              ),
                              multiplierText: multiplierText,
                              isSelected: state.selectedType?.id == type.id,
                              onTap: () => onSelect(type),
                            );
                          },
                        ),
                ),
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: continueLabel,
                  onPressed: canProceed ? onContinue : null,
                ),
              ],
            ),
    );
  }
}

class _TransportTypeCard extends StatelessWidget {
  const _TransportTypeCard({
    required this.type,
    required this.description,
    required this.multiplierText,
    required this.isSelected,
    required this.onTap,
  });

  final TransportType type;
  final String description;
  final String multiplierText;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cardColor = isSelected ? AppColors.brand : AppColors.surface;
    final textColor = isSelected ? AppColors.surface : AppColors.textPrimary;
    final subtitleColor = isSelected
        ? AppColors.surface
        : AppColors.textSecondary;
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(AppSpacing.s16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      type.name,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(color: textColor),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: AppSpacing.s4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.overlay,
                      borderRadius: BorderRadius.circular(AppSpacing.s12),
                    ),
                    child: Text(
                      'x$multiplierText',
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: textColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                description,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: subtitleColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTransportState extends StatelessWidget {
  const _EmptyTransportState({required this.fallbackType});

  final TransportType? fallbackType;
  static const TransportTypeCopyPresenter _copyPresenter =
      TransportTypeCopyPresenter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.directions_car_filled_outlined,
            size: AppSpacing.s48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            l10n.transportTypeEmptyTitle,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            _copyPresenter.emptyDescription(l10n, fallbackType),
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
