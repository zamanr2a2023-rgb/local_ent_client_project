import 'dart:developer';

import 'package:flutter/material.dart';

import '../home/models/sheet_behavior_policy.dart';
import '../home/models/sheet_model.dart';
import '../home/models/ui_event.dart';
import '../theme/app_sheet_tokens.dart';
import '../theme/radius.dart';
import '../theme/semantic/app_color_semantics.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import '../theme/typography.dart';
import 'app_surface.dart';

typedef HomeSheetContentBuilder =
    Widget Function(
      BuildContext context,
      SheetModel sheet,
      ScrollController scrollController,
    );

typedef HomeSheetSnapChanged =
    void Function(SheetPresentation presentation, double extent);

typedef HomeSheetBackDelegate = void Function(UiEvent event);

/// Callback fired when back button is pressed on sheet.
/// Returns true if back was fully handled (no further processing needed).
/// Returns false if back should be delegated to parent/controller.
typedef HomeSheetBackPressed = bool Function();

class AppSheetScaffold extends StatefulWidget {
  const AppSheetScaffold({
    super.key,
    required this.sheet,
    required this.contentBuilder,
    required this.snapPoints,
    this.onSnapChanged,
    this.onBackDelegate,
    this.onBackPressed,
    this.onSearchFocus,
  });

  final SheetModel sheet;
  final HomeSheetContentBuilder contentBuilder;
  final List<double> snapPoints;
  final HomeSheetSnapChanged? onSnapChanged;
  final HomeSheetBackDelegate? onBackDelegate;

  /// Called when back button is pressed on sheet.
  /// Scaffold will attempt to handle full→half collapse internally.
  /// Returns true if back was handled, false if should be delegated to controller.
  final HomeSheetBackPressed? onBackPressed;

  /// Called when a search field gains focus.
  /// Scaffold will expand to full if allowed by allowedSnapPoints.
  final VoidCallback? onSearchFocus;

  @override
  State<AppSheetScaffold> createState() => _AppSheetScaffoldState();
}

class _AppSheetScaffoldState extends State<AppSheetScaffold> {
  late final DraggableScrollableController _controller;
  late double _lastSnapPoint;
  double _currentExtent = AppSheetTokens.collapsed;
  late double _currentSnap; // Tracks settled snap point for intent-driven scrim
  _SheetScrimMode _scrimMode = _SheetScrimMode.none;
  bool _isKeyboardVisible = false;

  double get currentExtent => _currentExtent;

  @override
  void initState() {
    super.initState();
    _controller = DraggableScrollableController();
    final initialSnap =
        widget.sheet.defaultSnap ??
        _snapForPresentation(widget.sheet.presentation);
    _currentExtent = initialSnap;
    _lastSnapPoint = initialSnap;
    _currentSnap = initialSnap;
    _scrimMode = _computeScrimMode(_currentSnap, false);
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
      final targetSnap =
          widget.sheet.defaultSnap ??
          _snapForPresentation(widget.sheet.presentation);

      log(
        'AppSheetScaffold: sheet change ${oldWidget.sheet.id} → ${widget.sheet.id}, '
        'snap ${targetSnap.toStringAsFixed(2)}.',
        name: 'AppSheetScaffold',
      );
      _animateToSnap(targetSnap);
    }

