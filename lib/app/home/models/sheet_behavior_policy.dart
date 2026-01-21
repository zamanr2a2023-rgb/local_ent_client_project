import '../controller/trip_ui_state.dart';
import '../../theme/sheet_sizes.dart';

/// Defines how the sheet should behave when back button is pressed
enum SheetBackBehavior {
  /// Collapse to the next smaller allowed snap point
  collapse,

  /// Dismiss keyboard if visible, otherwise collapse
  dismissKeyboard,

  /// Delegate to the controller (dispatch BackPressed event)
  delegate,

  /// No operation - back button does nothing
  noop,
}

/// Defines when scrim should be visible
enum SheetScrimBehavior {
  /// Never show scrim regardless of extent
  never,

  /// Show scrim only when keyboard is visible
  onKeyboard,

  /// Show scrim when sheet is at full extent
  onFull,

  /// Show scrim at both half and full extents
  onHalfAndFull,
}

/// Centralized policy for state-specific sheet behavior
///
/// This is the single source of truth for:
/// - Allowed snap points per state
/// - Default snap point per state
/// - Drag enablement per state
/// - Scrim visibility rules per state
/// - Keyboard expansion behavior per state
/// - Back button behavior per state
class SheetBehaviorPolicy {
  const SheetBehaviorPolicy._();

  /// Returns the allowed snap points for a given state
  /// Satisfies requirement: A. State-specific snap points (strict)
  static List<double> allowedSnapPointsFor(TripUiState state) {
    return switch (state) {
      NoActiveTrip() => [
        AppSheetSizes.peek,
        AppSheetSizes.half,
        AppSheetSizes.full,
      ],
      PickupSelectionState() => [AppSheetSizes.half, AppSheetSizes.full],
      DestinationSelectionState() => [AppSheetSizes.half, AppSheetSizes.full],
      TripPreviewState() => [AppSheetSizes.half, AppSheetSizes.full],
      RequestSubmittingState() => [AppSheetSizes.half],
      MatchingSearchingState() => [AppSheetSizes.peek, AppSheetSizes.half],
      AssignedPendingState() => [
        AppSheetSizes.peek,
        AppSheetSizes.half,
        AppSheetSizes.full,
      ],
      DriverEnRouteState() => [
        AppSheetSizes.peek,
        AppSheetSizes.half,
        AppSheetSizes.full,
      ],
      ArrivedAtPickupState() => [AppSheetSizes.half, AppSheetSizes.full],
      InTripState() => [AppSheetSizes.peek, AppSheetSizes.half],
      ArrivedDestinationState() => [AppSheetSizes.half, AppSheetSizes.full],
      FinalizationWindowState() => [AppSheetSizes.half, AppSheetSizes.full],
      CompletedReceiptState() => [AppSheetSizes.half, AppSheetSizes.full],
      CanceledState() => [AppSheetSizes.half],
      DriverCanceledState() => [AppSheetSizes.half],
      MatchFailedState() => [AppSheetSizes.half],
      RecoveryRequiredState() => [AppSheetSizes.half, AppSheetSizes.full],
    };
  }

  /// Returns the default snap point for a given state
  /// Satisfies requirement: A. State-specific snap points (strict) - default snap
  static double defaultSnapFor(TripUiState state) {
    return switch (state) {
      NoActiveTrip() => AppSheetSizes.peek,
      PickupSelectionState() => AppSheetSizes.full,
      DestinationSelectionState() => AppSheetSizes.full,
      TripPreviewState() => AppSheetSizes.half,
      RequestSubmittingState() => AppSheetSizes.half,
      MatchingSearchingState() => AppSheetSizes.half,
      AssignedPendingState() => AppSheetSizes.half,
      DriverEnRouteState() => AppSheetSizes.half,
      ArrivedAtPickupState() => AppSheetSizes.half,
      InTripState() => AppSheetSizes.peek,
      ArrivedDestinationState() => AppSheetSizes.half,
      FinalizationWindowState() => AppSheetSizes.half,
      CompletedReceiptState() => AppSheetSizes.half,
      CanceledState() => AppSheetSizes.half,
      DriverCanceledState() => AppSheetSizes.half,
      MatchFailedState() => AppSheetSizes.half,
      RecoveryRequiredState() => AppSheetSizes.half,
    };
  }

  /// Returns whether dragging is allowed for a given state
  /// Satisfies requirement: RequestSubmitting has drag disabled
  static bool allowsDraggingFor(TripUiState state) {
    return switch (state) {
      RequestSubmittingState() => false,
      MatchingSearchingState() => true,
      _ => true,
    };
  }

