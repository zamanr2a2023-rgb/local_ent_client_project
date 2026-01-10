import 'dart:developer';

import 'package:flutter/material.dart';

import '../../../../app/home/models/sheet_model.dart';
import '../../../../app/theme/app_sheet_tokens.dart';
import '../../../../app/theme/semantic/app_color_semantics.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_surface.dart';

typedef HomeSheetContentBuilder = Widget Function(
  BuildContext context,
  SheetModel sheet,
  ScrollController scrollController,
);

typedef HomeSheetSnapChanged = void Function(
  SheetPresentation presentation,
  double extent,
);

class HomeSheetScaffold extends StatefulWidget {
  const HomeSheetScaffold({
    super.key,
    required this.sheet,
    required this.contentBuilder,
    this.snapPoints = AppSheetTokens.snapPoints,
    this.onSnapChanged,
  });

  final SheetModel sheet;
  final HomeSheetContentBuilder contentBuilder;
  final List<double> snapPoints;
  final HomeSheetSnapChanged? onSnapChanged;

  @override
  State<HomeSheetScaffold> createState() => _HomeSheetScaffoldState();
}

class _HomeSheetScaffoldState extends State<HomeSheetScaffold> {
  late final DraggableScrollableController _controller;
  late double _lastSnapPoint;
  double _currentExtent = AppSheetTokens.collapsed;
  _SheetScrimMode _scrimMode = _SheetScrimMode.none;

  @override
  void initState() {
    super.initState();
    _controller = DraggableScrollableController();
    final initialSnap = _snapForPresentation(widget.sheet.presentation);
    _currentExtent = initialSnap;
    _lastSnapPoint = initialSnap;
    _scrimMode = _scrimModeForExtent(initialSnap);
    FocusManager.instance.addListener(_handleFocusChange);
    log(
      'HomeSheetScaffold: init sheet=${widget.sheet.id} snap=${initialSnap.toStringAsFixed(2)}.',
      name: 'HomeSheetScaffold',
    );
  }

