import 'package:flutter/material.dart';

import '../../../domain/entities/trip_preview.dart';
import '../../../../../app/home/models/sheet_model.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../app/l10n/number_formatters.dart';
import '../../../../../app/theme/app_sheet_tokens.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_banner.dart';
import '../../../../../app/home/controller/trip_ui_state.dart';
import '../../../../../app/theme/semantic/app_tones.dart';

class TripPreviewSheet extends StatefulWidget {
  const TripPreviewSheet({
    super.key,
    required this.tripUiState,
    required this.data,
    required this.presentation,
    required this.onRequestTrip,
    required this.onEditPickup,
    required this.onEditDestination,
    required this.onBack,
    required this.onExpandToFull,
    required this.isRequesting,
  });

  final TripUiState tripUiState;
  final TripPreviewSheetData? data;
  final SheetPresentation presentation;
  final VoidCallback onRequestTrip;
  final VoidCallback onEditPickup;
  final VoidCallback onEditDestination;
  final VoidCallback onBack;
  final VoidCallback onExpandToFull;
  final bool isRequesting;

  @override
  State<TripPreviewSheet> createState() => _TripPreviewSheetState();
}

class _TripPreviewSheetState extends State<TripPreviewSheet> {
  final GlobalKey _cancellationSectionKey = GlobalKey();
  bool _shouldScrollToCancellation = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tripUiState = widget.tripUiState;
    final canRequest = widget.tripUiState is TripPreviewState &&
        !widget.isRequesting;
    final previewData =
        widget.data ??
        TripPreviewSheetData(
          pickupLabel: tripUiState.pickupLabel.isNotEmpty
              ? tripUiState.pickupLabel
              : l10n.unavailableMessage,
          destinationLabel: tripUiState.destinationLabel.isNotEmpty
              ? tripUiState.destinationLabel
              : l10n.unavailableMessage,
          estimate: tripUiState.previewEstimate,
          cancellationPolicy: tripUiState.previewCancellationPolicy,
          availableDriversCount: tripUiState.drivers.length,
          isMockData: tripUiState.isMockData,
          isEstimating: tripUiState.isEstimating,
          previewEstimateFailed: tripUiState.previewEstimateFailed,
          isOnline: tripUiState.mapStatus == TripUiMapStatus.ready,
        );

    if (widget.data == null) {
      debugPrint(
        'TripPreviewSheet: preview data missing; rendering fallback values.',
      );
    }

    final isHalfPresentation = widget.presentation == SheetPresentation.half;
    final isFullPresentation = widget.presentation == SheetPresentation.full;
    final resolvedPresentation =
        isHalfPresentation || isFullPresentation
            ? widget.presentation
            : SheetPresentation.full;

    if (resolvedPresentation != widget.presentation) {
      debugPrint(
        'TripPreviewSheet: unsupported presentation ${widget.presentation.name}; defaulting to full layout.',
      );
    }