  /// Returns the scrim behavior for a given state
  /// Satisfies requirement: C. Scrim rules (strict)
  static SheetScrimBehavior scrimBehaviorFor(TripUiState state) {
    return switch (state) {
      NoActiveTrip() => SheetScrimBehavior.onKeyboard,
      // Search states show scrim on keyboard for better focus
      PickupSelectionState() => SheetScrimBehavior.onKeyboard,
      DestinationSelectionState() => SheetScrimBehavior.onKeyboard,

      // Preview and active trip states use scrim at full for hierarchy
      TripPreviewState() => SheetScrimBehavior.onFull,
      AssignedPendingState() => SheetScrimBehavior.onFull,
      DriverEnRouteState() => SheetScrimBehavior.onFull,
      ArrivedAtPickupState() => SheetScrimBehavior.onFull,
      ArrivedDestinationState() => SheetScrimBehavior.onFull,
      CompletedReceiptState() => SheetScrimBehavior.onFull,

      // States that need focus without scrim distraction
      InTripState() => SheetScrimBehavior.never,

      RequestSubmittingState() => SheetScrimBehavior.never,
      MatchingSearchingState() => SheetScrimBehavior.never,

      // Default: show scrim at full extent
      _ => SheetScrimBehavior.onFull,
    };
  }

  /// Returns whether keyboard focus should expand the sheet to full
  /// Satisfies requirement: D. Keyboard rules (strict) - focus-to-full for search
  static bool expandsOnKeyboardFor(TripUiState state) {
    return switch (state) {
      NoActiveTrip() => true,
      PickupSelectionState() => true,
      DestinationSelectionState() => true,
      _ => false,
    };
  }

  /// Returns the back button behavior for a given state
  /// Satisfies requirement: B. Back priority order (strict)
  static SheetBackBehavior backBehaviorFor(TripUiState state) {
    return switch (state) {
      // Search states: back should transition to previous state via controller
      PickupSelectionState() => SheetBackBehavior.delegate,
      DestinationSelectionState() => SheetBackBehavior.delegate,
      TripPreviewState() => SheetBackBehavior.delegate,

      // Loading/terminal states: back delegates to controller or collapses
      RequestSubmittingState() => SheetBackBehavior.delegate,
      MatchingSearchingState() => SheetBackBehavior.delegate,
      CanceledState() => SheetBackBehavior.delegate,
      DriverCanceledState() => SheetBackBehavior.delegate,
      MatchFailedState() => SheetBackBehavior.delegate,

      // Active trip states: collapse with keyboard awareness
      AssignedPendingState() => SheetBackBehavior.dismissKeyboard,
      DriverEnRouteState() => SheetBackBehavior.dismissKeyboard,
      ArrivedAtPickupState() => SheetBackBehavior.dismissKeyboard,
      InTripState() => SheetBackBehavior.collapse,
      ArrivedDestinationState() => SheetBackBehavior.dismissKeyboard,
      FinalizationWindowState() => SheetBackBehavior.dismissKeyboard,
      CompletedReceiptState() => SheetBackBehavior.collapse,

      // Default states
      NoActiveTrip() => SheetBackBehavior.collapse,
      RecoveryRequiredState() => SheetBackBehavior.delegate,
    };
  }

  /// Finds the nearest allowed snap point for current extent when state changes
  /// Satisfies requirement: A. If state transition makes current extent invalid,
  /// sheet must animate to nearest allowed snap
  static double findNearestAllowedSnap(
    double currentExtent,
    TripUiState newState,
  ) {
    final allowed = allowedSnapPointsFor(newState);
    if (allowed.isEmpty) {
      return defaultSnapFor(newState);
    }

    // Find the snap point with minimum distance to current extent
    double nearest = allowed.first;
    double minDistance = (currentExtent - nearest).abs();

    for (final snap in allowed.skip(1)) {
      final distance = (currentExtent - snap).abs();
      if (distance < minDistance) {
        minDistance = distance;
        nearest = snap;
      }
    }

    return nearest;
  }

  /// Determines the collapse target for back button press
  /// Satisfies requirement: B. Back priority order - collapse to half if allowed, else peek
  static double collapseTargetFor(TripUiState state, double currentExtent) {
    final allowed = allowedSnapPointsFor(state);
    if (allowed.isEmpty) {
      return defaultSnapFor(state);
    }

    // Priority: half if allowed, otherwise smallest allowed snap
    if (allowed.contains(AppSheetSizes.half)) {
      return AppSheetSizes.half;
    }

    // Find smallest allowed snap point below current extent
    final sortedAllowed = List<double>.from(allowed)..sort();
    for (final snap in sortedAllowed.reversed) {
      if (snap < currentExtent - 0.01) {
        // 0.01 tolerance
        return snap;
      }
    }

    // If nothing below, return smallest
    return sortedAllowed.first;
  }
}