    // Requirement A: Validate current extent against allowed snap points
    // If state transition makes current extent invalid, snap to nearest allowed
    _validateExtentOrCorrect();
  }

  /// Check if a snap point is allowed for the current state
  bool _isSnapAllowed(double snap) {
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    return allowedSnaps.any(
      (allowed) => (snap - allowed).abs() <= AppSheetTokens.snapTolerance,
    );
  }

  /// Assert that snap point is allowed (fails in debug if not)
  void _assertSnapIsAllowed(double snap, String context) {
    assert(
      _isSnapAllowed(snap),
      'Sheet state-specific snap enforcement: '
      'Attempted snap to ${snap.toStringAsFixed(2)} '
      'not in allowed snaps ${{(widget.sheet.allowedSnapPoints ?? widget.snapPoints).map((s) => s.toStringAsFixed(2)).join(", ")}} ($context)',
    );
  }

  /// Validate current extent against allowed snaps, auto-correct if invalid
  void _validateExtentOrCorrect() {
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final isCurrentExtentAllowed = allowedSnaps.any(
      (snap) => (_currentExtent - snap).abs() <= AppSheetTokens.snapTolerance,
    );

    if (!isCurrentExtentAllowed) {
      final nearest = _findNearestAllowedSnap(_currentExtent, allowedSnaps);
      log(
        'AppSheetScaffold: [ENFORCEMENT] Extent ${_currentExtent.toStringAsFixed(2)} '
        'not in allowed snaps [${allowedSnaps.map((s) => s.toStringAsFixed(2)).join(", ")}]. '
        'Auto-correcting to ${nearest.toStringAsFixed(2)}.',
        name: 'AppSheetScaffold',
      );
      _animateToSnap(nearest);
    }
  }

  @override
  void dispose() {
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
            _scrimMode = _computeScrimMode(_currentSnap, isKeyboardVisible);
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

    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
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
                  child: ColoredBox(color: scrimColor),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: NotificationListener<DraggableScrollableNotification>(
              onNotification: _handleSheetNotification,
              child: DraggableScrollableSheet(
                controller: _controller,
                minChildSize: minSnap,
                maxChildSize: maxSnap,
                initialChildSize:
                    widget.sheet.defaultSnap ??
                    _snapForPresentation(widget.sheet.presentation),
                snap: isDraggingEnabled,
                snapSizes: isDraggingEnabled ? snapPoints : null,
                builder: (context, scrollController) {
                  return SizedBox.expand(
                    child: AbsorbPointer(
                      absorbing: !isDraggingEnabled,
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacingSemantics.gapStack,
                            vertical: AppSpacingSemantics.gapInline,
                          ),
                          child: AnimatedPadding(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.of(context).viewInsets.bottom,
                            ),
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            child: AppSurface(
                              elevation: AppSurfaceElevation.raised,
                              radius: AppSurfaceRadius.sheet,
                              variant: AppSurfaceVariant.overlay,
                              border: AppSurfaceBorder.subtle,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 300,
                                ),
                                child: ClipRect(
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      final hasEnoughHeight =
                                          constraints.maxHeight > 20;
                                      return Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (hasEnoughHeight) ...[
                                            SizedBox(
                                              height: AppSpacingSemantics
                                                  .gapCompact,
                                            ),
                                            _SheetHandle(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.outlineVariant,
                                            ),
                                            SizedBox(
                                              height:
                                                  AppSpacingSemantics.gapStack,
                                            ),
                                          ],
                                          Expanded(
                                            child: SingleChildScrollView(
                                              controller: scrollController,
                                              physics:
                                                  const ClampingScrollPhysics(),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  if (showsHeader) ...[
                                                    header,
                                                    SizedBox(
                                                      height:
                                                          AppSpacingSemantics
                                                              .gapSection,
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
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Handle back button press on the sheet.
  /// Returns true if back was fully handled (full→half collapse).
  /// Returns false if back should be delegated to parent/controller.
  ///
  /// Requirement B: Back priority order (strict)
  /// This method handles: noop, delegate, and full → half collapse (if allowed).
  /// Keyboard dismissal and further delegation remain caller responsibilities.
  bool handleBackPress() {
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final backBehavior = widget.sheet.backBehavior;

    log(
      'AppSheetScaffold: back press, sheet=${widget.sheet.id} '
      'extent=${_currentExtent.toStringAsFixed(2)} '
      'behavior=${backBehavior.name}.',
      name: 'AppSheetScaffold',
    );

    if (backBehavior == SheetBackBehavior.noop) {
      log(
        'AppSheetScaffold: back press ignored (noop).',
        name: 'AppSheetScaffold',
      );
      return true;
    }

    if (backBehavior == SheetBackBehavior.delegate) {
      log('AppSheetScaffold: back press delegated.', name: 'AppSheetScaffold');
      return false;
    }

    // Only handle full → half collapse internally
    // Everything else (noop, collapse to smaller, delegate) is caller's responsibility
    final isAtFull =
        (_currentExtent - AppSheetTokens.full).abs() <=
        AppSheetTokens.snapTolerance;

    if (isAtFull && allowedSnaps.contains(AppSheetTokens.half)) {
      log(
        'AppSheetScaffold: collapsing full → half.',
        name: 'AppSheetScaffold',
      );
      _animateToSnap(AppSheetTokens.half);
      return true; // Back was handled
    }

    // Back not handled by sheet; caller should delegate to controller
    return false;
  }

  bool collapseTo(double target) {
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final isTargetAllowed = allowedSnaps.contains(target);
    final isAtTarget =
        (_currentExtent - target).abs() <= AppSheetTokens.snapTolerance;

    if (!isTargetAllowed) {
      log(
        'AppSheetScaffold: [DENIED] collapse target '
        '${target.toStringAsFixed(2)} not in allowed snaps '
        '[${allowedSnaps.map((snap) => snap.toStringAsFixed(2)).join(", ")}].',
        name: 'AppSheetScaffold',
      );
      return false;
    }

    if (isAtTarget) {
      log(
        'AppSheetScaffold: collapse target already reached '
        '(${target.toStringAsFixed(2)}).',
        name: 'AppSheetScaffold',
      );
      return true;
    }

    if (_currentExtent < target - AppSheetTokens.snapTolerance) {
      log(
        'AppSheetScaffold: collapse target '
        '${target.toStringAsFixed(2)} ignored (current extent '
        '${_currentExtent.toStringAsFixed(2)} is below target).',
        name: 'AppSheetScaffold',
      );
      return false;
    }

    log(
      'AppSheetScaffold: collapsing to '
      '${target.toStringAsFixed(2)} from '
      '${_currentExtent.toStringAsFixed(2)}.',
      name: 'AppSheetScaffold',
    );
    _animateToSnap(target);
    return true;
  }

  bool _handleSheetNotification(DraggableScrollableNotification notification) {
    _currentExtent = notification.extent;

    // Detect if sheet has settled at a snap point
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    double? settledSnap;
    for (final snap in allowedSnaps) {
      if ((notification.extent - snap).abs() <= AppSheetTokens.snapTolerance) {
        settledSnap = snap;
        break;
      }
    }

    // Update scrim only when snap point changes (intent-driven)
    if (settledSnap != null && settledSnap != _currentSnap) {
      final scrimMode = _computeScrimMode(settledSnap, _isKeyboardVisible);
      setState(() {
        _currentSnap = settledSnap!;
        _scrimMode = scrimMode;
      });
    }

    // Requirement A: Enforce state-specific snap points
    // When user drags, validate closest snap is allowed
    final closest = _closestSnapForDrag(notification.extent);
    _assertSnapIsAllowed(closest, 'drag end');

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

  /// Attempts to expand sheet to full when a search field gains focus.
  /// Only expands if:
  /// - Full snap is allowed in current state's allowedSnapPoints
  /// - Sheet is not already at full
  ///
  /// Called by search field widgets via onSearchFocus callback.
  void expandToFullOnSearchFocus() {
    if (!widget.sheet.expandsOnKeyboard) {
      log(
        'AppSheetScaffold: search focus ignored (expandsOnKeyboard=false).',
        name: 'AppSheetScaffold',
      );
      return;
    }
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final target = AppSheetTokens.full;

    // Only expand if full is allowed
    if (!allowedSnaps.contains(target)) {
      log(
        'AppSheetScaffold: search focus detected but full not allowed in state \${widget.sheet.id}, ignoring.',
        name: 'AppSheetScaffold',
      );
      return;
    }

    // Don't animate if already at full
    if ((_currentExtent - target).abs() <= AppSheetTokens.snapTolerance) {
      return;
    }

    log(
      'AppSheetScaffold: search focus detected, expanding to full.',
      name: 'AppSheetScaffold',
    );
    _animateToSnap(target);
  }

  void expandToNextAllowedSnap() {
    final allowedSnaps = _sortedSnapPoints(
      widget.sheet.allowedSnapPoints ?? widget.snapPoints,
    );
    final current = _currentExtent;
    final target = allowedSnaps.firstWhere(
      (snap) => snap > current + AppSheetTokens.snapTolerance,
      orElse: () => allowedSnaps.last,
    );
    if ((current - target).abs() <= AppSheetTokens.snapTolerance) {
      return;
    }
    log(
      'AppSheetScaffold: expanding to next snap '
      '${target.toStringAsFixed(2)} from '
      '${current.toStringAsFixed(2)}.',
      name: 'AppSheetScaffold',
    );
    _animateToSnap(target);
  }

  void _animateToSnap(double target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.isAttached) {
        return;
      }
      _controller
          .animateTo(
            target,
            duration: AppSheetTokens.snapAnimationDuration,
            curve: AppSheetTokens.snapAnimationCurve,
          )
          .then((_) {
            // Update settled snap and scrim after animation completes
            if (mounted) {
              setState(() {
                _currentSnap = target;
                _scrimMode = _computeScrimMode(target, _isKeyboardVisible);
              });
            }
          });
    });
  }

  double _findNearestAllowedSnap(
    double currentExtent,
    List<double> allowedSnaps,
  ) {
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

  /// Find closest snap that respects state-specific allowed snaps
  /// Enforces Requirement A: snap points must be from allowed list
  /// Logs when user attempts to drag to disallowed snap points
  double _closestSnapForDrag(double extent) {
    final allowedSnaps = widget.sheet.allowedSnapPoints ?? widget.snapPoints;
    final allSnaps = _sortedSnapPoints(widget.snapPoints);

    // First, try to find closest among allowed snaps
    double? closestAllowed;
    double minDistanceAllowed = double.infinity;

    for (final allowed in allowedSnaps) {
      final distance = (extent - allowed).abs();
      if (distance < minDistanceAllowed) {
        minDistanceAllowed = distance;
        closestAllowed = allowed;
      }
    }

    // If we found an allowed snap within snap tolerance, use it
    if (closestAllowed != null &&
        minDistanceAllowed <= AppSheetTokens.snapTolerance) {
      return closestAllowed;
    }

    // If snap attempt was toward disallowed snap, log violation and use nearest allowed
    if (closestAllowed != null) {
      final attemptedSnap = allSnaps.reduce((a, b) {
        final aDelta = (extent - a).abs();
        final bDelta = (extent - b).abs();
        return bDelta < aDelta ? b : a;
      });

      if (!_isSnapAllowed(attemptedSnap)) {
        log(
          'AppSheetScaffold: [DENIED] User drag attempted snap to '
          '${attemptedSnap.toStringAsFixed(2)} (not allowed). '
          'Snapping to nearest allowed: ${closestAllowed.toStringAsFixed(2)}.',
          name: 'AppSheetScaffold',
        );
      }
      return closestAllowed;
    }

    // Fallback: this shouldn't happen, but return smallest allowed
    return allowedSnaps.reduce((a, b) => a < b ? a : b);
  }

  double _closestSnap(double extent) {
    final snapPoints = _sortedSnapPoints(widget.snapPoints);
    return snapPoints.reduce((closest, candidate) {
      final closestDelta = (extent - closest).abs();
      final candidateDelta = (extent - candidate).abs();
      return candidateDelta < closestDelta ? candidate : closest;
    });
  }

  List<double> _sortedSnapPoints(List<double> snapPoints) {
    final sorted = List<double>.from(snapPoints)..sort();
    return sorted;
  }

  /// Computes the current scrim mode based on settled snap point and keyboard state.
  ///
  /// Intent-driven scrim behavior:
  /// - Scrim shows for keyboard visibility or specific snap points
  /// - Dragging does NOT trigger scrim (only settled positions)
  ///
  /// Scrim behavior depends on the configured [SheetScrimBehavior]:
  /// - [SheetScrimBehavior.never]: No scrim
  /// - [SheetScrimBehavior.onKeyboard]: Soft scrim when keyboard visible
  /// - [SheetScrimBehavior.onFull]: Strong scrim only when settled at full
  /// - [SheetScrimBehavior.onHalfAndFull]: Strong scrim at full, soft at half
  _SheetScrimMode _computeScrimMode(
    double currentSnap,
    bool isKeyboardVisible,
  ) {
    final scrimBehavior = widget.sheet.scrimBehavior;
    final isAtFull =
        (currentSnap - AppSheetTokens.full).abs() <=
        AppSheetTokens.snapTolerance;
    final isAtHalf =
        (currentSnap - AppSheetTokens.half).abs() <=
        AppSheetTokens.snapTolerance;
    final _SheetScrimMode mode;

    switch (scrimBehavior) {
      case SheetScrimBehavior.never:
        mode = _SheetScrimMode.none;
        break;

      case SheetScrimBehavior.onKeyboard:
        mode = isKeyboardVisible ? _SheetScrimMode.soft : _SheetScrimMode.none;
        break;

      case SheetScrimBehavior.onFull:
        mode = isAtFull ? _SheetScrimMode.strong : _SheetScrimMode.none;
        break;

      case SheetScrimBehavior.onHalfAndFull:
        // Show strong scrim at full, soft at half
        if (isAtFull) {
          mode = _SheetScrimMode.strong;
          break;
        }
        if (isAtHalf) {
          mode = _SheetScrimMode.soft;
          break;
        }
        mode = _SheetScrimMode.none;
        break;
    }

    log(
      'AppSheetScaffold: scrim compute sheet=${widget.sheet.id} '
      'state=${widget.sheet.presentation.name} '
      'keyboardVisible=$isKeyboardVisible '
      'snap=${currentSnap.toStringAsFixed(2)} '
      'visible=${mode != _SheetScrimMode.none}.',
      name: 'AppSheetScaffold',
    );
    return mode;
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
      padding: EdgeInsets.symmetric(horizontal: AppSpacingSemantics.gapSection),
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
      height: AppSpacingSemantics.gapCompact,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }
}