    _maybeScrollToCancellation(resolvedPresentation);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacingSemantics.gapSection,
        0,
        AppSpacingSemantics.gapSection,
        AppSpacingSemantics.gapSection,
      ),
      child:
          resolvedPresentation == SheetPresentation.half
              ? _TripPreviewHalfLayout(
                previewData: previewData,
                estimateFailureBanner: _estimateFailureBanner(l10n, previewData),
                canRequest: canRequest,
                isRequesting: widget.isRequesting,
                onRequestTrip: widget.onRequestTrip,
                onEditPickup: widget.onEditPickup,
                onEditDestination: widget.onEditDestination,
                onBack: widget.onBack,
                onViewCancellation: _handleCancellationSummaryTap,
                estimateValue: _estimateValue(context, previewData),
                etaValue: _etaValue(l10n, previewData),
                availabilityValue: _availabilityValue(l10n, previewData),
              )
              : _TripPreviewFullLayout(
                previewData: previewData,
                estimateFailureBanner: _estimateFailureBanner(l10n, previewData),
                canRequest: canRequest,
                isRequesting: widget.isRequesting,
                onRequestTrip: widget.onRequestTrip,
                onEditPickup: widget.onEditPickup,
                onEditDestination: widget.onEditDestination,
                onBack: widget.onBack,
                estimateValue: _estimateValue(context, previewData),
                etaValue: _etaValue(l10n, previewData),
                availabilityValue: _availabilityValue(l10n, previewData),
                cancellationSectionKey: _cancellationSectionKey,
              ),
    );
  }

  void _handleCancellationSummaryTap() {
    debugPrint(
      'TripPreviewSheet: cancellation summary tapped; requesting full snap.',
    );
    widget.onExpandToFull();
    _shouldScrollToCancellation = true;
  }

  void _maybeScrollToCancellation(SheetPresentation presentation) {
    if (!_shouldScrollToCancellation ||
        presentation != SheetPresentation.full) {
      return;
    }
    final targetContext = _cancellationSectionKey.currentContext;
    if (targetContext == null) {
      debugPrint(
        'TripPreviewSheet: cancellation section not ready for scroll.',
      );
      return;
    }
    _shouldScrollToCancellation = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final context = _cancellationSectionKey.currentContext;
      if (context == null) {
        return;
      }
      debugPrint('TripPreviewSheet: scrolling to cancellation section.');
      Scrollable.ensureVisible(
        context,
        duration: AppSheetTokens.snapAnimationDuration,
        curve: AppSheetTokens.snapAnimationCurve,
        alignment: 0.1,
      );
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '${minutes}m';
    }
    return '${seconds}s';
  }

  String _estimateValue(BuildContext context, TripPreviewSheetData data) {
    if (data.estimate != null) {
      return formatCurrency(context, data.estimate!.totalPrice);
    }
    if (data.isEstimating || data.previewEstimateFailed || !data.isOnline) {
      return context.l10n.unavailableMessage;
    }
    return context.l10n.unavailableMessage;
  }

  String _etaValue(AppLocalizations l10n, TripPreviewSheetData data) {
    if (data.estimate != null) {
      return _formatDuration(data.estimate!.duration);
    }
    if (data.isEstimating || data.previewEstimateFailed || !data.isOnline) {
      return l10n.unavailableMessage;
    }
    return l10n.unavailableMessage;
  }

  String _availabilityValue(AppLocalizations l10n, TripPreviewSheetData data) {
    final count = data.availableDriversCount;
    if (count <= 0) {
      return l10n.tripPreviewAvailabilityNone;
    }
    if (count >= 5) {
      return l10n.tripPreviewAvailabilityHigh;
    }
    return l10n.tripPreviewAvailabilityLimited;
  }

  Widget? _estimateFailureBanner(
    AppLocalizations l10n,
    TripPreviewSheetData data,
  ) {
    if (!data.previewEstimateFailed) {
      return null;
    }
    return AppBanner(
      title: l10n.tripPreviewEstimateFailedTitle,
      message: l10n.tripPreviewEstimateFailedMessage,
      tone: Tone.warning,
    );
  }
}

class _TripPreviewHalfLayout extends StatelessWidget {
  const _TripPreviewHalfLayout({
    required this.previewData,
    required this.estimateFailureBanner,
    required this.canRequest,
    required this.isRequesting,
    required this.onRequestTrip,
    required this.onEditPickup,
    required this.onEditDestination,
    required this.onBack,
    required this.onViewCancellation,
    required this.estimateValue,
    required this.etaValue,
    required this.availabilityValue,
  });

