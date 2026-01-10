import 'dart:developer';

import 'package:flutter/material.dart';

import '../home/models/sheet_behavior_policy.dart';
import '../home/models/sheet_model.dart';
import '../home/models/ui_event.dart';
import '../theme/app_sheet_tokens.dart';
import '../theme/semantic/app_color_semantics.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import '../theme/typography.dart';
import 'app_surface.dart';

typedef HomeSheetContentBuilder = Widget Function(
  BuildContext context,
  SheetModel sheet,
  ScrollController scrollController,
);

typedef HomeSheetSnapChanged = void Function(
  SheetPresentation presentation,
  double extent,
);

typedef HomeSheetBackDelegate = void Function(UiEvent event);

class AppSheetScaffold extends StatefulWidget {
  const AppSheetScaffold({
    super.key,
    required this.sheet,
    required this.contentBuilder,
    required this.snapPoints,
    this.onSnapChanged,
    this.onBackDelegate,
  });

  final SheetModel sheet;
  final HomeSheetContentBuilder contentBuilder;
  final List<double> snapPoints;
  final HomeSheetSnapChanged? onSnapChanged;
  final HomeSheetBackDelegate? onBackDelegate;

  @override
  State<AppSheetScaffold> createState() => _AppSheetScaffoldState();
}

