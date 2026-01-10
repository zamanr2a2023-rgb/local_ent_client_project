import 'dart:developer';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_sheet_tokens.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_surface.dart';
import '../bloc/trip_ui_state.dart';

typedef TripSheetContentBuilder = Widget Function(
  BuildContext context,
  TripUiState state,
  ScrollController scrollController,
);

class TripSheetController extends StatefulWidget {
  const TripSheetController({
    super.key,
    required this.tripUiState,
    required this.contentBuilder,
  });

  final TripUiState tripUiState;
  final TripSheetContentBuilder contentBuilder;

  @override
  State<TripSheetController> createState() => _TripSheetControllerState();
}

class _TripSheetControllerState extends State<TripSheetController> {
  late final DraggableScrollableController _controller;
  double _lastSnapPoint = AppSheetTokens.collapsed;
  TripUiState? _lastTripUiState;

  @override
  void initState() {
    super.initState();
    _controller = DraggableScrollableController();
    _lastTripUiState = widget.tripUiState;
    _lastSnapPoint = _snapForState(widget.tripUiState);
    log(
      'TripSheetController: init state=${widget.tripUiState.name} snap=${_lastSnapPoint.toStringAsFixed(2)}.',
      name: 'TripSheetController',
    );
  }

  @override
  void didUpdateWidget(covariant TripSheetController oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tripUiState != widget.tripUiState) {
      log(
        'TripSheetController: state change ${oldWidget.tripUiState.name} → ${widget.tripUiState.name}.',
        name: 'TripSheetController',
      );
      _lastTripUiState = widget.tripUiState;
      _animateToSnap(_snapForState(widget.tripUiState));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialSnap = _snapForState(widget.tripUiState);

    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notification) {
        _handleSnapNotification(notification.extent);
        return false;
      },
      child: DraggableScrollableSheet(
        controller: _controller,
        minChildSize: AppSheetTokens.collapsed,
        maxChildSize: AppSheetTokens.full,
        initialChildSize: initialSnap,
        snap: true,
        snapSizes: AppSheetTokens.snapPoints,
        builder: (context, scrollController) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacingSemantics.gapStack,
                vertical: AppSpacingSemantics.gapInline,
              ),
              child: AppSurface(
                elevation: AppSurfaceElevation.raised,
                radius: AppSurfaceRadius.sheet,
                variant: AppSurfaceVariant.overlay,
                border: AppSurfaceBorder.subtle,
                child: Column(
                  children: [
                    SizedBox(height: AppSpacingSemantics.gapCompact),
                    _SheetHandle(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    SizedBox(height: AppSpacingSemantics.gapStack),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        physics: const ClampingScrollPhysics(),
                        child: widget.contentBuilder(
                          context,
                          widget.tripUiState,
                          scrollController,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleSnapNotification(double extent) {
    final nearest = _closestSnap(extent);
    if ((nearest - _lastSnapPoint).abs() > AppSheetTokens.snapTolerance) {
      _lastSnapPoint = nearest;
      log(
        'TripSheetController: snap changed to ${_snapLabel(nearest)} (${nearest.toStringAsFixed(2)}).',
        name: 'TripSheetController',
      );
    }
  }

  void _animateToSnap(double target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.isAttached) {
        return;
      }
      log(
        'TripSheetController: animating to ${_snapLabel(target)} (${target.toStringAsFixed(2)}).',
        name: 'TripSheetController',
      );
      _controller.animateTo(
        target,
        duration: AppSheetTokens.snapAnimationDuration,
        curve: AppSheetTokens.snapAnimationCurve,
      );
    });
  }

  double _closestSnap(double extent) {
    return AppSheetTokens.snapPoints.reduce(
      (closest, candidate) {
        final closestDelta = (extent - closest).abs();
        final candidateDelta = (extent - candidate).abs();
        return candidateDelta < closestDelta ? candidate : closest;
      },
    );
  }

  String _snapLabel(double snap) {
    if ((snap - AppSheetTokens.collapsed).abs() <=
        AppSheetTokens.snapTolerance) {
      return 'collapsed';
    }
    if ((snap - AppSheetTokens.peek).abs() <= AppSheetTokens.snapTolerance) {
      return 'peek';
    }
    if ((snap - AppSheetTokens.half).abs() <= AppSheetTokens.snapTolerance) {
      return 'half';
    }
    return 'full';
  }

  double _snapForState(TripUiState state) {
    switch (state) {
      case TripUiState.noActiveTrip:
      case TripUiState.pickupSelection:
      case TripUiState.destinationSelection:
      case TripUiState.tripPreview:
        return AppSheetTokens.peek;
      case TripUiState.requestSubmitting:
      case TripUiState.matchingSearching:
      case TripUiState.assignedPending:
        return AppSheetTokens.half;
      case TripUiState.driverEnRoute:
      case TripUiState.arrivedAtPickup:
      case TripUiState.inTrip:
      case TripUiState.arrivedDestination:
      case TripUiState.finalizationWindow:
      case TripUiState.completedReceipt:
        return AppSheetTokens.full;
      case TripUiState.canceled:
      case TripUiState.driverCanceled:
      case TripUiState.matchFailed:
      case TripUiState.recoveryRequired:
        return AppSheetTokens.peek;
    }
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
