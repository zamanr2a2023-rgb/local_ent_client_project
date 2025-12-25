import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../domain/usecases/submit_trip_rating.dart';
import '../bloc/trip_rating_cubit.dart';
import '../bloc/trip_rating_state.dart';

class TripRatingArguments {
  const TripRatingArguments({required this.tripId});

  final String tripId;
}

class TripRatingPage extends StatefulWidget {
  const TripRatingPage({
    super.key,
    required this.tripId,
  });

  final String tripId;

  @override
  State<TripRatingPage> createState() => _TripRatingPageState();
}

class _TripRatingPageState extends State<TripRatingPage> {
  bool _hasCompletedFlow = false;

  void _completeFlow() {
    if (_hasCompletedFlow) {
      return;
    }
    _hasCompletedFlow = true;
    log(
      'TripRatingPage: completing flow for tripId=${widget.tripId}.',
      name: 'TripRatingPage',
    );
    Navigator.of(context).popUntil(
      (route) => route.settings.name == AppRoutes.clientHome || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TripRatingCubit(
        submitTripRatingUseCase: serviceLocator<SubmitTripRatingUseCase>(),
      ),
      child: BlocConsumer<TripRatingCubit, TripRatingState>(
        listener: (context, state) {
          if (state.status == TripRatingStatus.submitted) {
            _completeFlow();
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.tripRatingTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: _completeFlow,
                        child: Text(context.l10n.skipAction),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.tripRatingSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (state.status == TripRatingStatus.failure &&
                      state.failureReason != null)
                    AppBanner(
                      title: context.l10n.tripRatingFailedTitle,
                      message: context.l10n.tripRatingSubmitFailedMessage,
                      variant: AppBannerVariant.error,
                    ),
                  AppCard(
                    margin: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.tripRatingPrompt,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _RatingStars(
                          rating: state.rating,
                          onRatingSelected: (rating) {
                            context.read<TripRatingCubit>().updateRating(rating);
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          labelText: context.l10n.tripRatingFeedbackLabel,
                          hintText: context.l10n.tripRatingFeedbackHint,
                          maxLines: 3,
                          onChanged:
                              context.read<TripRatingCubit>().updateFeedback,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: context.l10n.tripRatingSubmitCta,
                    isFullWidth: true,
                    isLoading: state.status == TripRatingStatus.submitting,
                    onPressed: state.rating == null ||
                            state.status == TripRatingStatus.submitting
                        ? null
                        : () => context
                            .read<TripRatingCubit>()
                            .submit(widget.tripId),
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

class _RatingStars extends StatelessWidget {
  const _RatingStars({
    required this.rating,
    required this.onRatingSelected,
  });

  final int? rating;
  final ValueChanged<int> onRatingSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedColor = colorScheme.primary;
    final unselectedColor = colorScheme.onSurfaceVariant;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final isSelected = rating != null && starValue <= rating!;
        return IconButton(
          onPressed: () => onRatingSelected(starValue),
          icon: Icon(
            isSelected ? Icons.star : Icons.star_border,
            color: isSelected ? selectedColor : unselectedColor,
            size: 32,
          ),
        );
      }),
    );
  }
}