class _AppSheetScaffoldState extends State<AppSheetScaffold> {
  late final DraggableScrollableController _controller;
  late double _lastSnapPoint;
  double _currentExtent = AppSheetTokens.collapsed;
  _SheetScrimMode _scrimMode = _SheetScrimMode.none;
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = DraggableScrollableController();
    final initialSnap = widget.sheet.defaultSnap ?? 
        _snapForPresentation(widget.sheet.presentation);
    _currentExtent = initialSnap;
    _lastSnapPoint = initialSnap;
    _scrimMode = _computeScrimMode(initialSnap, false);
    FocusManager.instance.addListener(_handleFocusChange);
    log(
      'AppSheetScaffold: init sheet=\${widget.sheet.id} '
      'snap=\${initialSnap.toStringAsFixed(2)} '
      'allowsDrag=\${widget.sheet.allowsDragging} '
      'scrimBehavior=\${widget.sheet.scrimBehavior.name} '
      'backBehavior=\${widget.sheet.backBehavior.name}.',
      name: 'AppSheetScaffold',
    );
  }

  @override
  void didUpdateWidget(covariant AppSheetScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Handle sheet state change
    if (oldWidget.sheet.id != widget.sheet.id ||
        oldWidget.sheet.presentation != widget.sheet.presentation) {
      final targetSnap = widget.sheet.defaultSnap ?? 
          _snapForPresentation(widget.sheet.presentation);
      
      log(
        'AppSheetScaffold: sheet change \${oldWidget.sheet.id} → \${widget.sheet.id}, '
        'snap \${targetSnap.toStringAsFixed(2)}.',
        name: 'AppSheetScaffold',
      );
      _animateToSnap(targetSnap);
    }
    
    // Validate current extent against allowed snap points
    // Requirement A: If state transition makes current extent invalid, snap to nearest allowed
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final isCurrentExtentAllowed = allowedSnaps.any(
      (snap) => (_currentExtent - snap).abs() <= AppSheetTokens.snapTolerance,
    );
    
    if (!isCurrentExtentAllowed) {
      final nearest = _findNearestAllowedSnap(_currentExtent, allowedSnaps);
      log(
        'AppSheetScaffold: current extent \${_currentExtent.toStringAsFixed(2)} '
        'not allowed, snapping to \${nearest.toStringAsFixed(2)}.',
        name: 'AppSheetScaffold',
      );
      _animateToSnap(nearest);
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
    // Track keyboard visibility for scrim and back button behavior
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardVisible = keyboardHeight > 0;
    
    if (isKeyboardVisible != _isKeyboardVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isKeyboardVisible = isKeyboardVisible;
            _scrimMode = _computeScrimMode(_currentExtent, isKeyboardVisible);
          });
        }
      });
    }
    
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final snapPoints = _sortedSnapPoints(allowedSnaps);
    final minSnap = snapPoints.first;
    final maxSnap = snapPoints.last;
    final header = _buildHeader(context, widget.sheet);
    final showsHeader = header != null;
    final scrimColor = _scrimColor();
    final isDraggingEnabled = widget.sheet.allowsDragging;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBackNavigation();
        }
      },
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
              initialChildSize: widget.sheet.defaultSnap ?? 
                  _snapForPresentation(widget.sheet.presentation),
              snap: isDraggingEnabled,
              snapSizes: isDraggingEnabled ? snapPoints : null,
              builder: (context, scrollController) {
                return AbsorbPointer(
                  absorbing: !isDraggingEnabled,
                  child: SafeArea(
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
                                    header,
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
    final scrimMode = _computeScrimMode(notification.extent, _isKeyboardVisible);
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
        'AppSheetScaffold: sheet ${widget.sheet.id} snap '
        '${presentation.name} (${nearest.toStringAsFixed(2)}).',
        name: 'AppSheetScaffold',
      );
      widget.onSnapChanged?.call(presentation, nearest);
    }
  }

  void _handleBackNavigation() {
    // Requirement B: Back priority order (strict)
    // 1. Dismiss keyboard if visible
    // 2. Apply state-specific back behavior
    
    final backBehavior = widget.sheet.backBehavior;
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    
    log(
      'AppSheetScaffold: back press, behavior=\${backBehavior.name} '
      'keyboard=\${_isKeyboardVisible} extent=\${_currentExtent.toStringAsFixed(2)}.',
      name: 'AppSheetScaffold',
    );
    
    // Priority 1: Dismiss keyboard if visible
    if (_isKeyboardVisible) {
      log('AppSheetScaffold: dismissing keyboard.', name: 'AppSheetScaffold');
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }
    
    // Apply state-specific back behavior
    switch (backBehavior) {
      case SheetBackBehavior.noop:
        log('AppSheetScaffold: back button disabled (noop).', name: 'AppSheetScaffold');
        return;
        
      case SheetBackBehavior.collapse:
        final collapseTarget = _computeCollapseTarget(allowedSnaps);
        if (_currentExtent - collapseTarget > AppSheetTokens.snapTolerance) {
          log(
            'AppSheetScaffold: collapsing to \${collapseTarget.toStringAsFixed(2)}.',
            name: 'AppSheetScaffold',
          );
          _animateToSnap(collapseTarget);
        }
        return;
        
      case SheetBackBehavior.dismissKeyboard:
        // Keyboard already dismissed above, now collapse
        final collapseTarget = _computeCollapseTarget(allowedSnaps);
        if (_currentExtent - collapseTarget > AppSheetTokens.snapTolerance) {
          log(
            'AppSheetScaffold: collapsing to \${collapseTarget.toStringAsFixed(2)}.',
            name: 'AppSheetScaffold',
          );
          _animateToSnap(collapseTarget);
        }
        return;
        
      case SheetBackBehavior.delegate:
        log('AppSheetScaffold: delegating back to controller.', name: 'AppSheetScaffold');
        widget.onBackDelegate?.call(SheetDismissed(sheetId: widget.sheet.id));
        return;
    }
  }

  void _handleScrimTap() {
    // Requirement C: Scrim tap behavior
    // 1. Dismiss keyboard if visible
    // 2. Snap to half if allowed; else peek
    
    if (_scrimMode == _SheetScrimMode.none) {
      return;
    }
    
    log(
      'AppSheetScaffold: scrim tap on sheet \${widget.sheet.id}.',
      name: 'AppSheetScaffold',
    );
    
    // Dismiss keyboard first
    FocusManager.instance.primaryFocus?.unfocus();
    
    // Then collapse
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final target = allowedSnaps.contains(AppSheetTokens.half)
        ? AppSheetTokens.half
        : allowedSnaps.contains(AppSheetTokens.peek)
            ? AppSheetTokens.peek
            : _sortedSnapPoints(allowedSnaps).first;
    
    _animateToSnap(target);
  }

  void _handleFocusChange() {
    // Requirement D: Keyboard rules (strict)
    // Only expand to full if sheet.expandsOnKeyboard is true
    
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null || !focus.hasFocus) {
      return;
    }
    
    if (!widget.sheet.expandsOnKeyboard) {
      log(
        'AppSheetScaffold: focus detected but expandsOnKeyboard=false, ignoring.',
        name: 'AppSheetScaffold',
      );
      return;
    }
    
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final target = AppSheetTokens.full;
    
    // Only expand if full is allowed and we're not already there
    if (!allowedSnaps.contains(target)) {
      log(
        'AppSheetScaffold: full snap not allowed, ignoring focus.',
        name: 'AppSheetScaffold',
      );
      return;
    }
    
    if ((_currentExtent - target).abs() <= AppSheetTokens.snapTolerance) {
      return;
    }
    
    log(
      'AppSheetScaffold: search focus detected, expanding to full.',
      name: 'AppSheetScaffold',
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

  double _computeCollapseTarget(List<double> allowedSnaps) {
    // Requirement B: "if sheet is full and half is allowed → snap to half"
    // No "full → peek" skipping when half exists
    final isAtFull = (_currentExtent - AppSheetTokens.full).abs() <= 
        AppSheetTokens.snapTolerance;
    
    if (isAtFull && allowedSnaps.contains(AppSheetTokens.half)) {
      return AppSheetTokens.half;
    }
    
    // Otherwise find the next smaller snap below current
    final sortedSnaps = _sortedSnapPoints(allowedSnaps);
    for (final snap in sortedSnaps.reversed) {
      if (snap < _currentExtent - AppSheetTokens.snapTolerance) {
        return snap;
      }
    }
    
    // If nothing below, return smallest
    return sortedSnaps.first;
  }
  
  double _findNearestAllowedSnap(double currentExtent, List<double> allowedSnaps) {
    if (allowedSnaps.isEmpty) {
      return currentExtent;
    }
    
    double nearest = allowedSnaps.first;
    double minDistance = (currentExtent - nearest).abs();
    
    for (final snap in allowedSnaps.skip(1)) {
      final distance = (currentExtent - snap).abs();
      if (distance < minDistance) {
        minDistance = distance;
        nearest = snap;
      }
    }
    
    return nearest;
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

  _SheetScrimMode _computeScrimMode(double extent, bool isKeyboardVisible) {
    // Requirement C: Scrim rules (strict)
    // Scrim visibility never derived from extent alone
    
    final scrimBehavior = widget.sheet.scrimBehavior;
    
    switch (scrimBehavior) {
      case SheetScrimBehavior.never:
        return _SheetScrimMode.none;
        
      case SheetScrimBehavior.onKeyboard:
        return isKeyboardVisible ? _SheetScrimMode.soft : _SheetScrimMode.none;
        
      case SheetScrimBehavior.onFull:
        final isAtFull = (extent - AppSheetTokens.full).abs() <= 
            AppSheetTokens.snapTolerance;
        if (isKeyboardVisible) {
          return _SheetScrimMode.soft;
        }
        return isAtFull ? _SheetScrimMode.strong : _SheetScrimMode.none;
        
      case SheetScrimBehavior.onHalfAndFull:
        final isAtHalf = (extent - AppSheetTokens.half).abs() <= 
            AppSheetTokens.snapTolerance;
        final isAtFull = (extent - AppSheetTokens.full).abs() <= 
            AppSheetTokens.snapTolerance;
        if (isKeyboardVisible) {
          return _SheetScrimMode.soft;
        }
        if (isAtFull) {
          return _SheetScrimMode.strong;
        }
        return isAtHalf ? _SheetScrimMode.soft : _SheetScrimMode.none;
    }
  }

  Color _scrimColor() {
    final base = AppColorSemantics.surface.scrim;
    switch (_scrimMode) {
      case _SheetScrimMode.none:
        return base.withValues(alpha: 0);
      case _SheetScrimMode.soft:
        return base.withValues(alpha: base.a * 0.6);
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