  @override
  void didUpdateWidget(covariant HomeSheetScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sheet.id != widget.sheet.id ||
        oldWidget.sheet.presentation != widget.sheet.presentation) {
      final targetSnap = _snapForPresentation(widget.sheet.presentation);
      log(
        'HomeSheetScaffold: sheet change ${oldWidget.sheet.id} → ${widget.sheet.id}, '
        'snap ${targetSnap.toStringAsFixed(2)}.',
        name: 'HomeSheetScaffold',
      );
      _animateToSnap(targetSnap);
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_handleFocusChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapPoints = _sortedSnapPoints(widget.snapPoints);
    final minSnap = snapPoints.first;
    final maxSnap = snapPoints.last;
    final header = _buildHeader(context, widget.sheet);
    final showsHeader = header != null;
    final scrimColor = _scrimColor();

    return WillPopScope(
      onWillPop: _handleBackNavigation,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _scrimMode == _SheetScrimMode.none,
              child: AnimatedOpacity(
                opacity: _scrimMode == _SheetScrimMode.none ? 0 : 1,
                duration: AppSheetTokens.snapAnimationDuration,
                curve: AppSheetTokens.snapAnimationCurve,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _handleScrimTap,
                  child: ColoredBox(
                    color: scrimColor,
                  ),
                ),
              ),
            ),
          ),
          NotificationListener<DraggableScrollableNotification>(
            onNotification: _handleSheetNotification,
            child: DraggableScrollableSheet(
              controller: _controller,
              minChildSize: minSnap,
              maxChildSize: maxSnap,
              initialChildSize: _snapForPresentation(widget.sheet.presentation),
              snap: true,
              snapSizes: snapPoints,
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
                            color:
                                Theme.of(context).colorScheme.outlineVariant,
                          ),
                          SizedBox(height: AppSpacingSemantics.gapStack),
                          Expanded(
                            child: SingleChildScrollView(
                              controller: scrollController,
                              physics: const ClampingScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (showsHeader) ...[
                                    header!,
                                    SizedBox(
                                      height: AppSpacingSemantics.gapSection,
                                    ),
                                  ],
                                  widget.contentBuilder(
                                    context,
                                    widget.sheet,
                                    scrollController,
                                  ),
                                ],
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
          ),
        ],
      ),
    );
  }

  bool _handleSheetNotification(DraggableScrollableNotification notification) {
    _currentExtent = notification.extent;
    final scrimMode = _scrimModeForExtent(notification.extent);
    if (scrimMode != _scrimMode) {
      setState(() {
        _scrimMode = scrimMode;
      });
    }
    _handleSnapNotification(notification.extent);
    return false;
  }

  void _handleSnapNotification(double extent) {
    final nearest = _closestSnap(extent);
    if ((nearest - _lastSnapPoint).abs() > AppSheetTokens.snapTolerance) {
      _lastSnapPoint = nearest;
      final presentation = _presentationForSnap(nearest);
      log(
        'HomeSheetScaffold: sheet ${widget.sheet.id} snap '
        '${presentation.name} (${nearest.toStringAsFixed(2)}).',
        name: 'HomeSheetScaffold',
      );
      widget.onSnapChanged?.call(presentation, nearest);
    }
  }

  Future<bool> _handleBackNavigation() async {
    final collapseTarget = _collapseTarget();
    if (_currentExtent - collapseTarget > AppSheetTokens.snapTolerance) {
      log(
        'HomeSheetScaffold: back press collapsing sheet to '
        '${collapseTarget.toStringAsFixed(2)}.',
        name: 'HomeSheetScaffold',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      _animateToSnap(collapseTarget);
      return false;
    }
    return true;
  }

  void _handleScrimTap() {
    if (_scrimMode == _SheetScrimMode.none) {
      return;
    }
    log(
      'HomeSheetScaffold: scrim tap collapsing sheet ${widget.sheet.id}.',
      name: 'HomeSheetScaffold',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    _animateToSnap(_collapseTarget());
  }

  void _handleFocusChange() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || !focus.hasFocus) {
      return;
    }
    final target = AppSheetTokens.full;
    if ((_currentExtent - target).abs() <= AppSheetTokens.snapTolerance) {
      return;
    }
    log(
      'HomeSheetScaffold: focus detected, expanding sheet ${widget.sheet.id} to full.',
      name: 'HomeSheetScaffold',
    );
    _animateToSnap(target);
  }

  void _animateToSnap(double target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.isAttached) {
        return;
      }
      _controller.animateTo(
        target,
        duration: AppSheetTokens.snapAnimationDuration,
        curve: AppSheetTokens.snapAnimationCurve,
      );
    });
  }

  double _collapseTarget() {
    final snapPoints = _sortedSnapPoints(widget.snapPoints);
    final peekSnap = AppSheetTokens.peek;
    if (snapPoints.any((snap) => (snap - peekSnap).abs() <= 0.001)) {
      return peekSnap;
    }
    return snapPoints.first;
  }

  double _snapForPresentation(SheetPresentation presentation) {
    switch (presentation) {
      case SheetPresentation.collapsed:
        return AppSheetTokens.collapsed;
      case SheetPresentation.peek:
        return AppSheetTokens.peek;
      case SheetPresentation.half:
        return AppSheetTokens.half;
      case SheetPresentation.full:
        return AppSheetTokens.full;
    }
  }

  SheetPresentation _presentationForSnap(double snap) {
    if ((snap - AppSheetTokens.collapsed).abs() <=
        AppSheetTokens.snapTolerance) {
      return SheetPresentation.collapsed;
    }
    if ((snap - AppSheetTokens.peek).abs() <= AppSheetTokens.snapTolerance) {
      return SheetPresentation.peek;
    }
    if ((snap - AppSheetTokens.half).abs() <= AppSheetTokens.snapTolerance) {
      return SheetPresentation.half;
    }
    return SheetPresentation.full;
  }

  double _closestSnap(double extent) {
    final snapPoints = _sortedSnapPoints(widget.snapPoints);
    return snapPoints.reduce(
      (closest, candidate) {
        final closestDelta = (extent - closest).abs();
        final candidateDelta = (extent - candidate).abs();
        return candidateDelta < closestDelta ? candidate : closest;
      },
    );
  }

  List<double> _sortedSnapPoints(List<double> snapPoints) {
    final sorted = List<double>.from(snapPoints)..sort();
    return sorted;
  }

  _SheetScrimMode _scrimModeForExtent(double extent) {
    if (extent >= AppSheetTokens.full - AppSheetTokens.snapTolerance) {
      return _SheetScrimMode.strong;
    }
    if (extent >= AppSheetTokens.half - AppSheetTokens.snapTolerance) {
      return _SheetScrimMode.soft;
    }
    return _SheetScrimMode.none;
  }

  Color _scrimColor() {
    final base = AppColorSemantics.surface.scrim;
    switch (_scrimMode) {
      case _SheetScrimMode.none:
        return base.withOpacity(0);
      case _SheetScrimMode.soft:
        return base.withOpacity(base.opacity * 0.6);
      case _SheetScrimMode.strong:
        return base;
    }
  }

  Widget? _buildHeader(BuildContext context, SheetModel sheet) {
    final title = sheet.title;
    final subtitle = sheet.subtitle;
    final body = sheet.body;
    if (title == null && subtitle == null && body == null) {
      return null;
    }
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacingSemantics.gapSection,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) Text(title, style: textTheme.title),
          if (subtitle != null) ...[
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(subtitle, style: textTheme.body),
          ],
          if (body != null) ...[
            SizedBox(height: AppSpacingSemantics.gapCompact),
            Text(body, style: textTheme.body),
          ],
        ],
      ),
    );
  }
}

enum _SheetScrimMode { none, soft, strong }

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