  final TripPreviewSheetData previewData;
  final Widget? estimateFailureBanner;
  final bool canRequest;
  final bool isRequesting;
  final VoidCallback onRequestTrip;
  final VoidCallback onEditPickup;
  final VoidCallback onEditDestination;
  final VoidCallback onBack;
  final VoidCallback onViewCancellation;
  final String estimateValue;
  final String etaValue;
  final String availabilityValue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TripPreviewHeader(
          title: l10n.tripPreviewTitle,
          onBack: isRequesting ? null : onBack,
        ),
        if (estimateFailureBanner != null) ...[
          SizedBox(height: AppSpacingSemantics.gapStack),
          estimateFailureBanner!,
        ],
        SizedBox(height: AppSpacingSemantics.gapStack),
        _TripPreviewSection(
          title: l10n.tripPreviewRouteDetailsTitle,
          child: Column(
            children: [
              _LocationBlock(
                icon: Icons.my_location_outlined,
                label: l10n.pickupLabel,
                value: previewData.pickupLabel,
                actionLabel: l10n.editAction,
                onAction: isRequesting ? null : onEditPickup,
              ),
              SizedBox(height: AppSpacingSemantics.gapInline),
              _LocationBlock(
                icon: Icons.place_outlined,
                label: l10n.destinationInputLabel,
                value: previewData.destinationLabel,
                actionLabel: l10n.editAction,
                onAction: isRequesting ? null : onEditDestination,
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacingSemantics.gapStack),
        _TripPreviewSection(
          title: l10n.tripPreviewFareBreakdownTitle,
          child: Column(
            children: [
              _PreviewDetailRow(
                label: l10n.tripPreviewEstimatedFareLabel,
                value: estimateValue,
              ),
              SizedBox(height: AppSpacingSemantics.gapInline),
              _PreviewDetailRow(
                label: l10n.tripPreviewEstimatedEtaLabel,
                value: etaValue,
              ),
              SizedBox(height: AppSpacingSemantics.gapInline),
              _PreviewDetailRow(
                label: l10n.tripPreviewAvailabilityLabel,
                value: availabilityValue,
              ),
              if (previewData.isEstimating) ...[
                SizedBox(height: AppSpacingSemantics.gapInline),
                Text(
                  l10n.tripPreviewCalculatingMessage,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: AppSpacingSemantics.gapStack),
        _TripPreviewSection(
          title: l10n.tripPreviewCancellationSectionTitle,
          child: _CancellationSummaryTile(
            title: l10n.tripPreviewCancellationSectionTitle,
            summary: _cancellationSummary(l10n, previewData),
            onTap:
                previewData.cancellationPolicy == null || isRequesting
                    ? null
                    : onViewCancellation,
          ),
        ),
        SizedBox(height: AppSpacingSemantics.gapStack),
        AppButton(
          label: l10n.ctaRequestRide,
          onPressed: canRequest ? onRequestTrip : null,
          isLoading: isRequesting,
          isFullWidth: true,
        ),
      ],
    );
  }
}

class _TripPreviewFullLayout extends StatelessWidget {
  const _TripPreviewFullLayout({
    required this.previewData,
    required this.estimateFailureBanner,
    required this.canRequest,
    required this.isRequesting,
    required this.onRequestTrip,
    required this.onEditPickup,
    required this.onEditDestination,
    required this.onBack,
    required this.estimateValue,
    required this.etaValue,
    required this.availabilityValue,
    required this.cancellationSectionKey,
  });

  final TripPreviewSheetData previewData;
  final Widget? estimateFailureBanner;
  final bool canRequest;
  final bool isRequesting;
  final VoidCallback onRequestTrip;
  final VoidCallback onEditPickup;
  final VoidCallback onEditDestination;
  final VoidCallback onBack;
  final String estimateValue;
  final String etaValue;
  final String availabilityValue;
  final GlobalKey cancellationSectionKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (estimateFailureBanner != null) ...[
                  estimateFailureBanner!,
                  SizedBox(height: AppSpacingSemantics.gapStack),
                ],
                _TripPreviewSection(
                  title: l10n.tripPreviewRouteDetailsTitle,
                  child: Column(
                    children: [
                      _LocationBlock(
                        icon: Icons.my_location_outlined,
                        label: l10n.pickupLabel,
                        value: previewData.pickupLabel,
                        actionLabel: l10n.editAction,
                        onAction: isRequesting ? null : onEditPickup,
                      ),
                      SizedBox(height: AppSpacingSemantics.gapInline),
                      _LocationBlock(
                        icon: Icons.place_outlined,
                        label: l10n.destinationInputLabel,
                        value: previewData.destinationLabel,
                        actionLabel: l10n.editAction,
                        onAction: isRequesting ? null : onEditDestination,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacingSemantics.gapStack),
                _FareBreakdownDisclosure(
                  estimateValue: estimateValue,
                  etaValue: etaValue,
                  availabilityValue: availabilityValue,
                  isEstimating: previewData.isEstimating,
                ),
                SizedBox(height: AppSpacingSemantics.gapStack),
                _TripPreviewSection(
                  key: cancellationSectionKey,
                  title: l10n.tripPreviewCancellationSectionTitle,
                  child: _CancellationDetailsSection(
                    policy: previewData.cancellationPolicy,
                  ),
                ),
                if (previewData.isMockData) ...[
                  SizedBox(height: AppSpacingSemantics.gapStack),
                  _TripPreviewSection(
                    title: l10n.tripPreviewDisclaimerTitle,
                    child: Text(
                      l10n.tripPreviewMockDataDisclaimer,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
                SizedBox(height: AppSpacingSemantics.gapStack),
              ],
            ),
          ),
        ),
        AppButton(
          label: l10n.ctaRequestRide,
          onPressed: canRequest ? onRequestTrip : null,
          isLoading: isRequesting,
          isFullWidth: true,
        ),
        SizedBox(height: AppSpacingSemantics.gapInline),
        AppButton(
          label: l10n.backAction,
          onPressed: isRequesting ? null : onBack,
          isFullWidth: true,
          variant: AppButtonVariant.secondary,
        ),
      ],
    );
  }
}

class _TripPreviewHeader extends StatelessWidget {
  const _TripPreviewHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
          tooltip: l10n.backAction,
        ),
        SizedBox(width: AppSpacingSemantics.gapInline),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}

class _TripPreviewSection extends StatelessWidget {
  const _TripPreviewSection({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        SizedBox(height: AppSpacingSemantics.gapInline),
        child,
      ],
    );
  }
}

class _FareBreakdownDisclosure extends StatefulWidget {
  const _FareBreakdownDisclosure({
    required this.estimateValue,
    required this.etaValue,
    required this.availabilityValue,
    required this.isEstimating,
  });

  final String estimateValue;
  final String etaValue;
  final String availabilityValue;
  final bool isEstimating;

  @override
  State<_FareBreakdownDisclosure> createState() =>
      _FareBreakdownDisclosureState();
}

class _FareBreakdownDisclosureState extends State<_FareBreakdownDisclosure> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            padding: EdgeInsets.all(AppSpacingSemantics.gapInline),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tripPreviewFareBreakdownTitle,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      SizedBox(height: 4),
                      Text(
                        widget.estimateValue,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
        if (_isExpanded)
          Padding(
            padding: EdgeInsets.only(top: AppSpacingSemantics.gapInline),
            child: Column(
              children: [
                _PreviewDetailRow(
                  label: l10n.tripPreviewEstimatedFareLabel,
                  value: widget.estimateValue,
                ),
                SizedBox(height: AppSpacingSemantics.gapInline),
                _PreviewDetailRow(
                  label: l10n.tripPreviewEstimatedEtaLabel,
                  value: widget.etaValue,
                ),
                SizedBox(height: AppSpacingSemantics.gapInline),
                _PreviewDetailRow(
                  label: l10n.tripPreviewAvailabilityLabel,
                  value: widget.availabilityValue,
                ),
                if (widget.isEstimating) ...[
                  SizedBox(height: AppSpacingSemantics.gapInline),
                  Text(
                    l10n.tripPreviewCalculatingMessage,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Display a location (pickup or destination) with icon and address
class _LocationBlock extends StatelessWidget {
  const _LocationBlock({
    required this.icon,
    required this.label,
    required this.value,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacingSemantics.gapInline),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20),
          SizedBox(width: AppSpacingSemantics.gapInline),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall),
                SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// Display a single detail row (fare, ETA, etc.)
class _PreviewDetailRow extends StatelessWidget {
  const _PreviewDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}

class _CancellationSummaryTile extends StatelessWidget {
  const _CancellationSummaryTile({
    required this.title,
    required this.summary,
    this.onTap,
  });

  final String title;
  final String summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isEnabled = onTap != null;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(AppSpacingSemantics.gapInline),
          child: Row(
            children: [
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  color:
                      isEnabled
                          ? colorScheme.onSurface
                          : colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: AppSpacingSemantics.gapInline),
              Expanded(
                child: Text(
                  summary,
                  style: textTheme.bodySmall?.copyWith(
                    color:
                        isEnabled
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.6,
                            ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: AppSpacingSemantics.gapInline),
              Icon(
                Icons.chevron_right,
                color:
                    isEnabled
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CancellationDetailsSection extends StatelessWidget {
  const _CancellationDetailsSection({required this.policy});

  final HomeTripCancellationPolicy? policy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    if (policy == null) {
      return Text(l10n.unavailableMessage, style: textTheme.bodySmall);
    }

    final minutes = policy!.freeCancellationWindow.inMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.tripPreviewCancellationPolicySummary(minutes),
          style: textTheme.bodySmall,
        ),
        SizedBox(height: AppSpacingSemantics.gapInline),
        Text(
          l10n.tripPreviewCancellationPolicyDetails,
          style: textTheme.bodySmall,
        ),
      ],
    );
  }
}

String _cancellationSummary(
  AppLocalizations l10n,
  TripPreviewSheetData previewData,
) {
  final policy = previewData.cancellationPolicy;
  if (policy == null) {
    return l10n.unavailableMessage;
  }
  return l10n.tripPreviewCancellationPolicySummary(
    policy.freeCancellationWindow.inMinutes,
  );
}
