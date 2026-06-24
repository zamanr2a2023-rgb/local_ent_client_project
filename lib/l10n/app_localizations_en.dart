// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Local Transport';

  @override
  String get appShellTitle => 'Local Transport';

  @override
  String get appShellSubtitle =>
      'Your mobility center, simple and predictable.';

  @override
  String get appShellPrimaryAction => 'Open summary';

  @override
  String get appShellSecondaryText =>
      'Whenever you need, use the summary to follow the next trip.';

  @override
  String get welcomeSheetTitle => 'Welcome to Local Transport';

  @override
  String get welcomeSheetDescription =>
      'Plan trips with confidence and keep track of everything in one place.';

  @override
  String get welcomeSheetPrimaryAction => 'Continue';

  @override
  String get authLoadingMessage => 'Preparing your area...';

  @override
  String get authErrorTitle => 'Couldn\'t continue.';

  @override
  String get authErrorDescription =>
      'Check the connection and try again to load the profile.';

  @override
  String get authErrorRetry => 'Try again';

  @override
  String get profileMissingTitle => 'Missing profile';

  @override
  String get profileMissingDescription =>
      'We didn\'t find your profile. Without it it is not possible to continue.';

  @override
  String get profileMissingStepOne =>
      'Confirm with support that your profile has been created.';

  @override
  String get profileMissingStepTwo =>
      'If you have just created your account, wait a few minutes and try again.';

  @override
  String get profileMissingStepThree =>
      'If the problem persists, log out and log in again.';

  @override
  String get profileMissingPrimaryAction => 'Sign out';

  @override
  String get profileMissingSecondaryAction => 'Try again';

  @override
  String get clientHomeTitle => 'Customer area';

  @override
  String get clientHomeHeadline => 'Welcome back.';

  @override
  String get clientHomeBody =>
      'Here you will find your current trip, balance and main shortcuts.';

  @override
  String clientDashboardGreeting(Object clientName) {
    return 'Hello, $clientName.';
  }

  @override
  String get clientDashboardGreetingFallbackName => 'customer';

  @override
  String get clientDashboardBalanceLabel => 'Current balance';

  @override
  String get clientDashboardBalanceLoading => 'Loading balance...';

  @override
  String get clientDashboardBalanceEmpty => 'No registered balance.';

  @override
  String get clientDashboardBalanceError => 'Unable to load balance.';

  @override
  String get clientDashboardBalanceRetry => 'Try again';

  @override
  String get clientDashboardPrimaryCta => 'Where to?';

  @override
  String get clientDashboardTripsCta => 'My trips';

  @override
  String get clientDashboardScheduleTitle => 'Book trip';

  @override
  String get clientDashboardDebtWarningTitle => 'Debt limit reached';

  @override
  String get clientDashboardDebtWarningDescription =>
      'Adjust the balance to request a new trip.';

  @override
  String get clientDashboardCurrentTripTitle => 'Current trip';

  @override
  String get clientDashboardCurrentTripEmpty => 'No trip underway.';

  @override
  String get clientDashboardCurrentTripPickupLabel => 'Collection';

  @override
  String get clientDashboardCurrentTripDestinationLabel => 'Destination';

  @override
  String get clientDashboardCurrentTripStatusRequested => 'Request created';

  @override
  String get clientDashboardCurrentTripStatusDriverAssigned =>
      'Driver assigned';

  @override
  String get clientDashboardCurrentTripStatusDriverAccepted =>
      'Driver accepted';

  @override
  String get clientDashboardCurrentTripStatusDriverDeclined =>
      'Driver declined';

  @override
  String get clientDashboardCurrentTripStatusDriverEnRoute =>
      'Driver on the way';

  @override
  String get clientDashboardCurrentTripStatusDriverArrived => 'Driver arrived';

  @override
  String get clientDashboardCurrentTripStatusInTrip => 'Trip in progress';

  @override
  String get clientDashboardCurrentTripStatusArrivedDestination =>
      'Arrived at destination';

  @override
  String get clientDashboardCurrentTripStatusExtensionWindow =>
      'Extension window active';

  @override
  String get clientDashboardCurrentTripStatusCancelledByClient =>
      'Cancelled by client';

  @override
  String get clientDashboardCurrentTripStatusCancelledByDriver =>
      'Cancelled by driver';

  @override
  String get clientDashboardCurrentTripStatusNoShow => 'Client did not show';

  @override
  String get clientDashboardCurrentTripStatusCompleted => 'Trip completed';

  @override
  String get clientDashboardCurrentTripStatusChargeApplied => 'Charge applied';

  @override
  String get clientDashboardCurrentTripStatusNoDriversAvailable =>
      'No drivers available';

  @override
  String get clientTripsTitle => 'Trips';

  @override
  String get clientTripsFiltersTitle => 'Filters';

  @override
  String get clientTripsFilterAll => 'All';

  @override
  String get clientTripsFilterUpcoming => 'Upcoming';

  @override
  String get clientTripsFilterCurrent => 'In progress';

  @override
  String get clientTripsFilterCompleted => 'Completed';

  @override
  String get clientTripsFilterDateRange => 'Select dates';

  @override
  String get clientTripsFilterClearDates => 'Clear';

  @override
  String get clientTripsSectionUpcoming => 'Upcoming';

  @override
  String get clientTripsSectionCurrent => 'In progress';

  @override
  String get clientTripsSectionCompleted => 'Completed';

  @override
  String get clientTripsFinalCostLabel => 'Final cost';

  @override
  String get clientTripsDateUnknown => 'Date unavailable';

  @override
  String get clientTripsEmptyTitle => 'No trips yet';

  @override
  String get clientTripsEmptyBody =>
      'Your trip history will appear here once trips exist.';

  @override
  String get clientTripsPickupLabel => 'Pickup';

  @override
  String get clientTripsDestinationLabel => 'Destination';

  @override
  String get clientTripPickupTitle => 'Pickup location';

  @override
  String get clientTripPickupBackToMapTooltip => 'Back to map';

  @override
  String get clientTripPickupEditManuallyTooltip => 'Edit pickup manually';

  @override
  String get clientTripPickupPreparingTitle => 'Preparing pickup';

  @override
  String get clientTripPickupPreparingMessage =>
      'Getting your current location to suggest a pickup point.';

  @override
  String get clientTripPickupRetry => 'Try again';

  @override
  String get clientTripPickupSearchLabel => 'Where is the pickup?';

  @override
  String get clientTripLocationSearchHint => 'Type the address or place';

  @override
  String get clientTripPickupEmptyMessage => 'Enter the pickup to get started.';

  @override
  String get clientTripLocationPermissionDenied =>
      'Location permission denied.';

  @override
  String get clientTripPickupConfirmLabel => 'Confirm pickup';

  @override
  String get clientTripPickupCurrentLocationLabel => 'Your current position';

  @override
  String get clientTripDestinationTitle => 'Destination';

  @override
  String get clientTripDestinationSearchLabel => 'Where are we going?';

  @override
  String get clientTripRecentDestinationsTitle => 'Destination suggestions';

  @override
  String get clientTripDestinationEmptyMessage =>
      'Enter a destination to get started.';

  @override
  String get clientTripDestinationConfirmLabel => 'Confirm destination';

  @override
  String get clientTripTransportTitle => 'Transport type';

  @override
  String get clientTripTransportSelectionTitle => 'Choose transport type';

  @override
  String get clientTripTransportSelectionDescription =>
      'The price will be adjusted based on the selected type.';

  @override
  String get clientTripTransportContinue => 'Continue';

  @override
  String get clientTripPreviewTitle => 'Trip preview';

  @override
  String get clientTripPreviewSummaryTitle => 'Trip summary';

  @override
  String get clientTripPreviewCalculating => 'To be calculated';

  @override
  String get clientTripPreviewPriceLabel => 'Total estimated price';

  @override
  String get clientTripPreviewTransportTypeLabel => 'Type of transport';

  @override
  String get clientTripPreviewDistanceLabel => 'Estimated distance';

  @override
  String get clientTripPreviewEtaLabel => 'Estimated duration';

  @override
  String get clientTripPreviewTransportTypeUnset => 'Type to be defined';

  @override
  String get clientTripPreviewPickupUnset => 'Collection to be defined';

  @override
  String get clientTripPreviewDestinationUnset => 'Destination to be defined';

  @override
  String get clientTripPreviewEstimationContext =>
      'Estimate based on suggested route.';

  @override
  String get clientTripPreviewRequestTimeLabel => 'Order time';

  @override
  String get clientTripPreviewRecalculate => 'Recalculate';

  @override
  String get clientTripPreviewConfirm => 'Confirm travel request';

  @override
  String get clientTripPreviewMapLoading => 'Loading route…';

  @override
  String get clientTripPreviewMapMissingData =>
      'Confirm the pickup and destination to see the map.';

  @override
  String get clientTripPreviewMapNoKey =>
      'Map unavailable without Google Maps key.';

  @override
  String get clientTripPreviewMultiplierFallback => 'Dynamic adjustment';

  @override
  String get clientTripPreviewMultiplierHoliday => 'Holiday';

  @override
  String get clientTripPreviewMultiplierTimeRange => 'Time slot';

  @override
  String clientTripPreviewMultiplierBadge(Object reason, Object multiplier) {
    return 'Price adjusted by $reason (×$multiplier)';
  }

  @override
  String get clientTripPreviewPriceDetailsToggle => 'See price detail';

  @override
  String get clientTripPreviewPriceBase => 'Base rate for selected type';

  @override
  String get clientTripPreviewPriceSubtotal => 'Subtotal';

  @override
  String clientTripPreviewPriceMultiplierAdjustment(
    Object reason,
    Object multiplier,
  ) {
    return 'Adjust to price by $reason (×$multiplier)';
  }

  @override
  String get clientTripPreviewPriceTotal => 'Estimated total';

  @override
  String get clientTripPreviewPriceWaitingHint =>
      'Wait: 0 min (not included in the estimate).';

  @override
  String get clientTripPreviewPricePenaltiesHint =>
      'Penalties: 0 (applied only in specific cases).';

  @override
  String get clientTripPreviewPriceFooterDisclaimer =>
      'The final price may vary depending on traffic, route and waiting time.';

  @override
  String clientTripPreviewDistanceValue(Object distanceKm) {
    return '$distanceKm km';
  }

  @override
  String clientTripPreviewEtaValue(Object minutes) {
    return '$minutes min';
  }

  @override
  String clientTripPreviewRequestTimeToday(Object time) {
    return 'Today, $time';
  }

  @override
  String clientTripPreviewRequestTimeDate(Object time) {
    return '$time';
  }

  @override
  String clientTripPreviewUpdatedAgo(int minutes) {
    return 'Updated $minutes min ago';
  }

  @override
  String clientTripPreviewPriceDistanceWithKm(Object distanceKm) {
    return 'Distance ($distanceKm km)';
  }

  @override
  String clientTripPreviewPriceDistanceFormula(
    Object distanceKm,
    Object perKm,
  ) {
    return 'Distance ($distanceKm km × $perKm/km)';
  }

  @override
  String get clientTripDetailTitle => 'Trip details';

  @override
  String get clientTripDetailMissingTitle => 'Trip unavailable';

  @override
  String get clientTripDetailMissingBody => 'This trip could not be found.';

  @override
  String get clientTripDetailError => 'The trip could not be loaded.';

  @override
  String get clientTripDetailMapTitle => 'Trip map';

  @override
  String get clientTripDetailMapUnavailable =>
      'Map unavailable without Google Maps key.';

  @override
  String get clientTripDetailMapLoading => 'Loading route…';

  @override
  String get clientTripDetailMapEmpty => 'Route unavailable for this trip.';

  @override
  String get clientTripDetailMapError => 'Unable to load the map.';

  @override
  String get clientTripDetailTimelineTitle => 'Timeline';

  @override
  String get clientTripDetailTimelineLoading => 'Loading events…';

  @override
  String get clientTripDetailTimelineEmpty => 'No events registered.';

  @override
  String get clientTripDetailTimelineError => 'Unable to load timeline.';

  @override
  String get clientTripDetailReceiptTitle => 'Receipt';

  @override
  String get clientTripDetailReceiptNoMetering =>
      'Measurement details unavailable.';

  @override
  String get clientTripDetailReceiptBase => 'Base';

  @override
  String get clientTripDetailReceiptDistance => 'Distance';

  @override
  String get clientTripDetailReceiptTime => 'Time';

  @override
  String get clientTripDetailReceiptWaiting => 'Wait';

  @override
  String get clientTripDetailReceiptPenalties => 'Penalties';

  @override
  String get clientTripDetailReceiptSurcharge => 'Manual surcharge';

  @override
  String get clientTripDetailReceiptMultiplier => 'Dynamic adjustment';

  @override
  String get clientTripDetailReceiptSubtotal => 'Subtotal';

  @override
  String get clientTripDetailReceiptDiscount => 'Discount';

  @override
  String get clientTripDetailReceiptTotal => 'Total';

  @override
  String get clientTripDetailReceiptExportAction => 'Export PDF';

  @override
  String get clientTripDetailReceiptExportError => 'Unable to export receipt.';

  @override
  String get clientTripDetailReceiptReferenceLabel => 'Trip reference';

  @override
  String get clientTripDetailChargedTitle => 'Charge';

  @override
  String get clientTripDetailChargedAmountLabel => 'Total charged';

  @override
  String get clientTripDetailBalanceUpdatedLabel => 'Balance after billing';

  @override
  String get clientTripDetailBalanceLoading => 'Calculating balance…';

  @override
  String get clientTripDetailBalanceUnavailable => 'Unavailable balance';

  @override
  String get clientTripDriverInfoTitle => 'Driver information';

  @override
  String get clientTripDriverInfoUnavailable => 'Unavailable';

  @override
  String clientTripDriverName(Object name) {
    return 'Driver: $name';
  }

  @override
  String clientTripDriverVehicle(Object vehicle) {
    return 'Vehicle: $vehicle';
  }

  @override
  String clientTripDriverPlate(Object plate) {
    return 'Registration: $plate';
  }

  @override
  String clientTripDriverPhone(Object phone) {
    return 'Contact: $phone';
  }

  @override
  String get clientTripCurrentDriverInfoAction => 'View driver details';

  @override
  String get clientTripRatingTitle => 'Rate trip';

  @override
  String get clientTripRatingDescription =>
      'How was your experience with the driver?';

  @override
  String get clientTripRatingFeedbackLabel => 'Comment (optional)';

  @override
  String get clientTripRatingFeedbackHint =>
      'Share what went well or what we can improve.';

  @override
  String get clientTripRatingSubmit => 'Submit review';

  @override
  String get clientTripRatingSubmitting => 'Sending review...';

  @override
  String get clientTripRatingSuccess => 'Review sent. Thanks!';

  @override
  String get clientTripRatingMissing => 'Select a rating before submitting.';

  @override
  String get clientTripRatingInvalid =>
      'The review must be between 1 and 5 stars.';

  @override
  String get clientTripRatingClientMissing =>
      'Unable to associate customer with review.';

  @override
  String get clientTripRatingError => 'Unable to send review. Try again.';

  @override
  String get clientTripRatingSummaryTitle => 'Review sent';

  @override
  String get adminDriverRatingsTitle => 'Driver reviews';

  @override
  String adminDriverRatingsSubtitle(Object driverName) {
    return 'Summary for $driverName';
  }

  @override
  String get adminDriverRatingsLoading => 'Loading reviews...';

  @override
  String get adminDriverRatingsError => 'Unable to load reviews.';

  @override
  String get adminDriverRatingsEmpty => 'No reviews registered.';

  @override
  String adminDriverRatingsAverage(Object average) {
    return 'Average: $average ★';
  }

  @override
  String adminDriverRatingsCount(Object count) {
    return '$count reviews';
  }

  @override
  String get adminDriverRatingsDateUnavailable => 'Date unavailable';

  @override
  String adminDriverRatingsClient(Object clientName) {
    return 'Client: $clientName';
  }

  @override
  String get adminDriverRatingsClientUnknown => 'Client unavailable';

  @override
  String get adminDriverRatingsTripDetailUnavailable =>
      'Detail unavailable for this review.';

  @override
  String get adminDriverRatingsAction => 'See reviews';

  @override
  String get tripPaymentPendingTitle => 'Pending payment';

  @override
  String get tripPaymentPendingMessage =>
      'We are processing the payment. Once completed, the receipt will be available.';

  @override
  String get tripPaymentFailedTitle => 'Payment failed';

  @override
  String get tripPaymentFailedMessage =>
      'We were unable to complete payment for this trip. Try again or contact support.';

  @override
  String get tripPaymentRetryAction => 'Try again';

  @override
  String get tripPaymentRetryFailed =>
      'Unable to resend payment. Please try again.';

  @override
  String get tripRequestTitle => 'Travel request';

  @override
  String get tripRequestLoading => 'Creating travel request...';

  @override
  String get tripRequestPendingDriver => 'Looking for your driver...';

  @override
  String get tripRequestWaitingTitle => 'Driver assignment';

  @override
  String get tripRequestDriverAssigned =>
      'Assigned driver. Awaiting confirmation.';

  @override
  String get tripRequestDriverDeclined =>
      'The driver refused the request. Looking for another driver...';

  @override
  String get tripRequestNoDriversAvailable =>
      'Request refused — no drivers available.';

  @override
  String get tripRequestWaitingUpdate => 'Updating order status...';

  @override
  String get tripRequestWaitingDriverInfoTitle => 'Assigned driver (pending)';

  @override
  String get tripRequestWaitingDriverNameLabel => 'Driver:';

  @override
  String get tripRequestWaitingVehicleLabel => 'Car:';

  @override
  String get tripRequestWaitingDriverPhoneLabel => 'Contact:';

  @override
  String get tripRequestCancelSearch => 'Cancel order';

  @override
  String get tripRequestCancelHint =>
      'You can cancel free of charge until the order is accepted.';

  @override
  String get tripRequestCancelTitle => 'Cancel travel request?';

  @override
  String get tripRequestCancelDescription =>
      'Let\'s stop the driver search and return to the preview.';

  @override
  String get tripRequestCancelKeep => 'Keep order';

  @override
  String get tripRequestCancelConfirm => 'Cancel';

  @override
  String get tripRequestCancelError => 'Unable to cancel the order. Try again.';

  @override
  String get tripRequestSuccess =>
      'Calling the driver. You can now follow the journey.';

  @override
  String get tripRequestError => 'Unable to create order. Try again.';

  @override
  String get tripRequestMissingData => 'Confirm trip details to continue.';

  @override
  String get tripRequestInsufficientFunds =>
      'Insufficient balance to request this trip.';

  @override
  String tripRequestLimitExceededDetailed(
    Object balanceBefore,
    Object debitAmount,
    Object creditLimit,
    Object balanceAfter,
  ) {
    return 'Insufficient balance to complete the order. Current balance: $balanceBefore. Estimate: $debitAmount. Credit limit: $creditLimit. Balance after debit: $balanceAfter.';
  }

  @override
  String get tripRequestFailureDialogTitle => 'Could not request the trip';

  @override
  String tripRequestFailureDialogBody(Object reason) {
    return '$reason\n\nIf you need help, contact support.';
  }

  @override
  String tripRequestFailureDialogBodyWithPhone(Object reason, Object phone) {
    return '$reason\n\nIf you need help, contact support at $phone.';
  }

  @override
  String get tripRequestNoDrivers =>
      'There are no drivers available at this time.';

  @override
  String get tripRequestRetry => 'Try again';

  @override
  String get tripRequestTrackTrip => 'Track trip';

  @override
  String get driverHomeTitle => 'Driver\'s area';

  @override
  String get driverHomeHeadline => 'Ready to get started?';

  @override
  String get driverHomeBody => 'Check upcoming routes and collection status.';

  @override
  String get driverHomeGoToDashboard => 'Go to dashboard';

  @override
  String get driverHomeGoToActiveTrip => 'Return to active travel';

  @override
  String get driverAvailabilityTitle => 'Availability';

  @override
  String get driverAvailabilityAvailable => 'Available';

  @override
  String get driverAvailabilityOffline => 'Offline';

  @override
  String get driverAvailabilityActiveHint =>
      'The location will be shared with the center.';

  @override
  String get driverAvailabilityInactiveHint => 'Activate to receive new trips.';

  @override
  String get driverAvailabilityUpdating => 'Updating availability...';

  @override
  String get driverAvailabilityMissingDriverId =>
      'Sign in to activate availability.';

  @override
  String get driverAvailabilityLoadError => 'Unable to load driver status.';

  @override
  String get driverAvailabilityUpdateError => 'Unable to update availability.';

  @override
  String get driverAvailabilityLocationError =>
      'Unable to start location sharing.';

  @override
  String get driverNoActiveTripTitle => 'No active travel';

  @override
  String get driverNoActiveTripBody =>
      'As soon as there is a trip assigned, it will appear here.';

  @override
  String get driverIncomingRequestTitle => 'Collection request';

  @override
  String get driverIncomingRequestPickupLabel => 'Collection location';

  @override
  String get driverIncomingRequestDestinationLabel => 'Destination';

  @override
  String get driverIncomingRequestRouteLabel => 'Route Estimation';

  @override
  String get driverIncomingRequestRouteLoading => 'Calculating estimate...';

  @override
  String driverIncomingRequestRouteEstimate(Object distance, Object duration) {
    return '$distance km · $duration min';
  }

  @override
  String get driverIncomingRequestAccept => 'To accept';

  @override
  String get driverIncomingRequestDecline => 'Refuse';

  @override
  String get driverIncomingRequestUpdating => 'Updating order...';

  @override
  String get driverIncomingRequestMissingDriverId => 'Log in to view orders.';

  @override
  String get driverIncomingRequestLoadError =>
      'Unable to load assigned orders.';

  @override
  String get driverIncomingRequestRouteError =>
      'The estimate could not be calculated.';

  @override
  String get driverIncomingRequestActionError => 'Unable to update the order.';

  @override
  String get driverIncomingRequestExpired => 'This order has now expired.';

  @override
  String get driverActiveTripPickupLabel => 'Collection location';

  @override
  String get driverActiveTripRouteLabel => 'Route to collection';

  @override
  String get driverActiveTripRouteToDestinationLabel => 'Route to destination';

  @override
  String get driverActiveTripRouteLoading => 'Calculating route...';

  @override
  String driverActiveTripRouteEstimate(Object distance, Object duration) {
    return '$distance km · $duration min';
  }

  @override
  String get driverActiveTripMarkArrived => 'Schedule arrival';

  @override
  String get driverActiveTripActions => 'Actions';

  @override
  String get driverActiveTripOpenNavigation => 'Open navigation';

  @override
  String get driverActiveTripOpeningNavigation => 'Opening navigation...';

  @override
  String get driverActiveTripStartTrip => 'Start trip';

  @override
  String get driverActiveTripCancelButton => 'Cancel trip';

  @override
  String get driverActiveTripCancelTitle => 'Cancel trip';

  @override
  String get driverActiveTripCancelHint =>
      'Indicates the reason for cancellation of registration.';

  @override
  String get driverActiveTripCancelReasonLabel => 'Reason';

  @override
  String get driverActiveTripCancelReasonError =>
      'Indicates the reason to continue.';

  @override
  String get driverActiveTripCancelConfirm => 'Confirm cancellation';

  @override
  String get driverActiveTripCancelDismiss => 'Keep trip';

  @override
  String get driverActiveTripSurchargeAction => 'Add surcharge';

  @override
  String get driverActiveTripSurchargeTitle => 'Add surcharge';

  @override
  String get driverActiveTripSurchargeHint =>
      'Indicates the value and reason for asking the customer for approval.';

  @override
  String driverActiveTripSurchargeAmountLabel(Object currencySymbol) {
    return 'Value ($currencySymbol)';
  }

  @override
  String get driverActiveTripSurchargeReasonLabel => 'Reason';

  @override
  String get driverActiveTripSurchargeAmountError => 'Enter a valid value.';

  @override
  String get driverActiveTripSurchargeReasonError =>
      'Indicates the reason for the surcharge.';

  @override
  String get driverActiveTripSurchargeSubmit => 'Submit for approval';

  @override
  String get driverActiveTripSurchargeDismiss => 'Cancel';

  @override
  String get driverActiveTripSurchargeSubmitting => 'Sending surcharge...';

  @override
  String get driverActiveTripArrivedDestination =>
      'I arrived at the destination';

  @override
  String get driverActiveTripStepCancel => 'To go back';

  @override
  String get driverActiveTripMarkArrivedTitle =>
      'Confirm arrival at collection';

  @override
  String get driverActiveTripMarkArrivedMessage =>
      'Confirm only when you are at the pickup location and ready to receive the customer.';

  @override
  String get driverActiveTripMarkArrivedConfirm => 'Confirm arrival';

  @override
  String get driverActiveTripStartTripTitle => 'Start trip';

  @override
  String get driverActiveTripStartTripMessage =>
      'Only confirm when the customer is in the vehicle.';

  @override
  String get driverActiveTripStartTripConfirm => 'Start trip';

  @override
  String get driverActiveTripArrivedDestinationTitle =>
      'Confirm arrival at destination';

  @override
  String get driverActiveTripArrivedDestinationMessage =>
      'This action ends the trip and starts billing the customer.';

  @override
  String get driverActiveTripArrivedDestinationConfirm => 'End trip';

  @override
  String get driverActiveTripUpdating => 'Updating trip...';

  @override
  String get driverActiveTripMapLoading => 'Loading route...';

  @override
  String get driverActiveTripMapMissingKey =>
      'Activate the map to see the route.';

  @override
  String get driverActiveTripCenterMap => 'Center map';

  @override
  String get driverActiveTripPickupMarker => 'Collection';

  @override
  String get driverActiveTripDriverMarker => 'Driver';

  @override
  String get driverActiveTripStatusEnRoute => 'On the way to collection';

  @override
  String get driverActiveTripStatusArrived => 'Arrived at the collection point';

  @override
  String get driverActiveTripStatusInTrip => 'Journey started';

  @override
  String get driverActiveTripStatusArrivedDestination =>
      'Arrival at destination';

  @override
  String get driverActiveTripStatusExtensionWindow => 'Extension window';

  @override
  String get driverActiveTripStatusCancelledByClient => 'Canceled by customer';

  @override
  String get driverActiveTripStatusCancelledByDriver => 'Canceled by driver';

  @override
  String get driverActiveTripStatusNoShow => 'Customer did not attend';

  @override
  String get driverActiveTripMissingDriverId =>
      'Sign in to view the active trip.';

  @override
  String get driverActiveTripLoadError => 'Unable to load active trip.';

  @override
  String get driverActiveTripRouteError => 'The route could not be calculated.';

  @override
  String get driverActiveTripActionError => 'Unable to update trip.';

  @override
  String get driverActiveTripLocationError => 'Unable to update location.';

  @override
  String get driverExtensionRequestTitle => 'Extra time';

  @override
  String get driverExtensionRequestWaiting => 'Awaiting customer order.';

  @override
  String get driverExtensionRequestPending =>
      'The client asked for more time. You can accept or decline.';

  @override
  String get driverExtensionRequestAccepted =>
      'Extra time accepted. The wait count continues.';

  @override
  String get driverExtensionRequestDeclined =>
      'Request for extra time declined.';

  @override
  String get driverExtensionRequestAccept => 'To accept';

  @override
  String get driverExtensionRequestDecline => 'Refuse';

  @override
  String get adminHomeTitle => 'Administration area';

  @override
  String get adminHomeHeadline => 'Operation overview.';

  @override
  String get adminHomeBody => 'Monitor critical indicators, teams and alerts.';

  @override
  String get adminHomeModulesTitle => 'Management modules';

  @override
  String get adminStatusMissingConfigTitle => 'Missing critical settings';

  @override
  String get adminStatusMissingConfigBody =>
      'Before proceeding, complete essential configurations to ensure operation.';

  @override
  String get adminStatusMissingConfigCtaTariffs => 'Open tariffs';

  @override
  String get adminStatusMissingConfigCancellationPolicy =>
      'Cancellation policy';

  @override
  String get adminStatusMissingConfigDefaultTariff => 'Base tariff';

  @override
  String get adminStatusMissingConfigCurrency =>
      'Foreign Exchange Setting (FX)';

  @override
  String get adminStatusMissingConfigUnknown => 'Configuration to be defined';

  @override
  String get adminStatusMissingConfigCtaCurrency => 'Open exchange';

  @override
  String get adminStatusMissingConfigOperationalMonitoring =>
      'Operational monitoring configuration';

  @override
  String get adminStatusMissingConfigCtaOperationalMonitoring =>
      'Configure operational monitoring';

  @override
  String get adminUsersTitle => 'Users';

  @override
  String get adminUsersDescription => 'Manage team profiles, roles and access.';

  @override
  String get adminUsersHeadline => 'Account and permissions management.';

  @override
  String get adminUsersPrimaryAction => 'Add user';

  @override
  String get adminUsersListTitle => 'Team';

  @override
  String get adminUsersEmptyTitle => 'No users yet.';

  @override
  String get adminUsersEmptyDescription =>
      'Create the first user to get started.';

  @override
  String get adminUsersLoadingMessage => 'Loading users...';

  @override
  String get adminUsersLoadErrorTitle => 'Unable to load users.';

  @override
  String get adminUsersLoadErrorAction => 'Try again';

  @override
  String get adminUsersCreateTitle => 'New user';

  @override
  String get adminUsersEditTitle => 'Edit user';

  @override
  String get adminUsersNameLabel => 'Name';

  @override
  String get adminUsersEmailLabel => 'E-mail';

  @override
  String get adminUsersPhoneLabel => 'Telephone';

  @override
  String get adminUsersPasswordLabel => 'Temporary password';

  @override
  String get adminUsersRoleLabel => 'Function';

  @override
  String get adminUsersActiveToggle => 'Active account';

  @override
  String get adminUsersDriverAvailabilityToggle => 'Driver availability';

  @override
  String get adminUsersPhotoLabel => 'User photo';

  @override
  String get adminUsersPhotoHelper =>
      'Add a photo to quickly identify the user.';

  @override
  String get adminUsersPhotoAddAction => 'Add photo';

  @override
  String get adminUsersPhotoChangeAction => 'Change photo';

  @override
  String get adminUsersCreateAction => 'Create user';

  @override
  String get adminUsersSaveAction => 'Save changes';

  @override
  String get adminUsersMissingFieldsError => 'Fill in the required fields.';

  @override
  String get adminUsersEmailInUseError =>
      'This email is already associated with an account.';

  @override
  String get adminUsersWeakPasswordError =>
      'The password must be at least 6 characters long.';

  @override
  String get adminUsersInvalidEmailError => 'The email entered is not valid.';

  @override
  String get adminUsersOperationNotAllowedError =>
      'It is not possible to create accounts at this time. Contact support.';

  @override
  String get adminUsersRequestFailedError =>
      'Could not save. Please try again.';

  @override
  String get adminUsersCreateSuccess => 'User created.';

  @override
  String get adminUsersUpdateSuccess => 'User updated.';

  @override
  String get adminUsersRoleClient => 'Customer';

  @override
  String get adminUsersRoleDriver => 'Driver';

  @override
  String get adminUsersRoleManager => 'Manager';

  @override
  String get adminUsersRoleAdmin => 'Administrator';

  @override
  String get adminUsersActiveLabel => 'Active';

  @override
  String get adminUsersInactiveLabel => 'Inactive';

  @override
  String get adminUsersDriverAvailableLabel => 'Available';

  @override
  String get adminUsersDriverUnavailableLabel => 'Unavailable';

  @override
  String get adminFleetTitle => 'Fleet';

  @override
  String get adminFleetDescription =>
      'Track vehicles, status and availability.';

  @override
  String get adminFleetHeadline => 'Vehicle and capacity management.';

  @override
  String get adminFleetPrimaryAction => 'Add vehicle';

  @override
  String get adminFleetListTitle => 'Registered vehicles';

  @override
  String get adminFleetEmptyTitle => 'No registered vehicles.';

  @override
  String get adminFleetEmptyDescription => 'Add the first vehicle to start.';

  @override
  String get adminFleetLoadingMessage => 'Loading vehicles...';

  @override
  String get adminFleetLoadErrorTitle => 'The vehicles could not be loaded.';

  @override
  String get adminFleetLoadErrorAction => 'Try again';

  @override
  String get adminFleetCreateTitle => 'New vehicle';

  @override
  String get adminFleetEditTitle => 'Edit vehicle';

  @override
  String get adminFleetPlateLabel => 'Registration';

  @override
  String get adminFleetModelLabel => 'Model';

  @override
  String get adminFleetCapacityLabel => 'Capacity';

  @override
  String get adminFleetDefaultTransportLabel => 'Default transport type';

  @override
  String get adminFleetDefaultTransportPlaceholder => 'No preference';

  @override
  String get adminFleetNotesLabel => 'Notes';

  @override
  String get adminFleetActiveToggle => 'Active vehicle';

  @override
  String get adminFleetPhotoLabel => 'Photograph of the vehicle';

  @override
  String get adminFleetPhotoHelper =>
      'Upload an image for easy identification.';

  @override
  String get adminFleetPhotoAddAction => 'Add photo';

  @override
  String get adminFleetPhotoChangeAction => 'Change photo';

  @override
  String get adminFleetCreateAction => 'Create vehicle';

  @override
  String get adminFleetSaveAction => 'Save changes';

  @override
  String get adminFleetMissingFieldsError =>
      'Fill in registration number, model and capacity.';

  @override
  String get adminFleetRequestFailedError =>
      'Could not save. Please try again.';

  @override
  String get adminFleetCreateSuccess => 'Vehicle created.';

  @override
  String get adminFleetUpdateSuccess => 'Updated vehicle.';

  @override
  String get adminFleetDeleteSuccess => 'Vehicle removed.';

  @override
  String get adminFleetDeleteAction => 'Delete vehicle';

  @override
  String get adminFleetDeleteTitle => 'Remove vehicle';

  @override
  String get adminFleetDeleteDescription =>
      'Are you sure you want to remove this vehicle?';

  @override
  String get adminFleetDeleteCancel => 'Cancel';

  @override
  String get adminFleetDeleteConfirm => 'Remove';

  @override
  String get adminFleetActiveLabel => 'Activates';

  @override
  String get adminFleetInactiveLabel => 'Inactive';

  @override
  String get adminTariffsTitle => 'Tariffs';

  @override
  String get adminTariffsDescription =>
      'Set prices, rules and seasonal adjustments.';

  @override
  String get adminTariffsBaseSectionTitle => 'Base rates';

  @override
  String get adminTariffsBaseSectionDescription =>
      'Define the base amounts charged for the trip.';

  @override
  String get adminTariffsBaseFeeLabel => 'Minimum trip price';

  @override
  String get adminTariffsDistanceTiersSectionTitle => 'Price ranges per km';

  @override
  String get adminTariffsDistanceTiersSectionDescription =>
      'Configure between 1 and 5 continuous tracks. The end of the last track is open.';

  @override
  String get adminTariffsDistanceTierCountLabel => 'Number of tracks';

  @override
  String get adminTariffsDistanceTierEndKmLabel => 'End of lane (km)';

  @override
  String adminTariffsDistanceTierLabel(Object index) {
    return 'Range $index';
  }

  @override
  String adminTariffsDistanceTierStartHint(Object startKm) {
    return 'Start of track: $startKm km';
  }

  @override
  String adminTariffsDistanceTierOpenRange(Object startKm) {
    return 'Open lane from $startKm km';
  }

  @override
  String get adminTariffsDistanceTierLockedNote =>
      'Fill in the previous range first.';

  @override
  String get adminTariffsDistanceTierLockedSemantics =>
      'Lane blocked. Fill in the previous range first.';

  @override
  String adminTariffsDistanceTierBlockedMissingSingle(Object fields) {
    return 'Missing: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedMissingMultiple(Object fields) {
    return 'Missing: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedInvalid(Object fields) {
    return 'Correct: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedMixed(Object fields) {
    return 'Complete/correct: $fields';
  }

  @override
  String get adminTariffsDistanceTierBlockedTapError =>
      'Complete the previous track to continue.';

  @override
  String get adminTariffsPerKmFeeLabel => 'Price per km';

  @override
  String get adminTariffsPerWaitMinFeeLabel => 'Price per minute of waiting';

  @override
  String get adminTariffsPenaltySectionTitle => 'Penalty Rates';

  @override
  String get adminTariffsPenaltySectionDescription =>
      'Configure fees for cancellations and absences.';

  @override
  String get adminTariffsPenaltyLateCancellationLabel => 'Late cancellation';

  @override
  String get adminTariffsPenaltyNoShowLabel => 'No-show';

  @override
  String get adminTariffsCurrencyMismatchError =>
      'Tariff with inconsistent currencies. Without currency conversion, editing requires a single currency.';

  @override
  String get adminTariffsMultiplierSectionTitle => 'Dynamic multipliers';

  @override
  String get adminTariffsMultiplierSectionDescription =>
      'At the beginning of the trip, the transport multiplier accumulates with the time slot and the holiday when both coincide. In the time slot you can define up to 5 non-overlapping periods.';

  @override
  String get adminTariffsTimeRangeMultiplierTitle => 'By time slot';

  @override
  String get adminTariffsTimeRangeStartLabel => 'Start time';

  @override
  String get adminTariffsTimeRangeEndLabel => 'End time';

  @override
  String get adminTariffsTimeRangeMultiplierLabel => 'Multiplier';

  @override
  String get adminTariffsTimeRangeEmpty => 'No defined time periods.';

  @override
  String get adminTariffsTimeRangeAddPeriod => 'Add period';

  @override
  String get adminTariffsTimeRangeRemovePeriod => 'Remove';

  @override
  String adminTariffsTimeRangePeriodLabel(Object index) {
    return 'Period $index';
  }

  @override
  String get adminTariffsTimeRangeMaxPeriodsError =>
      'You can only define up to 5 time periods.';

  @override
  String adminTariffsTimeRangeLegacyOverflowError(Object maxPeriods) {
    return 'There are more than $maxPeriods periods saved. Remove periods to save.';
  }

  @override
  String get adminTariffsTimeRangeMissingPeriodsError =>
      'Add at least one time period.';

  @override
  String get adminTariffsTimeRangeInvalidPeriodError =>
      'Set valid times (different start and end).';

  @override
  String get adminTariffsTimeRangeInvalidMultiplierError =>
      'Invalid multiplier. Use a value between 0.50 and 3.00.';

  @override
  String get adminTariffsTimeRangeOverlapError =>
      'Time periods cannot overlap.';

  @override
  String get adminTariffsHolidayMultiplierTitle => 'Holidays';

  @override
  String get adminTariffsHolidayMultiplierLabel => 'Multiplier';

  @override
  String get adminTariffsHolidayEmpty => 'No defined holidays.';

  @override
  String get adminTariffsHolidayAddDate => 'Add date';

  @override
  String get adminTariffsSaveAction => 'Save tariff';

  @override
  String get adminTariffsSaveSuccess => 'Updated tariff.';

  @override
  String get adminTariffsSaveError => 'Could not save. Please try again.';

  @override
  String get adminTariffsLoadError => 'Unable to load the tariff.';

  @override
  String get adminTariffsInvalidSchemaError =>
      'The saved tariff has an old format. Please update the rates Firestore document to continue.';

  @override
  String get adminTariffsMissingFieldsError => 'Fill in all numeric values.';

  @override
  String get adminBalancesTitle => 'Sales';

  @override
  String get adminBalancesHeadline => 'Customer balances';

  @override
  String get adminBalancesDescription =>
      'Control balances, limits and pending operations.';

  @override
  String get adminBalancesListTitle => 'Customers';

  @override
  String get adminBalancesLoadingMessage => 'Loading balances...';

  @override
  String get adminBalancesEmptyTitle => 'No balances available';

  @override
  String get adminBalancesEmptyDescription =>
      'There are no customers with a registered balance yet.';

  @override
  String get adminBalancesLoadErrorTitle => 'Unable to load balances.';

  @override
  String get adminBalancesLoadErrorAction => 'Try again';

  @override
  String get adminBalancesCurrentBalance => 'Current balance';

  @override
  String get adminBalancesDebtLimit => 'Debt limit';

  @override
  String get adminBalancesAdjustAction => 'Adjust balance';

  @override
  String get adminBalancesAdjustTitle => 'Manual balance adjustment';

  @override
  String get adminBalancesAdjustAmountLabel => 'Value';

  @override
  String get adminBalancesAdjustAmountHint => 'E.g.: 25.00';

  @override
  String get adminBalancesAdjustReasonLabel => 'Reason';

  @override
  String get adminBalancesAdjustReasonHint =>
      'Indicate the reason for the adjustment';

  @override
  String get adminBalancesAdjustSubmitting => 'Registering...';

  @override
  String get adminBalancesAdjustConfirm => 'Confirm adjustment';

  @override
  String get adminBalancesAdjustCredit => 'Credit';

  @override
  String get adminBalancesAdjustDebit => 'Debt';

  @override
  String get adminBalancesAnonymousClient => 'Unnamed customer';

  @override
  String get adminBalancesAdjustSuccess => 'Adjustment registered.';

  @override
  String get adminBalancesAdjustMissingFields =>
      'Indicate the amount and reason for the adjustment.';

  @override
  String get adminBalancesAdjustInvalidAmount => 'Enter a valid value.';

  @override
  String get adminBalancesAdjustMissingFx =>
      'Currency setting unavailable to convert to EUR.';

  @override
  String get adminBalancesAdjustMissingAdmin =>
      'Administrator session unavailable.';

  @override
  String get adminBalancesAdjustRequestFailed =>
      'The adjustment could not be registered.';

  @override
  String get adminBalancesAdjustEurEquivalentUnknown => '≈ EUR unavailable';

  @override
  String adminBalancesAdjustEurEquivalentValue(Object equivalent) {
    return '≈ $equivalent';
  }

  @override
  String get adminCurrencySettingsTitle => 'Currency Setting';

  @override
  String get adminCurrencySettingsDescription =>
      'Set the FX rates used by visualization in CVE and USD.';

  @override
  String get adminCurrencySettingsHeadline => 'Conversion Rates';

  @override
  String get adminCurrencySettingsLoadError =>
      'Unable to load exchange rate setting.';

  @override
  String get adminCurrencySettingsMissingConfigWarning =>
      'Missing exchange rate setting. The app uses EUR as a fallback until it saves valid rates.';

  @override
  String get adminCurrencySettingsInvalidConfigWarning =>
      'Invalid exchange rate setting. The app uses EUR as a fallback until the rates are corrected.';

  @override
  String get adminCurrencySettingsCveToEurLabel => '1 CVE = X EUR';

  @override
  String get adminCurrencySettingsCveToUsdLabel => '1 CVE = Y USD';

  @override
  String get adminCurrencySettingsEurToCveHelperPrefix => '1 EUR ≈';

  @override
  String get adminCurrencySettingsUsdToCveHelperPrefix => '1 USD ≈';

  @override
  String get adminCurrencySettingsLastUpdatedUnknown =>
      'Last update unavailable.';

  @override
  String adminCurrencySettingsLastUpdated(Object dateLabel, Object updatedBy) {
    return 'Last updated: $dateLabel by $updatedBy';
  }

  @override
  String get adminCurrencySettingsValidationInvalid =>
      'Fill in valid numeric values ​​for the rates.';

  @override
  String get adminCurrencySettingsValidationRange =>
      'Rates must be positive and less than 1.';

  @override
  String get adminCurrencySettingsValidationMissingAdmin =>
      'Unable to identify the authenticated administrator.';

  @override
  String get adminCurrencySettingsSaveAction => 'Save fees';

  @override
  String get adminCurrencySettingsSaving => 'Keeping...';

  @override
  String get adminCurrencySettingsSaveSuccess =>
      'Exchange rates saved successfully.';

  @override
  String get adminCurrencySettingsSaveError => 'Unable to save exchange rates.';

  @override
  String get adminReportsTitle => 'Reports';

  @override
  String get adminReportsDescription =>
      'Analyze operation and performance metrics.';

  @override
  String get adminReportsTabSummary => 'Summary';

  @override
  String get adminReportsTabTripExplorer => 'Travel Explorer';

  @override
  String get adminReportsTabClientStatement => 'Customer statement';

  @override
  String get adminAuditLogTitle => 'Audit log';

  @override
  String get adminAuditLogHeadline => 'Adjustment history';

  @override
  String get adminAuditLogDescription =>
      'Consult critical events and action history.';

  @override
  String get adminAuditLogLoadingMessage => 'Loading records...';

  @override
  String get adminAuditLogEmptyTitle => 'No records';

  @override
  String get adminAuditLogEmptyDescription =>
      'There are no registered settings yet.';

  @override
  String get adminAuditLogLoadErrorTitle => 'Unable to load audit.';

  @override
  String get adminAuditLogLoadErrorAction => 'Try again';

  @override
  String get adminAuditLogCreditLabel => 'Credit';

  @override
  String get adminAuditLogDebitLabel => 'Debt';

  @override
  String get adminAuditLogAdminLabel => 'Administrator';

  @override
  String get adminAuditLogTimestampUnavailable => 'Unavailable time';

  @override
  String get adminAuditTitle => 'Audit';

  @override
  String get adminAuditHeadline => 'Stock audit';

  @override
  String get adminAuditDescription =>
      'See who adjusted balances and rates, with before and after details.';

  @override
  String get adminAuditFiltersTitle => 'Filters';

  @override
  String get adminAuditFiltersActionTypeLabel => 'Type of action';

  @override
  String get adminAuditFiltersActionTypeAll => 'All actions';

  @override
  String get adminAuditFiltersActionTypeBalance => 'Balance adjustments';

  @override
  String get adminAuditFiltersActionTypeTariff => 'Fare Edits';

  @override
  String get adminAuditFiltersActionTypeSurcharge => 'Travel surcharges';

  @override
  String get adminAuditFiltersDateLabel => 'Date range';

  @override
  String get adminAuditFiltersDateConfirm => 'Apply';

  @override
  String get adminAuditFiltersDateCancel => 'Cancel';

  @override
  String get adminAuditFiltersAdminLabel => 'Administrator email';

  @override
  String get adminAuditFiltersAdminHint => 'Administrator email';

  @override
  String get adminAuditResultsTitle => 'Records';

  @override
  String get adminAuditLoadingMessage => 'Loading audit...';

  @override
  String get adminAuditEmptyTitle => 'No records';

  @override
  String get adminAuditEmptyDescription =>
      'There are no actions in the selected period.';

  @override
  String get adminAuditErrorTitle => 'Unable to load audit.';

  @override
  String get adminAuditErrorAction => 'Try again';

  @override
  String get adminAuditActionBalanceAdjustment => 'Balance adjustment';

  @override
  String get adminAuditActionTariffEdit => 'Fare Edit';

  @override
  String get adminAuditActionTripSurcharge => 'Travel surcharge';

  @override
  String get adminAuditDetailTitle => 'Audit Detail';

  @override
  String get adminAuditDetailSectionAction => 'Action summary';

  @override
  String get adminAuditDetailSectionReason => 'Reason';

  @override
  String get adminAuditDetailSectionValues => 'Before and after';

  @override
  String get adminAuditDetailFieldLabel => 'Field';

  @override
  String get adminAuditDetailBeforeLabel => 'Before';

  @override
  String get adminAuditDetailAfterLabel => 'After';

  @override
  String get adminAuditDetailNoValues => 'No values ​​to present.';

  @override
  String get adminAuditDetailAdminLabel => 'Administrator';

  @override
  String get adminAuditDetailDateLabel => 'Date';

  @override
  String get adminAuditDetailSubjectLabel => 'Target';

  @override
  String get adminAuditDetailReasonUnavailable => 'Reason not indicated.';

  @override
  String get adminAuditAdminLabel => 'Administrator';

  @override
  String get adminAuditSubjectLabel => 'Target';

  @override
  String get adminAuditTimestampUnavailable => 'Unavailable time';

  @override
  String get adminAuditFieldBalance => 'Balance';

  @override
  String get adminAuditFieldDebtLimit => 'Debt limit';

  @override
  String get adminAuditFieldBaseFare => 'Base rate';

  @override
  String get adminAuditFieldPerKm => 'Price per km';

  @override
  String get adminAuditFieldPerWaitMinute => 'Price per minute of waiting';

  @override
  String get adminAuditFieldDistanceTiers => 'Price ranges per km';

  @override
  String get adminAuditFieldLateCancellation => 'Penalty for late cancellation';

  @override
  String get adminAuditFieldNoShow => 'Penalty for no-show';

  @override
  String get adminAuditFieldMultiplierRules => 'Multiplier Rules';

  @override
  String get adminAuditFieldTripSurchargeStatus => 'Surcharge status';

  @override
  String get adminAuditFieldTripSurchargeAmount => 'Surcharge amount';

  @override
  String get adminAuditTripSurchargeStatusRequested => 'Pending';

  @override
  String get adminAuditTripSurchargeStatusApproved => 'Approved';

  @override
  String get adminAuditTripSurchargeStatusRejected => 'Rejected';

  @override
  String get adminAuditTripSurchargeStatusNone => 'No surcharge';

  @override
  String get welcomeTitle => 'Welcome.';

  @override
  String get welcomeSubtitle => 'Log in to continue planning your trips.';

  @override
  String get welcomeLoginCta => 'To enter';

  @override
  String get onboardingRequestTripsTitle => 'Request rides in seconds.';

  @override
  String get onboardingRequestTripsDescription =>
      'Request trips with clear details and see the status of each request.';

  @override
  String get onboardingTrackDriverTitle => 'Follow the driver.';

  @override
  String get onboardingTrackDriverDescription =>
      'Follow the route in real time to know when the driver arrives.';

  @override
  String get onboardingBalanceTitle => 'Internal balance always visible.';

  @override
  String get onboardingBalanceDescription =>
      'Control your available balance and prepare for upcoming trips.';

  @override
  String get onboardingBackCta => 'To go back';

  @override
  String get onboardingNextCta => 'Following';

  @override
  String get onboardingFinishCta => 'To start';

  @override
  String get onboardingLoadingMessage => 'Preparing onboarding...';

  @override
  String get onboardingErrorTitle => 'Unable to open onboarding.';

  @override
  String get onboardingErrorDescription =>
      'Check the connection and try again.';

  @override
  String get onboardingErrorRetry => 'Try again';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsDescription =>
      'Adjust preferences and keep the app ready for you.';

  @override
  String get settingsCurrencySectionTitle => 'Display currency';

  @override
  String get settingsCurrencySectionDescription =>
      'Choose which currency you want to see values in throughout the app.';

  @override
  String get settingsCurrencyCve => 'Cape Verdean escudo (CVE)';

  @override
  String get settingsCurrencyEur => 'Euro (€)';

  @override
  String get settingsCurrencyUsd => 'US dollar (USD)';

  @override
  String get settingsLanguageSectionTitle => 'Language';

  @override
  String get settingsLanguageSectionDescription =>
      'Choose the app language. You can reset to the device language at any time.';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguagePortuguesePortugal => 'Portuguese (Portugal)';

  @override
  String get settingsLanguageSpanish => 'Spanish';

  @override
  String settingsLanguageFollowingDevice(Object language) {
    return 'Following device language: $language.';
  }

  @override
  String settingsLanguageManualOverride(Object language) {
    return 'Language selected manually: $language.';
  }

  @override
  String get settingsLanguageResetToDeviceAction => 'Reset to device language';

  @override
  String get settingsLanguageResetToDeviceDone =>
      'Language reset to device language.';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsSignOutTitle => 'Sign out';

  @override
  String get settingsSignOutDescription => 'Are you sure you want to sign out?';

  @override
  String get settingsSignOutCancel => 'Cancel';

  @override
  String get settingsSignOutAction => 'Sign out';

  @override
  String get settingsSignOutLoading => 'Signing out...';

  @override
  String get settingsSignOutError => 'Could not sign out. Please try again.';

  @override
  String get settingsDeveloperSection => 'Developer tools';

  @override
  String get settingsDriverLocationSimulationTitle =>
      'Location simulation (demo)';

  @override
  String get settingsDriverLocationSimulationDescription =>
      'Available only in development builds. On the driver device, publishes simulated movement toward pickup on the active trip, without marking arrival automatically.';

  @override
  String get settingsDriverLocationSimulationSwitchLabel =>
      'Simulate driver movement';

  @override
  String get settingsResetOnboarding => 'Reset onboarding';

  @override
  String get settingsResetDone => 'Onboarding reset.';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Log in to your account to continue.';

  @override
  String get loginEmailLabel => 'E-mail';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginSubmit => 'To enter';

  @override
  String get loginLoading => 'Logging in...';

  @override
  String get loginForgotPassword => 'Forgot your password?';

  @override
  String get loginErrorMissingFields =>
      'Fill in your email and password to continue.';

  @override
  String get loginErrorGeneric => 'Unable to log in. Please try again.';

  @override
  String get forgotPasswordTitle => 'Recover password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email to receive the replacement link.';

  @override
  String get forgotPasswordEmailLabel => 'E-mail';

  @override
  String get forgotPasswordSubmit => 'Send replacement link';

  @override
  String get forgotPasswordLoading => 'Sending replacement request...';

  @override
  String get forgotPasswordErrorMissingEmail => 'Enter your email to continue.';

  @override
  String get forgotPasswordErrorGeneric =>
      'The order could not be sent. Please try again.';

  @override
  String get chatSendMessageFailedError => 'Could not send the message.';

  @override
  String get forgotPasswordRequestSentNotice =>
      'If the email exists, we have sent a link to reset the password.';

  @override
  String get clientTripCurrentTitle => 'Travel in progress';

  @override
  String get clientTripCurrentEmptyTitle => 'No active travel';

  @override
  String get clientTripCurrentEmptyDescription =>
      'As soon as you start a journey, you will be able to follow it here.';

  @override
  String get clientTripCurrentContactDriverButton => 'Contact driver';

  @override
  String get clientTripCurrentDetailsAction => 'Trip details';

  @override
  String get clientTripCurrentContactDriverTitle => 'Driver contact';

  @override
  String clientTripCurrentContactDriverPhone(Object phone) {
    return 'You can call $phone.';
  }

  @override
  String get clientTripCurrentContactDriverUnavailable =>
      'Telephone not available.';

  @override
  String get clientTripCurrentContactDriverClose => 'To close';

  @override
  String get clientTripCurrentPickupRouteTitle => 'Route to collection';

  @override
  String get clientTripCurrentDestinationRouteTitle => 'Route to destination';

  @override
  String get clientTripCurrentPickupEtaLabel => 'ETA';

  @override
  String get clientTripCurrentPickupDistanceLabel => 'Remaining distance';

  @override
  String get clientTripCurrentRouteLoading => 'To be calculated';

  @override
  String get clientTripCurrentRouteUnavailable => 'Unavailable';

  @override
  String clientTripEtaPickupReady(Object minutes) {
    return 'Arrives in $minutes min';
  }

  @override
  String get clientTripEtaPickupLoading => 'Calculating arrival…';

  @override
  String get clientTripEtaPickupUnavailable => 'Arrival unavailable';

  @override
  String clientTripEtaDestinationReady(Object minutes) {
    return 'Destination at $minutes min';
  }

  @override
  String get clientTripEtaDestinationLoading =>
      'Calculating arrival at destination…';

  @override
  String get clientTripEtaDestinationUnavailable =>
      'Arrival at destination unavailable';

  @override
  String get clientTripCurrentDriverInfoTitle => 'Driver and vehicle';

  @override
  String get clientTripCurrentDriverInfoUnavailable => 'To be confirmed';

  @override
  String clientTripCurrentDriverName(Object name) {
    return 'Driver: $name';
  }

  @override
  String clientTripCurrentVehicleName(Object vehicle) {
    return 'Vehicle: $vehicle';
  }

  @override
  String clientTripCurrentVehiclePlate(Object plate) {
    return 'Registration: $plate';
  }

  @override
  String get clientTripCurrentCancelButton => 'Cancel trip';

  @override
  String get clientTripCurrentCancelUnavailable =>
      'Cancellation is only possible before the start of the trip. Fees may apply.';

  @override
  String get clientTripCurrentCancelConfirmTitle => 'Cancel trip';

  @override
  String get clientTripCurrentCancelConfirmDescription =>
      'Do you really want to cancel this trip? A fee may apply.';

  @override
  String get clientTripCurrentCancelFeeLoading =>
      'Calculating cancellation fee...';

  @override
  String get clientTripCurrentCancelFeeFree => 'No cancellation fee.';

  @override
  String clientTripCurrentCancelFeeLabel(Object fee) {
    return 'Cancellation fee: $fee';
  }

  @override
  String clientTripCurrentCancelNoShowFeeLabel(Object fee) {
    return 'No-show rate: $fee';
  }

  @override
  String get clientTripCurrentCancelConfirmDismiss => 'Keep trip';

  @override
  String get clientTripCurrentCancelConfirmAction => 'Cancel';

  @override
  String get clientTripCurrentCancelSuccess => 'Trip cancelled.';

  @override
  String get clientTripCurrentMapMissingKey =>
      'Map unavailable without Google Maps key.';

  @override
  String get clientTripCurrentMapLoadingMessage => 'Loading route…';

  @override
  String get clientTripCurrentMapError => 'Unable to load the map.';

  @override
  String get clientTripCurrentDriverLabel => 'Driver';

  @override
  String get clientTripExtensionTitle => 'Extra time at destination';

  @override
  String get clientTripExtensionAvailable =>
      'You can request more time during the active window.';

  @override
  String get clientTripExtensionRequested => 'Request sent to driver.';

  @override
  String get clientTripExtensionAccepted =>
      'Request accepted. The driver will wait.';

  @override
  String get clientTripExtensionDeclined =>
      'Request refused. The journey will be completed.';

  @override
  String get clientTripExtensionExpired =>
      'The window is over. The journey will be completed.';

  @override
  String clientTripExtensionCountdown(Object time) {
    return 'Remaining time: $time';
  }

  @override
  String get clientTripExtensionRequestButton => 'Ask for more time';

  @override
  String get clientTripExtensionRequesting => 'Sending request...';

  @override
  String get clientTripExtensionRequestSuccess =>
      'Extra time request submitted.';

  @override
  String get clientTripExtensionRequestError =>
      'It was not possible to request extra time.';

  @override
  String get clientTripSurchargeApprovalTitle => 'Proposed surcharge';

  @override
  String clientTripSurchargeApprovalDescription(Object amount, Object reason) {
    return 'The driver proposed a surcharge of $amount for: $reason.';
  }

  @override
  String get clientTripSurchargeApprove => 'Approve';

  @override
  String get clientTripSurchargeReject => 'Reject';

  @override
  String get clientTripSurchargeApprovedSuccess => 'Surcharge approved.';

  @override
  String get clientTripSurchargeRejectedSuccess => 'Surcharge rejected.';

  @override
  String get clientTripSurchargeResponseError =>
      'Unable to respond to surcharge.';

  @override
  String get clientTripSurchargeReasonUnavailable => 'Reason not indicated.';

  @override
  String get clientTripSurchargeSubmitting => 'Sending response...';

  @override
  String get settingsAction => 'Settings';

  @override
  String get adminReportsHeadline => 'Operational reports';

  @override
  String get adminReportsFiltersTitle => 'Filters';

  @override
  String get adminReportsSearchHint => 'Search within loaded results';

  @override
  String get adminReportsTypeLabel => 'Report type';

  @override
  String get adminReportsTypeClient => 'By customer';

  @override
  String get adminReportsTypeDriver => 'By driver';

  @override
  String get adminReportsTypeVehicle => 'By vehicle';

  @override
  String get adminReportsTypePeriod => 'By period';

  @override
  String get adminReportsDebtFilterLabel => 'Debt status';

  @override
  String get adminReportsDebtFilterAll => 'All';

  @override
  String get adminReportsDebtFilterWithDebt => 'With debt';

  @override
  String get adminReportsDebtFilterWithoutDebt => 'No debt';

  @override
  String get adminReportsDateRangeLabel => 'Date range';

  @override
  String get adminReportsDateRangeConfirm => 'Apply';

  @override
  String get adminReportsDateRangeCancel => 'Cancel';

  @override
  String get adminReportsClientSearchLabel => 'Filter by customer';

  @override
  String get adminReportsClientSearchHint => 'Customer name or identifier';

  @override
  String get adminReportsDriverSearchLabel => 'Filter by driver';

  @override
  String get adminReportsDriverSearchHint => 'Driver\'s name';

  @override
  String get adminReportsVehicleSearchLabel => 'Filter by vehicle';

  @override
  String get adminReportsVehicleSearchHint => 'Model or registration';

  @override
  String get adminReportsContextualFiltersHint =>
      'Some filters are hidden depending on the selected report type.';

  @override
  String get adminReportsResultsTitle => 'Results';

  @override
  String get adminReportsExportAction => 'Export CSV';

  @override
  String get adminReportsExportLoadedAction => 'Export uploaded results';

  @override
  String get adminReportsLoadedResultsExportNote =>
      'At the current stage, the export only includes the results already loaded on this screen.';

  @override
  String get adminReportsExportDialogTitle => 'CSV export';

  @override
  String get adminReportsExportDismissAction => 'To close';

  @override
  String get adminReportsExportCopyAction => 'Copy';

  @override
  String get adminReportsExportCopiedMessage => 'CSV copied.';

  @override
  String get adminReportsExportError => 'The report could not be exported.';

  @override
  String get adminReportsLoadingMessage => 'Loading report...';

  @override
  String get adminReportsEmptyTitle => 'No data';

  @override
  String get adminReportsEmptyDescription =>
      'There are no trips in the selected period.';

  @override
  String get adminReportsErrorTitle => 'The report could not be loaded.';

  @override
  String get adminReportsErrorAction => 'Try again';

  @override
  String get adminReportsColumnTrips => 'Trips';

  @override
  String get adminReportsColumnDuration => 'Total time';

  @override
  String get adminReportsColumnDistance => 'km';

  @override
  String get adminReportsColumnCost => 'Costs';

  @override
  String get adminReportsColumnDebt => 'Debt';

  @override
  String get adminReportsColumnClient => 'Customer';

  @override
  String get adminReportsColumnDriver => 'Driver';

  @override
  String get adminReportsColumnVehicle => 'Vehicle';

  @override
  String get adminReportsColumnPeriod => 'Period';

  @override
  String get adminReportsTripExplorerTitle => 'Travel Explorer';

  @override
  String get adminReportsTripExplorerResultsTitle => 'Loaded trips';

  @override
  String get adminReportsTripExplorerErrorTitle => 'Unable to load explorer.';

  @override
  String get adminReportsTripExplorerEmptyTitle => 'No loaded trips';

  @override
  String get adminReportsTripExplorerEmptyDescription =>
      'There are no trips in the results loaded for these filters.';

  @override
  String get adminReportsTripExplorerSearchHint =>
      'Search by trip, customer, driver, car or address';

  @override
  String get adminReportsTripExplorerStatusLabel => 'Trip status';

  @override
  String get adminReportsTripExplorerClientHint => 'Customer name or ID';

  @override
  String get adminReportsTripExplorerDriverHint => 'Driver name or ID';

  @override
  String get adminReportsTripExplorerVehicleHint =>
      'Vehicle model, registration or ID';

  @override
  String get adminReportsTripExplorerNoTimestamp => 'No date';

  @override
  String get adminReportsTripExplorerNoDriver => 'Without driver';

  @override
  String get adminReportsTripExplorerNoVehicle => 'No vehicle';

  @override
  String get adminReportsTripExplorerWaitLabel => 'Wait';

  @override
  String get adminReportsLoadedRelationshipsScope =>
      'Relationships in loaded results';

  @override
  String get adminReportsGlobalRelationshipsScope => 'Global relations';

  @override
  String get adminReportsRelatedClientsTitle => 'Related customers';

  @override
  String get adminReportsRelatedDriversTitle => 'Related drivers';

  @override
  String get adminReportsRelatedVehiclesTitle => 'Related cars';

  @override
  String get adminReportsRelatedRoutesTitle =>
      'Frequent origins and destinations';

  @override
  String get adminReportsClientStatementTitle => 'Customer statement';

  @override
  String get adminReportsClientStatementResultsTitle => 'Charged Moves';

  @override
  String get adminReportsClientStatementSelectClientTitle =>
      'Select a customer';

  @override
  String get adminReportsClientStatementSelectClientDescription =>
      'Choose a customer to upload the statement and reconciliation for the period.';

  @override
  String get adminReportsClientStatementErrorTitle =>
      'Unable to load statement.';

  @override
  String get adminReportsClientStatementEmptyTitle => 'No charged moves';

  @override
  String get adminReportsClientStatementEmptyDescription =>
      'There are no movements in the results loaded for these filters.';

  @override
  String get adminReportsClientStatementMovementLabel => 'Type of movement';

  @override
  String get adminReportsClientStatementFilterCredit => 'Credit';

  @override
  String get adminReportsClientStatementFilterDebit => 'Debt';

  @override
  String get adminReportsClientStatementFilterTripCharge => 'Travel charge';

  @override
  String get adminReportsClientStatementFilterExtension => 'Extension billing';

  @override
  String get adminReportsClientStatementFilterManual => 'Manual adjustment';

  @override
  String get adminReportsClientStatementClientLabel => 'Selected customer';

  @override
  String get adminReportsClientStatementNoClientSelected =>
      'No customers selected';

  @override
  String get adminReportsClientStatementChooseClientAction => 'Choose client';

  @override
  String get adminReportsClientStatementSearchHint =>
      'Search through loaded moves';

  @override
  String get adminReportsClientStatementOpeningBalance => 'Opening balance';

  @override
  String get adminReportsClientStatementCreditsTotal => 'Credits';

  @override
  String get adminReportsClientStatementDebitsTotal => 'Debts';

  @override
  String get adminReportsClientStatementClosingBalance => 'Final balance';

  @override
  String get adminReportsClientStatementDebtAtEnd =>
      'Debt at the end of the period';

  @override
  String get adminReportsClientStatementNoContext => 'No relational context';

  @override
  String get adminReportsClientStatementClientSearchHint => 'Search customer';

  @override
  String get adminReportsClientStatementNoClientResults => 'No customers found';

  @override
  String get notificationDriverNewTripTitle => 'New trip assigned';

  @override
  String get notificationDriverNewTripBody => 'He was assigned a new trip.';

  @override
  String get notificationDriverExtensionTitle => 'Extension request received';

  @override
  String get notificationDriverExtensionBody =>
      'The client asked for more time for the trip.';

  @override
  String get notificationClientDriverAssignedTitle => 'Assigned driver';

  @override
  String get notificationClientDriverAssignedBody =>
      'A driver accepted your trip.';

  @override
  String get notificationClientDriverArrivedTitle => 'Driver arrived';

  @override
  String get notificationClientDriverArrivedBody =>
      'The driver arrived at the collection point.';

  @override
  String get notificationClientTripUnfulfilledTitle => 'Trip not completed';

  @override
  String get notificationClientTripUnfulfilledBody =>
      'The trip could not be completed.';

  @override
  String get notificationClientTripUnfulfilledNoDriversTitle =>
      'No drivers available';

  @override
  String get notificationClientTripUnfulfilledNoDriversBody =>
      'There were no drivers available to accept your trip. Try again later.';

  @override
  String get notificationClientTripCompletedTitle => 'Trip completed';

  @override
  String get notificationClientTripCompletedBody =>
      'The trip has been completed and payment has been made.';

  @override
  String get notificationGenericTitle => 'Trip update';

  @override
  String get notificationGenericBody => 'There is an update on your trip.';

  @override
  String get connectivityOfflineTitle => 'No internet connection.';

  @override
  String get connectivityOfflineMessage =>
      'We will automatically resume when the call comes back.';

  @override
  String get driverTripsTitle => 'Driver trips';

  @override
  String get driverTripsAction => 'See trips';

  @override
  String get driverTripsFiltersTitle => 'Filters';

  @override
  String get driverTripsFilterToday => 'Today';

  @override
  String get driverTripsFilterResetToday => 'Back to today';

  @override
  String get driverTripsEmptyTitle => 'No assigned trips';

  @override
  String get driverTripsEmptyBody =>
      'Assigned trips will appear here as soon as they become available.';

  @override
  String get driverTripsRetry => 'Try again';

  @override
  String get driverTripsDateUnavailable => 'Date unavailable';

  @override
  String get driverTripsStatusRequested => 'Request received';

  @override
  String get driverTripsStatusAssigned => 'Assigned';

  @override
  String get driverTripsStatusAccepted => 'Accepted';

  @override
  String get driverTripsStatusDeclined => 'Declined';

  @override
  String get driverTripsStatusEnRoute => 'On the way';

  @override
  String get driverTripsStatusArrived => 'Arrived at pickup';

  @override
  String get driverTripsStatusInTrip => 'In trip';

  @override
  String get driverTripsStatusArrivedDestination => 'Arrived at destination';

  @override
  String get driverTripsStatusExtensionWindow => 'Extension window';

  @override
  String get driverTripsStatusCancelledByClient => 'Cancelled by client';

  @override
  String get driverTripsStatusCancelledByDriver => 'Cancelled by driver';

  @override
  String get driverTripsStatusNoShow => 'Client did not show';

  @override
  String get driverTripsStatusCompleted => 'Completed';

  @override
  String get driverTripsStatusChargeApplied => 'Charge applied';

  @override
  String get driverTripsStatusCancelled => 'Cancelled';

  @override
  String get driverTripsLoadingMessage =>
      'Gathering trips from the selected period.';

  @override
  String get driverTripsViewAvailableRequestsAction => 'View available orders';

  @override
  String get driverTripsLoadingMore => 'Loading more trips...';

  @override
  String get driverTripsFilterAll => 'All';

  @override
  String get driverTripsFilterCompleted => 'Finished';

  @override
  String get driverTripsFilterCancelled => 'Canceled';

  @override
  String get driverTripDetailTitle => 'Trip details';

  @override
  String get driverTripDetailLoadError => 'Unable to load trip details.';

  @override
  String get driverTripDetailMissingTitle => 'Trip unavailable';

  @override
  String get driverTripDetailMissingBody =>
      'It was not possible to obtain data for this trip.';

  @override
  String get driverTripDetailRouteTitle => 'Route';

  @override
  String get driverTripDetailTotalsTitle => 'Totals';

  @override
  String get driverTripDetailTotalsTime => 'Total time';

  @override
  String get driverTripDetailTotalsDistance => 'Distance';

  @override
  String driverTripDetailTotalsDistanceValue(Object distance) {
    return '$distance km';
  }

  @override
  String get driverTripDetailTotalsWaiting => 'Waiting time';

  @override
  String driverTripDetailTotalsDurationValue(Object minutes) {
    return '$minutes min';
  }

  @override
  String driverTripDetailTotalsDurationWithHours(Object hours, Object minutes) {
    return '$hours h $minutes min';
  }

  @override
  String driverTripDetailTotalsDurationHours(Object hours) {
    return '${hours}h';
  }

  @override
  String get driverTripDetailTimelineTitle => 'Timeline';

  @override
  String get driverTripDetailTimelineEmpty => 'No events registered.';

  @override
  String get driverDailyEventsTitle => 'Events of the day';

  @override
  String get driverDailyEventsHeadline => 'Today\'s agenda';

  @override
  String get driverDailyEventsSortLabel => 'Sort by';

  @override
  String get driverDailyEventsSortNewest => 'Newest first';

  @override
  String get driverDailyEventsSortOldest => 'Oldest first';

  @override
  String get driverDailyEventsEmptyTitle => 'No events for today';

  @override
  String get driverDailyEventsEmptyBody =>
      'As soon as there are events or reservations assigned, they appear here.';

  @override
  String get driverDailyEventsSectionEvents => 'Events';

  @override
  String get driverDailyEventsSectionReservations => 'Reservations';

  @override
  String get driverDailyEventsAction => 'View daily events';

  @override
  String get driverDailyEventsActionPendingSemantics =>
      'View today\'s events, with pending items';

  @override
  String get adminEventsTitle => 'Events and alerts';

  @override
  String get adminEventsDescription =>
      'Send reminders and warnings to drivers.';

  @override
  String get adminEventsHeadline => 'Create event';

  @override
  String get adminEventsTargetLabel => 'Alert destination';

  @override
  String get adminEventsTargetBroadcast => 'All drivers';

  @override
  String get adminEventsTargetDriver => 'Specific drivers';

  @override
  String get adminEventsDriverLabel => 'Select drivers';

  @override
  String get adminEventsDriverPickerOpenAction => 'Choose drivers';

  @override
  String get adminEventsDriverPickerTitle => 'Select drivers';

  @override
  String get adminEventsDriverPickerSearchLabel => 'Search driver';

  @override
  String adminEventsDriverPickerSelectedCount(Object selected, Object max) {
    return 'Selected: $selected/$max';
  }

  @override
  String get adminEventsDriverPickerNoResults => 'No drivers found.';

  @override
  String get adminEventsDriverPickerEmptyDrivers => 'No drivers available.';

  @override
  String get adminEventsDriverPickerClearAction => 'To clean';

  @override
  String get adminEventsDriverPickerApplyAction => 'Apply';

  @override
  String adminEventsDriverPickerLimitExceeded(Object count) {
    return 'You can select a maximum of $count drivers.';
  }

  @override
  String get adminEventsTitleLabel => 'Title';

  @override
  String get adminEventsMessageLabel => 'Message';

  @override
  String get adminEventsScheduleLabel => 'Schedule shipping';

  @override
  String get adminEventsRemindersLabel => 'Reminders before the event';

  @override
  String get adminEventsRemindersHint =>
      'Add between 1 and 5 times (minutes) before the scheduled time.';

  @override
  String get adminEventsReminderInputLabel => 'Minutes before';

  @override
  String get adminEventsReminderAddAction => 'To add';

  @override
  String get adminEventsReminderDuplicateOffset =>
      'This time has already been added.';

  @override
  String adminEventsReminderMaxOffsets(Object count) {
    return 'You can set a maximum of $count reminders per event.';
  }

  @override
  String adminEventsReminderInvalidRange(Object min, Object max) {
    return 'Enter a value between $min and $max minutes.';
  }

  @override
  String adminEventsReminderOffsetChip(Object minutes) {
    return '$minutes min';
  }

  @override
  String get adminEventsSubmitLabel => 'Send alert';

  @override
  String get adminEventsLoadingDrivers => 'Loading drivers...';

  @override
  String get adminEventsDriversLoadError => 'Unable to load drivers.';

  @override
  String get adminEventsSuccess => 'Event scheduled successfully.';

  @override
  String get adminDriverVehicleAssignAction => 'Assign vehicle';

  @override
  String get adminDriverVehicleAssignTitle => 'Assign vehicle';

  @override
  String get adminDriverVehicleAssignDescription =>
      'Choose an active vehicle for this driver.';

  @override
  String get adminDriverVehicleAssignDriverAction => 'Assign driver';

  @override
  String get adminDriverVehicleAssignDriverTitle => 'Assign driver';

  @override
  String get adminDriverVehicleAssignDriverDescription =>
      'Choose a driver for this vehicle.';

  @override
  String get adminDriverVehicleSelectVehicleEmpty => 'No active vehicles.';

  @override
  String get adminDriverVehicleSelectDriverEmpty => 'No drivers available.';

  @override
  String adminDriverVehicleAssignedVehicle(Object vehicleId) {
    return 'Assigned vehicle';
  }

  @override
  String get adminDriverVehicleAssignedVehicleEmpty => 'No assigned vehicle';

  @override
  String adminDriverVehicleAssignedDriver(Object driverName) {
    return 'Driver: $driverName';
  }

  @override
  String get adminDriverVehicleAssignedDriverEmpty => 'No assigned driver';

  @override
  String get adminDriverVehicleAssignSuccess => 'Assignment saved.';

  @override
  String get adminDriverVehicleAssignError => 'Unable to save assignment.';

  @override
  String get closeActionLabel => 'To close';

  @override
  String get adminUsersDeleteAction => 'Delete user';

  @override
  String get adminUsersDeleteTitle => 'Delete user';

  @override
  String get adminUsersDeleteDescription =>
      'This user will be removed from authentication and Firestore. This action cannot be reversed.';

  @override
  String get adminUsersDeleteCancel => 'Cancel';

  @override
  String get adminUsersDeleteConfirm => 'To switch off';

  @override
  String get adminUsersDeleteSuccess => 'User deleted.';

  @override
  String get adminTransportTypesTitle => 'Types of transport';

  @override
  String get adminTransportTypesDescription =>
      'Create and manage available types.';

  @override
  String get adminTransportTypesHeadline => 'Types of transport';

  @override
  String get adminTransportTypesPrimaryAction => 'Add type';

  @override
  String get adminTransportTypesListTitle => 'Registered types';

  @override
  String get adminTransportTypesEmptyTitle => 'No registered types.';

  @override
  String get adminTransportTypesEmptyDescription =>
      'Add the first type of transport.';

  @override
  String get adminTransportTypesLoadingMessage => 'Loading types...';

  @override
  String get adminTransportTypesLoadErrorTitle => 'Unable to load types.';

  @override
  String get adminTransportTypesLoadErrorAction => 'Try again';

  @override
  String get adminTransportTypesCreateTitle => 'New type of transport';

  @override
  String get adminTransportTypesEditTitle => 'Edit transport type';

  @override
  String get adminTransportTypesIdLabel => 'Identifier';

  @override
  String get adminTransportTypesNameLabel => 'Name';

  @override
  String get adminTransportTypesDescriptionLabel => 'Description';

  @override
  String get adminTransportTypesMultiplierLabel => 'Initial base rate';

  @override
  String get adminTransportTypesBaseFareLabel => 'Base rate';

  @override
  String get adminTransportTypesCreateAction => 'Create type';

  @override
  String get adminTransportTypesEditAction => 'Save changes';

  @override
  String get adminTransportTypesEditCardAction => 'Edit';

  @override
  String get adminTransportTypesRetryAction => 'Try again';

  @override
  String get adminTransportTypesMissingFieldsError =>
      'Fill in the required fields.';

  @override
  String get adminTransportTypesRequestFailedError =>
      'Could not save. Please try again.';

  @override
  String get adminTransportTypesCreateSuccess => 'Type created successfully.';

  @override
  String get adminTransportTypesUpdateSuccess => 'Type updated successfully.';

  @override
  String adminTransportTypesUpdateBackfillPartial(
    Object updatedVehicles,
    Object matchedVehicles,
  ) {
    return 'Updated type. Updated vehicles: $updatedVehicles/$matchedVehicles.';
  }

  @override
  String get clientPostChargeExtensionActionErrorSnack =>
      'Unable to update extension. Try again.';

  @override
  String get clientPostChargeExtensionRequestSubmittedSnack =>
      'Extension request sent to the driver.';

  @override
  String get clientPostChargeExtensionClosedSnack => 'Extension ended.';

  @override
  String get clientPostChargeExtensionEndEarlySubmittedSnack =>
      'Termination request sent. Charges apply.';

  @override
  String get clientPostChargeExtensionCardTitle => 'Extension after charging';

  @override
  String get clientPostChargeExtensionSyncErrorDescription =>
      'Unable to synchronize extension status.';

  @override
  String get clientPostChargeExtensionUpdating => 'Updating extension…';

  @override
  String get clientPostChargeExtensionClientPromptDescription =>
      'The trip has already been charged. Do you want to extend it longer?';

  @override
  String clientPostChargeExtensionPresetMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String get clientPostChargeExtensionOneHourLabel => '1 hour';

  @override
  String clientPostChargeExtensionEstimateForDuration(
    Object durationLabel,
    Object amountLabel,
  ) {
    return 'Estimate for $durationLabel: $amountLabel';
  }

  @override
  String get clientPostChargeExtensionEstimateDisclaimer =>
      'The final charge depends on the time actually used.';

  @override
  String get clientPostChargeExtensionCustomDurationAction => 'Another time';

  @override
  String get clientPostChargeExtensionCloseAction => 'Do not prolong';

  @override
  String get clientPostChargeExtensionDriverPendingRequested =>
      'Request sent to driver.';

  @override
  String clientPostChargeExtensionDriverPendingRequestedWithMinutes(
    Object minutes,
  ) {
    return 'Request sent to driver for $minutes minutes.';
  }

  @override
  String get clientPostChargeExtensionDriverPendingCountdownPrefix =>
      'Answer in';

  @override
  String get clientPostChargeExtensionCountdownExpiring => 'Expiring…';

  @override
  String get clientPostChargeExtensionCancelRequestAction => 'Cancel order';

  @override
  String get clientPostChargeExtensionActiveDescription =>
      'Active prolongation.';

  @override
  String clientPostChargeExtensionActiveDescriptionWithMinutes(Object minutes) {
    return 'Active extension ($minutes min).';
  }

  @override
  String get clientPostChargeExtensionDriverBusyHint =>
      'The driver is unavailable for new trips during this cycle.';

  @override
  String get clientPostChargeExtensionActiveCountdownPrefix => 'Ends in';

  @override
  String get clientPostChargeExtensionCountdownClosingCycle =>
      'Closing the cycle…';

  @override
  String get clientPostChargeExtensionEndNowAction => 'End now';

  @override
  String get clientPostChargeExtensionChargeApplyingDescription =>
      'Extension charge applies. Wait a moment.';

  @override
  String get clientPostChargeExtensionClosedDescription =>
      'Extra time has ended.';

  @override
  String get clientPostChargeExtensionStatusClientPrompt => 'Customer choice';

  @override
  String get clientPostChargeExtensionStatusDriverPending =>
      'Waiting for the driver';

  @override
  String get clientPostChargeExtensionStatusActive => 'Active';

  @override
  String get clientPostChargeExtensionStatusChargeApplying => 'Collect';

  @override
  String get clientPostChargeExtensionStatusClosed => 'Closed';

  @override
  String get clientPostChargeExtensionCustomDialogTitle => 'Another time';

  @override
  String get clientPostChargeExtensionCustomDialogFieldLabel => 'Minutes';

  @override
  String get clientPostChargeExtensionCustomDialogFieldHint =>
      'Between 15 and 60';

  @override
  String get clientPostChargeExtensionCustomDialogCancel => 'Cancel';

  @override
  String get clientPostChargeExtensionCustomDialogSubmit => 'Ask';

  @override
  String get clientPostChargeExtensionInvalidDurationRange =>
      'Indicates a value between 15 and 60 minutes.';

  @override
  String clientPostChargeExtensionLastChargeSummary(
    Object amountLabel,
    Object billedMinutes,
  ) {
    return 'Last cycle charged: $amountLabel · $billedMinutes min billed.';
  }

  @override
  String get driverPostChargeExtensionActionErrorSnack =>
      'Unable to respond to extension. Try again.';

  @override
  String get driverPostChargeExtensionAcceptedSnack => 'Extension accepted.';

  @override
  String get driverPostChargeExtensionDeclinedSnack => 'Extension refused.';

  @override
  String get driverPostChargeExtensionSyncError =>
      'Post-charge extension could not be synchronized.';

  @override
  String get driverPostChargeExtensionCardTitle => 'Post-billing extension';

  @override
  String get driverPostChargeExtensionUpdating => 'Updating answer…';

  @override
  String get driverPostChargeExtensionPendingDescription =>
      'The client asked for an extension.';

  @override
  String driverPostChargeExtensionPendingDescriptionWithMinutes(
    Object minutes,
  ) {
    return 'The customer requested an extension for $minutes minutes.';
  }

  @override
  String get driverPostChargeExtensionPendingCountdownPrefix => 'Reply in';

  @override
  String get driverPostChargeExtensionCountdownExpiring => 'Expiring…';

  @override
  String get driverPostChargeExtensionDeclineAction => 'Refuse';

  @override
  String get driverPostChargeExtensionAcceptAction => 'To accept';

  @override
  String get driverPostChargeExtensionActiveDescription =>
      'Active prolongation. You are still unavailable for new trips.';

  @override
  String driverPostChargeExtensionActiveDescriptionWithMinutes(Object minutes) {
    return 'Active extension for $minutes minutes. You are still unavailable for new trips.';
  }

  @override
  String get driverPostChargeExtensionActiveCountdownPrefix => 'Ends in';

  @override
  String get driverPostChargeExtensionCountdownClosingCycle =>
      'Closing the cycle…';

  @override
  String get driverPostChargeExtensionChargeApplyingDescription =>
      'Completing the cycle and charging the customer.';

  @override
  String get driverPostChargeExtensionClientPromptDescription =>
      'Waiting for the client\'s decision for a new extension.';

  @override
  String get driverPostChargeExtensionClosedDescription => 'Extension ended.';

  @override
  String get driverPostChargeExtensionStatusClientPrompt => 'Customer';

  @override
  String get driverPostChargeExtensionStatusDriverPending => 'Pending order';

  @override
  String get driverPostChargeExtensionStatusActive => 'Active';

  @override
  String get driverPostChargeExtensionStatusChargeApplying => 'Collect';

  @override
  String get driverPostChargeExtensionStatusClosed => 'Closed';

  @override
  String get clientPostChargeExtensionClosedFallback =>
      'The extension has been updated.';

  @override
  String get driverPostChargeExtensionClosedFallback =>
      'The post-charge extension has been updated.';

  @override
  String get clientPostChargeExtensionTerminalSyncFallback =>
      'The extension has been closed or updated. Checks the latest status.';

  @override
  String get driverPostChargeExtensionTerminalSyncFallback =>
      'Post-billing extension has been terminated or updated. Checks the latest status.';

  @override
  String get clientPostChargeExtensionClosedReasonClientClosed =>
      'Extension closed at your request.';

  @override
  String get clientPostChargeExtensionClosedReasonDeclinedByDriver =>
      'The driver refused the extension.';

  @override
  String get clientPostChargeExtensionClosedReasonDriverUnavailable =>
      'The driver was unavailable to extend the trip.';

  @override
  String get clientPostChargeExtensionClosedReasonDriverNoResponseTimeout =>
      'The driver did not respond in time to the request for an extension.';

  @override
  String get clientPostChargeExtensionClosedReasonChargeFailed =>
      'It was not possible to charge the extension.';

  @override
  String get clientPostChargeExtensionClosedReasonMaxCycles =>
      'You have reached the maximum number of extensions for this trip.';

  @override
  String get driverPostChargeExtensionClosedReasonClientClosed =>
      'The client decided not to continue with the extension.';

  @override
  String get driverPostChargeExtensionClosedReasonDeclinedByDriver =>
      'You refused the request for an extension.';

  @override
  String get driverPostChargeExtensionClosedReasonDriverUnavailable =>
      'The extension was terminated because the driver was unavailable.';

  @override
  String get driverPostChargeExtensionClosedReasonDriverNoResponseTimeout =>
      'The extension request expired due to the driver\'s lack of response.';

  @override
  String get driverPostChargeExtensionClosedReasonChargeFailed =>
      'Extra time was ended because the shot failed.';

  @override
  String get driverPostChargeExtensionClosedReasonMaxCycles =>
      'The extension was terminated due to reaching the cycle limit.';

  @override
  String get postChargeExtensionErrorCodeCreditLimit =>
      'Credit limit exceeded to charge the extension.';

  @override
  String get postChargeExtensionErrorCodeInvalidState =>
      'The extension was no longer in a valid state.';

  @override
  String get postChargeExtensionErrorCodeNotOwner =>
      'The action does not belong to the authenticated user.';

  @override
  String get postChargeExtensionErrorCodeRoleMismatch =>
      'The authenticated profile does not have permission for this action.';

  @override
  String get postChargeExtensionErrorCodeAlreadyProcessed =>
      'The action had already been processed.';

  @override
  String get postChargeExtensionErrorCodeDurationOutOfRange =>
      'The requested duration is outside the allowed range.';

  @override
  String get postChargeExtensionErrorCodeDriverUnavailable =>
      'The driver was unavailable.';

  @override
  String get postChargeExtensionErrorCodeDriverNoResponseTimeout =>
      'The driver\'s response time has expired.';

  @override
  String get postChargeExtensionErrorCodePaymentInternal =>
      'An internal error occurred while applying the charge.';

  @override
  String get postChargeExtensionErrorCodeValidationFailed =>
      'The extension data failed validation.';

  @override
  String get driverPostChargeExtensionDriverStatusLoading =>
      'Syncing driver status…';

  @override
  String get driverPostChargeExtensionDriverStatusError =>
      'Driver status unavailable.';

  @override
  String get driverPostChargeExtensionDriverStatusAvailable =>
      'Driver status: available.';

  @override
  String get driverPostChargeExtensionDriverStatusBusyThisTrip =>
      'Driver status: busy in this extension.';

  @override
  String get driverPostChargeExtensionDriverStatusBusyOtherTrip =>
      'Driver status: employed in another service.';

  @override
  String get driverPostChargeExtensionAcceptBlockedBusyOtherTripHint =>
      'Updates the state before accepting. If you remain busy on another service, the request will be refused.';

  @override
  String get driverPostChargeExtensionRefreshDriverStatusAction =>
      'Update status';

  @override
  String get placeSelectionRecentFilter => 'Recent';

  @override
  String get placeSelectionFavoritesFilter => 'Favorites';

  @override
  String get placeSelectionFavoritesEmptyMessage =>
      'No favorites yet. Use the star to save destinations.';

  @override
  String get placeSelectionFavoriteAddAction => 'Add to favorites';

  @override
  String get placeSelectionFavoriteRemoveAction => 'Remove from favorites';

  @override
  String get listFiltersMoreAction => 'More filters';

  @override
  String get listFiltersClearAction => 'Clear';

  @override
  String get listFiltersResetAction => 'Reset filters';

  @override
  String get listFiltersAdjustAction => 'Adjust filters';

  @override
  String get listFiltersApplyAction => 'Apply';

  @override
  String get listFiltersSortNewest => 'Newest';

  @override
  String get listFiltersSortOldest => 'Oldest';

  @override
  String get listFiltersSortNearest => 'Nearest';

  @override
  String get listFiltersSortAlphabetical => 'A-Z';

  @override
  String get listFiltersSortReverseAlphabetical => 'Z-A';

  @override
  String get listFiltersSortHighestBalance => 'Highest balance';

  @override
  String get listFiltersSortLowestBalance => 'Lowest balance';

  @override
  String get listFiltersDateRange => 'Date range';

  @override
  String get listFiltersNoResultsTitle => 'No results';

  @override
  String get listFiltersNoResultsDescription =>
      'Adjust the filters to find results.';

  @override
  String get listFiltersNoAdvancedFilters => 'No advanced filters active.';

  @override
  String get listFiltersLoadMoreAction => 'Load more';

  @override
  String get listFiltersSearchClientTripsHint =>
      'Search by trip, destination, or driver';

  @override
  String get listFiltersSearchDriverTripsHint =>
      'Search by trip, client, or route';

  @override
  String get listFiltersSearchManagerTripsHint =>
      'Search by trip, client, driver, or route';

  @override
  String get listFiltersSearchReservationsHint =>
      'Search by reservation, destination, or series';

  @override
  String get listFiltersSearchAdminUsersHint =>
      'Search by name, email, phone, or ID';

  @override
  String get listFiltersSearchAdminFleetHint =>
      'Search by plate, model, or driver';

  @override
  String get listFiltersSearchAdminBalancesHint =>
      'Search by client, phone, email, or ID';

  @override
  String get listFiltersScopeAll => 'All';

  @override
  String get listFiltersScopeUpcoming => 'Upcoming';

  @override
  String get listFiltersScopePast => 'Past';

  @override
  String get listFiltersClearDateRangeAction => 'Clear range';

  @override
  String get listFiltersStatusLabel => 'Status';

  @override
  String get listFiltersAssignmentLabel => 'Assignment';

  @override
  String get listFiltersAssignmentAssigned => 'Assigned';

  @override
  String get listFiltersAssignmentUnassigned => 'Unassigned';

  @override
  String get listFiltersDebtNegative => 'Negative balance';

  @override
  String get listFiltersDebtOverLimit => 'At limit';

  @override
  String get listFiltersWeekdayLabel => 'Weekday';

  @override
  String get adminReportsSortHighestCost => 'Higher cost';

  @override
  String get adminReportsSortMostTrips => 'More trips';

  @override
  String get adminReportsSortLongestDuration => 'Longer duration';

  @override
  String get adminReportsSortAlphabetical => 'Alphabetical order';

  @override
  String get identityReferenceLabel => 'Reference';

  @override
  String get tripParticipantUnavailable => 'Unavailable';

  @override
  String get tripParticipantsSectionTitle => 'Participants';

  @override
  String get tripParticipantClientLabel => 'Client';

  @override
  String get tripParticipantDriverLabel => 'Driver';

  @override
  String get tripParticipantVehicleLabel => 'Vehicle';

  @override
  String get technicalDetailsTitle => 'Technical details';

  @override
  String get technicalDetailsCopyTooltip => 'Copy';

  @override
  String get technicalDetailsCopiedMessage => 'Value copied.';

  @override
  String get technicalDetailsTripIdLabel => 'Trip ID';

  @override
  String get technicalDetailsClientIdLabel => 'Client ID';

  @override
  String get technicalDetailsDriverIdLabel => 'Driver ID';

  @override
  String get technicalDetailsVehicleIdLabel => 'VehicleID';

  @override
  String get technicalDetailsUpdatedByLabel => 'Updated by';

  @override
  String get technicalDetailsAuditEntryIdLabel => 'Audit ID';

  @override
  String get technicalDetailsAdminIdLabel => 'admin ID';

  @override
  String get technicalDetailsAuditSubjectRawLabel => 'Raw subject';

  @override
  String get managerTripDetailTitle => 'Operational trip details';

  @override
  String get managerTripTitleFallback => 'Trip';

  @override
  String get managerTripStatusUpdatedAtLabel => 'Status updated';

  @override
  String get managerSupportStatusFieldLabel => 'Support status';

  @override
  String get managerSupportStatusFieldRequired => 'Select a support status.';

  @override
  String get managerSupportStatusOpen => 'Open';

  @override
  String get managerSupportStatusInAnalysis => 'In analysis';

  @override
  String get managerSupportStatusWaitingClient => 'Waiting for client';

  @override
  String get managerSupportStatusResolved => 'Resolved';

  @override
  String get managerSupportStatusEscalated => 'Escalated';

  @override
  String get managerSupportStatusNotDefined => 'Not defined';

  @override
  String managerSupportStatusLegacy(Object rawValue) {
    return 'Legacy: $rawValue';
  }

  @override
  String managerSupportStatusLegacyNeedsSelection(Object rawValue) {
    return 'Legacy value \"$rawValue\" is outside policy. Select a valid status to save.';
  }

  @override
  String get managerSupportCancelNotAvailableInCurrentState =>
      'Cancellation is not available in the current state.';

  @override
  String get adminAuditSubjectTripLabel => 'Trip';

  @override
  String get adminAuditSubjectClientLabel => 'Client';

  @override
  String get adminAuditSubjectTariffLabel => 'Tariff';

  @override
  String get settingsChangePasswordAction => 'Change password';

  @override
  String get changePasswordSubtitle =>
      'Confirm your current password and set a new secure password.';

  @override
  String get changePasswordCurrentPasswordLabel => 'Current password';

  @override
  String get changePasswordNewPasswordLabel => 'New password';

  @override
  String get changePasswordConfirmPasswordLabel => 'Confirm new password';

  @override
  String get changePasswordSubmitAction => 'Save new password';

  @override
  String get changePasswordLoading => 'Saving…';

  @override
  String get changePasswordSuccessMessage => 'Password updated successfully.';

  @override
  String get changePasswordMissingFieldsError => 'Fill in all required fields.';

  @override
  String changePasswordMinLengthError(int minLength) {
    return 'The new password must have at least $minLength characters.';
  }

  @override
  String get changePasswordMismatchError =>
      'Password confirmation does not match.';

  @override
  String get changePasswordWrongCurrentPasswordError =>
      'Current password is incorrect.';

  @override
  String get changePasswordWeakPasswordError =>
      'The new password does not meet security requirements.';

  @override
  String get changePasswordRequiresRecentLoginError =>
      'Please confirm your current password again to continue.';

  @override
  String get changePasswordProviderUnsupportedError =>
      'This account does not support password change in this flow.';

  @override
  String get changePasswordGenericError =>
      'Unable to change password. Please try again.';

  @override
  String get forgotPasswordConfirmTitle => 'Confirm help request';

  @override
  String get forgotPasswordConfirmMessage =>
      'Are you sure? We will notify the operations team.';

  @override
  String get forgotPasswordConfirmAction => 'Request help';

  @override
  String get forgotPasswordSubmitHelp => 'Request help';

  @override
  String get forgotPasswordLoadingHelp => 'Sending request…';

  @override
  String get forgotPasswordRequestSentSupportNoticeWithoutPhone =>
      'Request sent. Please go to the service desk to recover access.';

  @override
  String forgotPasswordRequestSentSupportNoticeWithPhone(Object supportPhone) {
    return 'Request sent. Please go to the service desk or call $supportPhone.';
  }

  @override
  String get adminSupportRequestsTitle => 'Support tickets';

  @override
  String get adminSupportRequestsDescription =>
      'Track support requests opened by users.';

  @override
  String get adminSupportSettingsTitle => 'Support contact';

  @override
  String get adminSupportSettingsDescription =>
      'Define the official contact number used in password recovery flow.';

  @override
  String get adminSupportSettingsHeadline => 'Support contact configuration';

  @override
  String get adminSupportSettingsLoadError =>
      'Unable to load support configuration.';

  @override
  String get adminSupportSettingsPhoneLabel => 'Support phone number';

  @override
  String get adminSupportSettingsPhoneRequiredError =>
      'Enter the support phone number.';

  @override
  String get adminSupportSettingsPhoneInvalidError =>
      'Enter a valid phone number.';

  @override
  String get adminSupportSettingsSaveAction => 'Save number';

  @override
  String get adminSupportSettingsSaving => 'Saving…';

  @override
  String get adminSupportSettingsSaveSuccess =>
      'Support number updated successfully.';

  @override
  String get adminSupportSettingsSaveError => 'Unable to save support number.';

  @override
  String get adminSupportSettingsMissingAdminError =>
      'Unable to identify authenticated user to save configuration.';

  @override
  String get adminSupportSettingsLastUpdatedUnknown =>
      'Last update unavailable.';

  @override
  String adminSupportSettingsLastUpdated(Object updatedAt, Object updatedBy) {
    return 'Last update: $updatedAt by $updatedBy.';
  }

  @override
  String get supportRequestsTitle => 'Support tickets';

  @override
  String get supportRequestsEmptyState => 'No pending support tickets.';

  @override
  String get supportRequestsLoadError => 'Unable to load support tickets.';

  @override
  String get supportRequestsResolveAction => 'Mark as resolved';

  @override
  String get supportRequestsResolving => 'Resolving…';

  @override
  String get supportRequestsResolveSuccess => 'Request marked as resolved.';

  @override
  String get supportRequestsResolveError => 'Unable to resolve request.';

  @override
  String get supportRequestsStatusOpen => 'Open';

  @override
  String get supportRequestsStatusResolved => 'Resolved';

  @override
  String get supportRequestsStatusUnknown => 'Unknown status';

  @override
  String get supportRequestsUnknownUser => 'Unidentified user';

  @override
  String get supportRequestsUnknownRole => 'Unknown role';

  @override
  String get supportRequestsUnknownDate => 'Date unavailable';

  @override
  String supportRequestsReference(Object value) {
    return 'Reference $value';
  }

  @override
  String supportRequestsCardSubtitle(Object role, Object requestedAt) {
    return '$role · requested at $requestedAt';
  }

  @override
  String get adminUsersPasswordHelpOpenLabel => 'Password request';

  @override
  String get adminUsersPasswordHelpResolvedLabel => 'Request resolved';

  @override
  String get adminStatusMissingConfigSupportPhone =>
      'Support phone number is not configured';

  @override
  String get adminStatusMissingConfigCtaSupportPhone =>
      'Configure support contact';

  @override
  String get managerNoPermissionTitle => 'No access to module';

  @override
  String get managerNoPermissionDescription =>
      'You do not have permission to access this area. Refresh permissions or contact an administrator.';

  @override
  String get managerPermissionsRefreshAction => 'Refresh permissions';

  @override
  String get managerPermissionsUnconfiguredDescription =>
      'This manager\'s permissions have not been configured yet. Ask an administrator to apply a preset and refresh again.';

  @override
  String get adminManagerPermissionsTitle => 'Manager permissions';

  @override
  String get adminManagerPermissionsDescription =>
      'Configure, per manager, the allowed modules and operational actions.';

  @override
  String get adminManagerPermissionsHeadline =>
      'Operational permission configuration';

  @override
  String get adminManagerPermissionsEmpty =>
      'No managers available for configuration.';

  @override
  String get adminManagerPermissionsLoadError =>
      'Unable to load managers for permission configuration.';

  @override
  String get adminManagerPermissionsNeverUpdated => 'Never updated';

  @override
  String get adminManagerPermissionsUnknownActor => 'unknown actor';

  @override
  String adminManagerPermissionsUpdatedBy(Object updatedAt, Object updatedBy) {
    return 'Updated at $updatedAt by $updatedBy';
  }

  @override
  String get adminManagerPermissionsPresetReadOnly => 'Apply read-only preset';

  @override
  String get adminManagerPermissionsPresetOperational =>
      'Apply operational preset';

  @override
  String get adminManagerPermissionsSaveAction => 'Save permissions';

  @override
  String get adminManagerPermissionsSaveSuccess =>
      'Manager permissions updated successfully.';

  @override
  String get adminManagerPermissionsSaveError =>
      'Unable to save manager permissions.';

  @override
  String get adminManagerPermissionsBulkApplied =>
      'Operational preset applied to unconfigured managers.';

  @override
  String get adminManagerPermissionsConfigured => 'Configured';

  @override
  String get adminManagerPermissionsUnconfigured => 'Unconfigured';

  @override
  String adminManagerPermissionsUnconfiguredCount(Object count) {
    return '$count manager(s) without permission configuration.';
  }

  @override
  String get adminManagerPermissionsApplyOperationalToPending =>
      'Apply operational preset to unconfigured managers';

  @override
  String get managerPermissionViewTrips => 'View trips';

  @override
  String get managerPermissionViewReports => 'View reports';

  @override
  String get managerPermissionViewAudit => 'View audit';

  @override
  String get managerPermissionViewDrivers => 'View drivers';

  @override
  String get managerPermissionViewClients => 'View clients';

  @override
  String get managerPermissionViewSupportRequests => 'View support requests';

  @override
  String get managerPermissionCancelTripBySupport => 'Cancel trip by support';

  @override
  String get managerPermissionUpdateTripSupport => 'Update trip support';

  @override
  String get managerPermissionResolvePasswordHelpRequest =>
      'Resolve password help requests';

  @override
  String get managerPermissionManageEvents => 'Manage events';

  @override
  String get managerPermissionAssignVehicleToDriver => 'Assign vehicle';

  @override
  String get managerPermissionEditDriverStatus => 'Edit driver status';

  @override
  String get retryAction => 'Try again';

  @override
  String get clientTripsLoadingTitle => 'Loading history';

  @override
  String get clientTripsLoadingMessage => 'Getting your latest trips ready.';

  @override
  String get clientTripsEmptyAction => 'Request trip';

  @override
  String get clientTripsLoadingMoreMessage => 'Loading more trips...';

  @override
  String get clientTripsMissingClientError =>
      'Could not resolve the authenticated client.';

  @override
  String get clientTripsLoadError => 'Could not load trips.';

  @override
  String get commonEditAction => 'Edit';

  @override
  String get commonCancelAction => 'Cancel';

  @override
  String get reservationStatusScheduled => 'Scheduled';

  @override
  String get reservationStatusPending => 'Pending';

  @override
  String get reservationStatusConfirmed => 'Confirmed';

  @override
  String get reservationStatusCancelled => 'Cancelled';

  @override
  String get reservationStatusFailed => 'Failed';

  @override
  String get reservationStatusCompleted => 'Completed';

  @override
  String get weekdayMondayShort => 'Mon';

  @override
  String get weekdayTuesdayShort => 'Tue';

  @override
  String get weekdayWednesdayShort => 'Wed';

  @override
  String get weekdayThursdayShort => 'Thu';

  @override
  String get weekdayFridayShort => 'Fri';

  @override
  String get weekdaySaturdayShort => 'Sat';

  @override
  String get weekdaySundayShort => 'Sun';

  @override
  String get weekdayMondayLong => 'Monday';

  @override
  String get weekdayTuesdayLong => 'Tuesday';

  @override
  String get weekdayWednesdayLong => 'Wednesday';

  @override
  String get weekdayThursdayLong => 'Thursday';

  @override
  String get weekdayFridayLong => 'Friday';

  @override
  String get weekdaySaturdayLong => 'Saturday';

  @override
  String get weekdaySundayLong => 'Sunday';

  @override
  String get placeSelectionLoadingDetails => 'Loading place details...';

  @override
  String get placeSelectionPickupPermissionRationale =>
      'We need your location to suggest the pickup. Enter the address manually.';

  @override
  String get placeSelectionCurrentLocationError =>
      'Could not get the current location.';

  @override
  String get placeSelectionPickupSuggestionsError =>
      'Could not get pickup suggestions.';

  @override
  String get placeSelectionPickupSelectedPlaceError =>
      'Could not get the selected pickup.';

  @override
  String get placeSelectionPickupMapUpdateError =>
      'Could not update the pickup on the map.';

  @override
  String get placeSelectionDestinationSuggestionsError =>
      'Could not get destination suggestions.';

  @override
  String get placeSelectionDestinationSelectedPlaceError =>
      'Could not get the selected destination.';

  @override
  String get placeSelectionDestinationMapUpdateError =>
      'Could not update the destination on the map.';

  @override
  String get transportTypeLoadFailed => 'Could not load transport types.';

  @override
  String get transportTypeStandardDescription => 'Comfortable everyday rides.';

  @override
  String get transportTypeXlVanDescription =>
      'More space for groups or luggage.';

  @override
  String get transportTypePremiumDescription =>
      'Extra comfort and service priority.';

  @override
  String transportTypeFallbackDescription(Object typeName) {
    return '$typeName available for this ride.';
  }

  @override
  String get transportTypeEmptyTitle => 'No transport types available yet.';

  @override
  String get transportTypeEmptyDescription =>
      'We\'ll continue with the standard option.';

  @override
  String transportTypeFallbackContinueWith(Object typeName) {
    return 'We\'ll continue with $typeName.';
  }

  @override
  String get operationalReservationsTitle => 'Operational reservations';

  @override
  String get operationalReservationsDescription =>
      'Schedule future rides for clients and assign a driver.';

  @override
  String get operationalReservationsCreateAction => 'New reservation';

  @override
  String get operationalReservationsEmptyTitle =>
      'No upcoming operational reservations.';

  @override
  String get operationalReservationsEmptyDescription =>
      'Reservations scheduled by internal staff will appear here.';

  @override
  String get operationalReservationsLoadError =>
      'Could not load operational reservations.';

  @override
  String get operationalReservationsCancelDialogTitle => 'Cancel reservation?';

  @override
  String get operationalReservationsCancelDialogDescription =>
      'The reservation will be cancelled and will no longer activate a trip.';

  @override
  String get operationalReservationsCancelAction => 'Cancel reservation';

  @override
  String get operationalReservationsCancelled => 'Reservation cancelled.';

  @override
  String get operationalReservationsCancelError =>
      'Could not cancel the reservation.';

  @override
  String get operationalReservationsEditAction => 'Edit';

  @override
  String get operationalReservationsFormCreateTitle =>
      'New operational reservation';

  @override
  String get operationalReservationsFormEditTitle =>
      'Edit operational reservation';

  @override
  String get operationalReservationsClientLabel => 'Client';

  @override
  String get operationalReservationsDriverLabel => 'Driver';

  @override
  String get operationalReservationsScheduledAtLabel => 'Date and time';

  @override
  String get operationalReservationsPickupLabel => 'Pickup';

  @override
  String get operationalReservationsDestinationLabel => 'Destination';

  @override
  String get operationalReservationsTransportTypeLabel => 'Transport type';

  @override
  String get operationalReservationsRequiredFieldError =>
      'Fill in all required fields.';

  @override
  String get operationalReservationsAssignmentUnavailable =>
      'The selected driver is not available for this time.';

  @override
  String get operationalReservationsSaveError =>
      'Could not save the reservation.';

  @override
  String get operationalReservationsPickPlace => 'Select place';

  @override
  String get managerHomeTitle => 'Operations';

  @override
  String get managerHomeHeadline => 'Operations hub';

  @override
  String get managerHomeDescription =>
      'Quick access to trip support and operational driver management.';

  @override
  String get managerHomeModulesTitle => 'Modules';

  @override
  String get managerHomeModuleChatsTitle => 'Trip chats';

  @override
  String get managerHomeModuleChatsDescription =>
      'Operational inbox for trip chats.';

  @override
  String get managerHomeModuleTripsTitle => 'Operational trips';

  @override
  String get managerHomeModuleTripsDescription =>
      'Track trips and perform support actions.';

  @override
  String get managerHomeModuleSupportRequestsTitle => 'Support tickets';

  @override
  String get managerHomeModuleSupportRequestsDescription =>
      'Resolve operational password recovery requests.';

  @override
  String get managerHomeModuleDriversTitle => 'Drivers';

  @override
  String get managerHomeModuleDriversDescription =>
      'Manage operational status and vehicle assignments.';

  @override
  String get managerDriversListTitle => 'Driver list';

  @override
  String get managerDriversEmptyTitle => 'No drivers to show.';

  @override
  String get managerDriversEmptyDescription =>
      'Configured drivers will appear here for operational management.';

  @override
  String get managerHomeModuleReportsTitle => 'Reports';

  @override
  String get managerHomeModuleReportsDescription =>
      'Review operational indicators with filters.';

  @override
  String get managerHomeModuleAuditTitle => 'Audit';

  @override
  String get managerHomeModuleAuditDescription =>
      'Review auditable administrative actions.';

  @override
  String get managerHomeModuleEventsTitle => 'Events';

  @override
  String get managerHomeModuleEventsDescription =>
      'Manage operational alerts and events.';

  @override
  String get managerHomeModuleLockedNote => 'Locked by admin';

  @override
  String get managerHomeLockedModuleDialogTitle => 'Module locked';

  @override
  String get managerHomeLockedModuleDialogMessage =>
      'Locked by admin. Contact an administrator to unlock this module.';

  @override
  String get managerHomePermissionsPendingTitle => 'Permissions pending setup';

  @override
  String get managerHomeNoModulesTitle => 'No module access';

  @override
  String get managerHomeNoModulesDescription =>
      'All operational modules are locked by admin.';

  @override
  String get managerTripsTitle => 'Operational trips';

  @override
  String get managerTripsFilterOpen => 'Open';

  @override
  String get managerTripsFilterFinalized => 'Finalized';

  @override
  String get managerTripsFilterCancelled => 'Cancelled';

  @override
  String get managerTripsEmptyState => 'No operational trips to show.';

  @override
  String get managerTripsLoadError => 'Could not load operational trips.';

  @override
  String get managerTripSupportStatusLabel => 'Support status';

  @override
  String get managerTripNoteLabel => 'Note';

  @override
  String get managerTripReasonLabel => 'Reason';

  @override
  String get managerTripTechnicalCodeLabel => 'Technical code';

  @override
  String get managerTripUnfulfilledReasonUnavailable => 'Unavailable.';

  @override
  String managerTripUnfulfilledNoLocationsWithinKm(Object km) {
    return 'No driver locations within a radius of $km km.';
  }

  @override
  String managerTripUnfulfilledNoAvailableNearPickupWithinKm(Object km) {
    return 'No available drivers near pickup within a radius of $km km.';
  }

  @override
  String get managerTripUnfulfilledPickupMissing =>
      'Pickup point is invalid or missing.';

  @override
  String get managerTripUnfulfilledDestinationMissing =>
      'Destination is invalid or missing.';

  @override
  String get managerTripUnfulfilledNoAvailableDriversStatus =>
      'There are no available drivers at the moment.';

  @override
  String get managerTripUnfulfilledNoVehicleAssignmentForNearbyDrivers =>
      'Nearby drivers have no assigned vehicle.';

  @override
  String get managerTripUnfulfilledNearbyDriversBusy =>
      'Nearby drivers are busy.';

  @override
  String get managerTripUnfulfilledNearbyDriversReservationConflict =>
      'Nearby drivers have a reservation conflict.';

  @override
  String get managerTripUnfulfilledNearbyDriversReservedInBatch =>
      'Nearby drivers were reserved in another assignment.';

  @override
  String get managerTripUnfulfilledNoAssignableCandidate =>
      'Could not assign an eligible driver and vehicle.';

  @override
  String get managerTripUnfulfilledNoEligibleCandidates =>
      'No eligible candidates were found for assignment.';

  @override
  String get managerTripUnfulfilledDriverTimeout =>
      'The assigned driver did not accept within the time limit.';

  @override
  String get managerTripUnfulfilledReasonUnknown =>
      'No driver available (unmapped operational reason).';

  @override
  String get driverBackgroundTrackingDisclosureTitle =>
      'Allow background location';

  @override
  String get driverBackgroundTrackingDisclosureMessage =>
      'During an active trip, we need your location in the background to keep the client and operations updated even with the app minimized. Outside an active trip, the app does not use background location.';

  @override
  String get driverBackgroundTrackingDisclosureContinue => 'Continue';

  @override
  String get driverBackgroundTrackingDisclosureDismiss => 'Not now';

  @override
  String get driverBackgroundTrackingDisabledTitle =>
      'Background location disabled';

  @override
  String get driverBackgroundTrackingDisabledMessage =>
      'With the current permission, the trip is only updated while the app stays open. Allow “Always” in Settings to keep sharing location in the background during the trip.';

  @override
  String get driverBackgroundTrackingPermissionMissingTitle =>
      'Driver location disabled';

  @override
  String get driverBackgroundTrackingPermissionMissingMessage =>
      'Allow location access to update the current trip. Then enable “Always” so the app can keep sharing location in the background while minimized.';

  @override
  String get driverBackgroundTrackingPermissionAction => 'Allow location';

  @override
  String get driverBackgroundTrackingOpenSettingsAction => 'Open settings';

  @override
  String get saveActionLabel => 'Save';

  @override
  String get saveSuccessLabel => 'Changes saved.';

  @override
  String get saveErrorLabel => 'Could not save the changes.';

  @override
  String get retryActionLabel => 'Try again';

  @override
  String get tripPackageManagementTitle => 'Trip packages';

  @override
  String get tripPackageManagementDescription =>
      'Create and maintain prepaid packages with fixed destination, fixed price, and immediate operational reservation.';

  @override
  String get tripPackageManagementHeadline => 'Package catalog';

  @override
  String get tripPackageManagementCreateAction => 'Create package';

  @override
  String get tripPackageManagementEditAction => 'Edit package';

  @override
  String get tripPackageManagementPhotoAction => 'Choose photo';

  @override
  String get tripPackageManagementNameLabel => 'Package name';

  @override
  String get tripPackageManagementNameError =>
      'Enter a name with at least 3 characters.';

  @override
  String get tripPackageManagementDescriptionLabel => 'Description';

  @override
  String get tripPackageManagementDescriptionError =>
      'Enter a description with at least 10 characters.';

  @override
  String get tripPackageManagementOneWayPriceLabel => 'One-way price';

  @override
  String get tripPackageManagementRoundTripPriceLabel => 'Round-trip price';

  @override
  String get tripPackageManagementPriceError => 'Enter a valid price.';

  @override
  String get tripPackageManagementRoundTripPriceError =>
      'Round-trip price must be higher than the one-way price.';

  @override
  String get tripPackageManagementTransportTypeLabel => 'Transport type';

  @override
  String get tripPackageManagementTransportTypeError =>
      'Select a transport type.';

  @override
  String get tripPackageManagementDestinationLabel => 'Fixed destination';

  @override
  String get tripPackageManagementDestinationPlaceholder =>
      'Choose the package destination';

  @override
  String get tripPackageManagementDestinationAction => 'Choose destination';

  @override
  String get tripPackageManagementCheckoutCopyLabel => 'Checkout copy';

  @override
  String get tripPackageManagementCheckoutCopyError =>
      'Enter the text shown during checkout.';

  @override
  String get tripPackageManagementActiveLabel => 'Package active';

  @override
  String get tripPackageManagementPhotoPlaceholder =>
      'Add a photo to present the package.';

  @override
  String get tripPackageManagementEmpty =>
      'There are no configured packages yet.';

  @override
  String get tripPackageManagementDeactivateAction => 'Deactivate';

  @override
  String get tripPackageManagementActivateAction => 'Activate';

  @override
  String get tripPackageManagementActiveChip => 'Active';

  @override
  String get tripPackageManagementInactiveChip => 'Inactive';

  @override
  String get tripPackageManagementLoadError => 'Could not load the packages.';

  @override
  String get tripPackageManagementTransportTypeLoadError =>
      'Could not load the transport types.';

  @override
  String get managerHomeModuleTripPackagesTitle => 'Packages';

  @override
  String get managerHomeModuleTripPackagesDescription =>
      'Manage package catalog, prices, and operational state.';

  @override
  String get managerPermissionManageTripPackages => 'Manage trip packages';

  @override
  String get clientDashboardTripPackagesTitle => 'Packages';

  @override
  String get tripPackageLocationPickerEmpty =>
      'Search an address to choose the location.';

  @override
  String get tripPackageLocationPickerError => 'Could not load locations.';

  @override
  String get clientTripPackagesTitle => 'Trip packages';

  @override
  String get clientTripPackagesHeadline => 'Choose a prepaid package.';

  @override
  String get clientTripPackagesDescription =>
      'Book one-way or round-trip now with a fixed price and destination.';

  @override
  String get clientTripPackagesCatalogTitle => 'Available catalog';

  @override
  String get clientTripPackagesEmpty =>
      'There are no active packages right now.';

  @override
  String get clientTripPackagesBookingsTitle => 'My package bookings';

  @override
  String get clientTripPackagesBookingsEmpty =>
      'You do not have any package bookings yet.';

  @override
  String get clientTripPackagesLoadError => 'Could not load the packages.';

  @override
  String get tripPackageBookingStatusConfirmed => 'Confirmed';

  @override
  String get tripPackageBookingStatusPartiallyUsed => 'Partially used';

  @override
  String get tripPackageBookingStatusPartiallyCancelled => 'Return cancelled';

  @override
  String get tripPackageBookingStatusCompleted => 'Completed';

  @override
  String get tripPackageBookingStatusCancelled => 'Cancelled';

  @override
  String get tripPackageBookingStatusOpsException => 'Waiting for operations';

  @override
  String get tripPackageBookingModeOneWay => 'One-way';

  @override
  String get tripPackageBookingModeRoundTrip => 'Round trip';

  @override
  String get clientTripPackageBookingSectionTitle => 'Booking details';

  @override
  String get clientTripPackagePickupLocationLabel => 'Pickup location';

  @override
  String get clientTripPackagePickupLocationPlaceholder =>
      'Choose the pickup location';

  @override
  String get clientTripPackageOutboundTimeLabel => 'Outbound time';

  @override
  String get clientTripPackageReturnTimeLabel => 'Return time';

  @override
  String get clientTripPackageTimePlaceholder => 'Choose date and time';

  @override
  String get clientTripPackageSelectedPriceLabel => 'Selected price';

  @override
  String get clientTripPackageConfirmAction => 'Confirm package';

  @override
  String get clientTripPackageValidationError =>
      'Fill in the pickup and all required times.';

  @override
  String get clientTripPackageConfirmError => 'Could not confirm the package.';

  @override
  String get clientTripPackageBookingDetailTitle => 'Package details';

  @override
  String get clientTripPackageRefundedLabel => 'Refunded amount';

  @override
  String get clientTripPackageCancelBookingAction => 'Cancel package';

  @override
  String get clientTripPackageCancelReturnAction => 'Cancel return';

  @override
  String get tripPackageLegStatusReserved => 'Reserved';

  @override
  String get tripPackageLegStatusActivating => 'Activating';

  @override
  String get tripPackageLegStatusTripCreated => 'Trip created';

  @override
  String get tripPackageLegStatusCancelled => 'Cancelled';

  @override
  String get tripPackageLegStatusCompleted => 'Completed';

  @override
  String get tripPackageLegStatusOpsException => 'Operational exception';

  @override
  String get clientTripPackageViewTripAction => 'View trip';

  @override
  String get clientTripPackageIncludedBanner =>
      'Included in a prepaid package. This trip does not generate a new charge.';

  @override
  String get operationalIncidentsTitle => 'Operational incidents';

  @override
  String get operationalIncidentsDescription =>
      'Review route deviations, post-service movement, and unauthorized operational vehicle use.';

  @override
  String get operationalMonitoringSettingsTitle =>
      'Operational monitoring settings';

  @override
  String get operationalMonitoringSettingsDescription =>
      'Adjust radii, tolerances and thresholds used to detect and review operational incidents.';

  @override
  String get operationalMonitoringSettingsHeadline =>
      'Operational incident parameters';

  @override
  String get operationalMonitoringSettingsLoadError =>
      'Could not load the operational monitoring configuration.';

  @override
  String get operationalMonitoringSettingsMissingConfigWarning =>
      'The configuration document does not exist yet. Fill in the fields to create it.';

  @override
  String get operationalMonitoringSettingsValidationRequired =>
      'Enter a value for this parameter.';

  @override
  String get operationalMonitoringSettingsValidationInvalid =>
      'Enter a valid number.';

  @override
  String get operationalMonitoringSettingsValidationOutOfRange =>
      'The value is outside the allowed range for this parameter.';

  @override
  String get operationalMonitoringSettingsSaveAction => 'Save parameters';

  @override
  String get operationalMonitoringSettingsSaving => 'Saving...';

  @override
  String get operationalMonitoringSettingsSaveSuccess =>
      'Operational monitoring configuration updated successfully.';

  @override
  String get operationalMonitoringSettingsSaveError =>
      'Could not save the operational monitoring configuration.';

  @override
  String get operationalMonitoringSettingsMissingAdminError =>
      'Could not identify the authenticated user to save the configuration.';

  @override
  String get operationalMonitoringSettingsLastUpdatedUnknown =>
      'Last update unavailable.';

  @override
  String operationalMonitoringSettingsLastUpdated(
    Object dateLabel,
    Object updatedBy,
  ) {
    return 'Last update: $dateLabel by $updatedBy';
  }

  @override
  String get operationalMonitoringSettingsGeofenceTitle => 'Context geofences';

  @override
  String get operationalMonitoringSettingsGeofenceBody =>
      'Base and service geofences are still read from the canonical document. This screen exposes the numeric parameters used by detection.';

  @override
  String get operationalMonitoringSettingsConfiguredLabel => 'Configured';

  @override
  String get operationalMonitoringSettingsNotConfiguredLabel =>
      'Not configured';

  @override
  String operationalMonitoringSettingsBaseGeofenceStatus(Object statusLabel) {
    return 'Base geofence: $statusLabel';
  }

  @override
  String operationalMonitoringSettingsServiceGeofencesStatus(Object count) {
    return 'Service geofences: $count';
  }

  @override
  String get operationalMonitoringSettingsSectionDeviationTitle =>
      'Active trip deviation';

  @override
  String get operationalMonitoringSettingsSectionDeviationBody =>
      'Controls the expected corridor, sustained deviation time and distance tolerances used as supporting evidence.';

  @override
  String get operationalMonitoringSettingsRouteDeviationCorridorLabel =>
      'Route deviation corridor (m)';

  @override
  String get operationalMonitoringSettingsRouteDeviationCorridorHelper =>
      'Maximum distance from the expected route before deviation timing starts.';

  @override
  String get operationalMonitoringSettingsSustainedDeviationThresholdLabel =>
      'Sustained deviation time (s)';

  @override
  String get operationalMonitoringSettingsSustainedDeviationThresholdHelper =>
      'Minimum time outside the corridor before opening an active trip incident.';

  @override
  String get operationalMonitoringSettingsActiveTripVarianceKmLabel =>
      'Active trip variance tolerance (km)';

  @override
  String get operationalMonitoringSettingsActiveTripVarianceKmHelper =>
      'Supporting signal when comparing expected vs actual distance during a trip.';

  @override
  String get operationalMonitoringSettingsActiveTripVariancePctLabel =>
      'Active trip variance tolerance (%)';

  @override
  String get operationalMonitoringSettingsActiveTripVariancePctHelper =>
      'Maximum percentage variance used as supporting evidence.';

  @override
  String get operationalMonitoringSettingsSectionPostDropoffTitle =>
      'Post drop-off';

  @override
  String get operationalMonitoringSettingsSectionPostDropoffBody =>
      'Defines the waiting radius after drop-off, grace period and return-to-base tolerance.';

  @override
  String get operationalMonitoringSettingsDropoffRadiusLabel =>
      'Drop-off waiting radius (m)';

  @override
  String get operationalMonitoringSettingsDropoffRadiusHelper =>
      'Zone considered compliant while the driver remains near the destination.';

  @override
  String get operationalMonitoringSettingsPostDropoffGraceLabel =>
      'Post drop-off grace period (min)';

  @override
  String get operationalMonitoringSettingsPostDropoffGraceHelper =>
      'Time granted after arrival before evaluating non-compliance.';

  @override
  String get operationalMonitoringSettingsPostDropoffAllowanceKmLabel =>
      'Allowed local movement after drop-off (km)';

  @override
  String get operationalMonitoringSettingsPostDropoffAllowanceKmHelper =>
      'Accepted local margin before considering post drop-off operational deviation.';

  @override
  String get operationalMonitoringSettingsPostDropoffVarianceKmLabel =>
      'Return-to-base tolerance (km)';

  @override
  String get operationalMonitoringSettingsPostDropoffVarianceKmHelper =>
      'Maximum km difference on the expected return path.';

  @override
  String get operationalMonitoringSettingsPostDropoffVariancePctLabel =>
      'Return-to-base tolerance (%)';

  @override
  String get operationalMonitoringSettingsPostDropoffVariancePctHelper =>
      'Maximum percentage difference on the expected return path.';

  @override
  String get operationalMonitoringSettingsSectionNoTripTitle =>
      'No active trip';

  @override
  String get operationalMonitoringSettingsSectionNoTripBody =>
      'Applies to operational context without an active trip and without an imminent new assignment.';

  @override
  String get operationalMonitoringSettingsNoTripAllowanceKmLabel =>
      'Allowed local movement with no trip (km)';

  @override
  String get operationalMonitoringSettingsNoTripAllowanceKmHelper =>
      'Local margin tolerated before generating an incident with no active trip.';

  @override
  String get operationalMonitoringSettingsNoTripGraceLabel =>
      'No-trip grace period (min)';

  @override
  String get operationalMonitoringSettingsNoTripGraceHelper =>
      'Time before monitoring operational movement with no active trip.';

  @override
  String get operationalMonitoringSettingsNextAssignmentLookaheadLabel =>
      'Next assignment lookahead (min)';

  @override
  String get operationalMonitoringSettingsNextAssignmentLookaheadHelper =>
      'Suppresses incidents when a new assignment is imminent within this window.';

  @override
  String get operationalMonitoringSettingsSectionTelemetryTitle =>
      'Telemetry and replay';

  @override
  String get operationalMonitoringSettingsSectionTelemetryBody =>
      'Controls stale telemetry, auto-clearance and replay density stored as evidence.';

  @override
  String get operationalMonitoringSettingsStaleTelemetryLabel =>
      'Stale telemetry threshold (s)';

  @override
  String get operationalMonitoringSettingsStaleTelemetryHelper =>
      'If no new location arrives above this limit, monitoring is suppressed.';

  @override
  String get operationalMonitoringSettingsIncidentClearanceLabel =>
      'Auto-clearance time (s)';

  @override
  String get operationalMonitoringSettingsIncidentClearanceHelper =>
      'Continuous compliant time required to automatically resolve the incident.';

  @override
  String get operationalMonitoringSettingsReplayDistanceLabel =>
      'Minimum replay sample distance (m)';

  @override
  String get operationalMonitoringSettingsReplayDistanceHelper =>
      'Minimum distance downsampling for stored replay evidence.';

  @override
  String get operationalMonitoringSettingsReplayIntervalLabel =>
      'Minimum replay sample interval (s)';

  @override
  String get operationalMonitoringSettingsReplayIntervalHelper =>
      'Minimum time downsampling for stored replay evidence.';

  @override
  String get operationalMonitoringSettingsSectionApprovalsTitle =>
      'Operational approvals';

  @override
  String get operationalMonitoringSettingsSectionApprovalsBody =>
      'Adjusts destination arrival confirmation for temporary approvals.';

  @override
  String get operationalMonitoringSettingsApprovalRadiusLabel =>
      'Approved destination arrival radius (m)';

  @override
  String get operationalMonitoringSettingsApprovalRadiusHelper =>
      'Distance used to complete an approval with a specific destination.';

  @override
  String get operationalIncidentsEmptyState =>
      'There are no operational incidents right now.';

  @override
  String get operationalIncidentsLoadError =>
      'Could not load operational incidents.';

  @override
  String get operationalIncidentStatusOpen => 'Open';

  @override
  String get operationalIncidentStatusAcknowledged => 'Acknowledged';

  @override
  String get operationalIncidentStatusApproved => 'Exception approved';

  @override
  String get operationalIncidentStatusDismissed => 'Dismissed';

  @override
  String get operationalIncidentStatusConfirmed => 'Confirmed';

  @override
  String get operationalIncidentExpectedKmLabel => 'Expected km';

  @override
  String get operationalIncidentActualKmLabel => 'Actual km';

  @override
  String get operationalIncidentExtraKmLabel => 'Extra km';

  @override
  String get operationalIncidentVariancePctLabel => 'Variance';

  @override
  String get operationalIncidentMapTitle => 'Route summary';

  @override
  String get operationalIncidentMapSubtitle =>
      'Review the expected route, the recorded movement and the latest known position.';

  @override
  String get operationalIncidentMapSubtitleExpectedOnly =>
      'Review the expected route and the latest known position.';

  @override
  String get operationalIncidentMapSubtitleActualOnly =>
      'Review the recorded movement and the latest known position.';

  @override
  String get operationalIncidentMapSubtitleLatestOnly =>
      'Review the latest known position.';

  @override
  String get operationalIncidentMapStartMarker => 'Start';

  @override
  String get operationalIncidentMapLatestMarker => 'Latest location';

  @override
  String get operationalIncidentMapExpectedRouteMissing =>
      'No expected route is available.';

  @override
  String operationalIncidentMapExpectedRoutePoints(Object count) {
    return 'Expected route: $count points';
  }

  @override
  String get operationalIncidentMapActualPathMissing =>
      'No recorded path is available yet.';

  @override
  String operationalIncidentMapActualPathPoints(Object count) {
    return 'Recorded movement: $count points';
  }

  @override
  String get operationalIncidentMapOnlyLatestLocation =>
      'The map is centered on the latest known position.';

  @override
  String get operationalIncidentMapLimitedDataHint =>
      'There are not enough points yet to draw the full route. The map shows the latest available position.';

  @override
  String get operationalIncidentApproveRepositionTitle => 'Approve reposition';

  @override
  String get operationalIncidentApproveRepositionDescription =>
      'Record a temporary operational exception with mandatory reason and expiry.';

  @override
  String get operationalIncidentDriverFieldLabel => 'Driver';

  @override
  String get operationalIncidentReasonFieldLabel => 'Reason';

  @override
  String get operationalIncidentReasonFieldError =>
      'Enter the reason for the approval.';

  @override
  String get operationalIncidentExpiryFieldLabel => 'Duration';

  @override
  String get operationalIncidentAllowedRadiusFieldLabel => 'Allowed radius (m)';

  @override
  String get operationalIncidentAllowedRadiusFieldHint =>
      'Optional. Example: 300';

  @override
  String get operationalIncidentAllowedRadiusFieldError =>
      'Enter a valid radius in meters.';

  @override
  String get operationalIncidentAllowedRadiusMissingLocationError =>
      'There is no recent location to create the allowed area.';

  @override
  String get operationalIncidentAllowedRadiusHelper =>
      'If you enter a radius, the approval allows movement inside a circular area centered on the current operational location.';

  @override
  String get operationalIncidentApproveAction => 'Approve exception';

  @override
  String get operationalIncidentApproveDescription =>
      'The exception remains auditable and always requires a reason and a bounded expiry.';

  @override
  String get operationalIncidentApproveSuccess =>
      'Operational exception approved.';

  @override
  String get operationalIncidentApproveError =>
      'Could not approve the operational exception.';

  @override
  String get operationalIncidentNoteFieldLabel => 'Note';

  @override
  String get operationalIncidentNoteFieldError =>
      'Enter a note for this action.';

  @override
  String get operationalIncidentAcknowledgeAction => 'Acknowledge';

  @override
  String get operationalIncidentAcknowledgeDescription =>
      'Marks the incident as seen by operations without closing it.';

  @override
  String get operationalIncidentDismissAction => 'Dismiss false positive';

  @override
  String get operationalIncidentDismissDescription =>
      'Closes the incident as a false positive and keeps the decision auditable.';

  @override
  String get operationalIncidentConfirmAction => 'Confirm violation';

  @override
  String get operationalIncidentConfirmDescription =>
      'Closes the incident as confirmed without applying automatic penalties.';

  @override
  String get operationalIncidentNoCandidates =>
      'There are no eligible operational windows for proactive approval.';

  @override
  String get operationalIncidentDetailTitle => 'Incident details';

  @override
  String get operationalIncidentInfoAction => 'How it works';

  @override
  String get operationalIncidentInfoTitle => 'How this incident was created';

  @override
  String get operationalIncidentInfoDescription =>
      'An incident is opened when the vehicle is in a monitored operational context and the system detects sustained movement outside the expected behavior. This can happen during an active trip, after drop-off, or while the vehicle is moving without an assigned trip.\n\nIn this detail view you can review the latest known position, the expected route when available, the recorded movement, the key timestamps, and the decision taken by operations.\n\nThe incident exists for review and audit. In this flow there are no automatic penalties or immediate blocks.';

  @override
  String get operationalIncidentInfoDismissAction => 'Understood';

  @override
  String get operationalIncidentNotFound =>
      'The incident is no longer available.';

  @override
  String get operationalIncidentReviewError =>
      'Could not complete the incident action.';

  @override
  String get operationalIncidentReviewSuccess =>
      'Action recorded successfully.';

  @override
  String get operationalIncidentTripEvidenceTitle => 'Active trip km';

  @override
  String get operationalIncidentPostDropoffEvidenceTitle =>
      'Post-dropoff / return-to-base km';

  @override
  String get operationalIncidentNoTripEvidenceTitle => 'No-trip km';

  @override
  String get operationalIncidentTotalEvidenceTitle =>
      'Total operational-cycle km';

  @override
  String get operationalIncidentLinkedApprovalTitle => 'Linked exception';

  @override
  String get operationalIncidentReviewActionsTitle => 'Review actions';

  @override
  String get operationalIncidentAuditTrailTitle => 'Audit trail';

  @override
  String get operationalIncidentAuditTrailEmpty =>
      'There are no recorded events yet.';

  @override
  String get operationalIncidentTypeActiveTrip =>
      'Sustained active-trip deviation';

  @override
  String get operationalIncidentTypeUnauthorizedMovement =>
      'Unauthorized operational movement';

  @override
  String get operationalIncidentSubreasonAbandonedReturn =>
      'Return to base abandoned';

  @override
  String get operationalIncidentSubreasonNoTripMovement =>
      'Movement with no assigned trip';

  @override
  String get operationalIncidentCurrentStateLabel => 'Current state';

  @override
  String get operationalIncidentTripContextLabel => 'Trip';

  @override
  String get operationalIncidentStartedAtLabel => 'Started';

  @override
  String get operationalIncidentDurationLabel => 'Duration';

  @override
  String get operationalIncidentCurrentLocationLabel => 'Latest known position';

  @override
  String get operationalIncidentKmSummaryLabel => 'Km summary';

  @override
  String get operationalIncidentNoTripLabel => 'No assigned trip';

  @override
  String get operationalIncidentTripContextActiveTrip => 'Trip in progress';

  @override
  String get operationalIncidentTripContextPostDropoff =>
      'Most recent completed trip';

  @override
  String get operationalIncidentTripContextNoClientTrip =>
      'No client trip linked';

  @override
  String get operationalIncidentOperationalWindowLabel => 'Operational context';

  @override
  String get operationalIncidentVehicleLabel => 'Vehicle';

  @override
  String get operationalIncidentNoVehicleLabel => 'No vehicle identified';

  @override
  String get operationalIncidentCoordinatesLabel => 'Coordinates';

  @override
  String get operationalIncidentNoDataLabel => 'No record';

  @override
  String get operationalIncidentOpenLabel => 'Still open';

  @override
  String get operationalIncidentWindowActiveTrip => 'Active trip';

  @override
  String get operationalIncidentWindowPostDropoff => 'Post drop-off';

  @override
  String get operationalIncidentWindowNoTripOperational => 'No assigned trip';

  @override
  String get operationalIncidentTripStartedAtLabel => 'Trip started';

  @override
  String get operationalIncidentDropoffAtLabel => 'Drop-off';

  @override
  String get operationalIncidentPostDropoffWindowLabel => 'Post-dropoff window';

  @override
  String get operationalIncidentResolvedAtLabel => 'Resolved';

  @override
  String get operationalIncidentStatusLabel => 'Status';

  @override
  String get operationalIncidentTimelineTitle => 'Timeline';

  @override
  String get operationalIncidentApprovalStatusActive => 'Active';

  @override
  String get operationalIncidentApprovalStatusExpired => 'Expired';

  @override
  String get operationalIncidentApprovalStatusCompleted => 'Completed';

  @override
  String get operationalIncidentApprovalStatusRevoked => 'Revoked';

  @override
  String get operationalIncidentDecisionNotesTitle => 'Notes and decision';

  @override
  String get operationalIncidentResolutionReasonLabel => 'Resolution reason';

  @override
  String get operationalIncidentReviewNoteLabel => 'Review note';

  @override
  String get operationalIncidentAuditEventCreated => 'Incident created';

  @override
  String get operationalIncidentAuditEventAcknowledged =>
      'Incident acknowledged by operations';

  @override
  String get operationalIncidentAuditEventDismissed =>
      'Incident marked as false positive';

  @override
  String get operationalIncidentAuditEventConfirmed =>
      'Incident confirmed by operations';

  @override
  String get operationalIncidentAuditEventApprovedException =>
      'Operational exception approved';

  @override
  String get operationalIncidentAuditEventAutoResolved =>
      'Incident resolved automatically';

  @override
  String get operationalIncidentAuditEventApprovalCreated =>
      'Operational approval created';

  @override
  String get operationalIncidentAuditEventTelemetryEvidenceUpdated =>
      'Telemetry evidence updated';

  @override
  String get operationalIncidentResolutionDismissedByReviewer =>
      'Closed as a false positive by operations';

  @override
  String get operationalIncidentResolutionConfirmedByReviewer =>
      'Closed as a confirmed violation by operations';

  @override
  String get operationalIncidentResolutionApprovedException =>
      'Closed with an approved operational exception';

  @override
  String get operationalIncidentResolutionReturnedToCompliantPath =>
      'The vehicle returned to the expected route';

  @override
  String get operationalIncidentResolutionEnteredWaitingZone =>
      'The vehicle returned to the allowed waiting zone';

  @override
  String get operationalIncidentResolutionEnteredBase =>
      'The vehicle entered the base';

  @override
  String get operationalIncidentResolutionEnteredServiceGeofence =>
      'The vehicle entered an authorized service area';

  @override
  String get operationalIncidentResolutionNextAssignmentStarted =>
      'A new assignment started';

  @override
  String get operationalIncidentResolutionApprovalBecameActive =>
      'An operational approval became active';

  @override
  String get operationalIncidentResolutionWentOffDuty =>
      'Monitoring ended because the driver went off duty';

  @override
  String get operationalIncidentResolutionStaleTelemetry =>
      'Monitoring was suspended because there was no recent location';

  @override
  String operationalIncidentDurationMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String operationalIncidentDurationHoursMinutes(Object hours, Object minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get operationalStateOnActiveTrip => 'On active trip';

  @override
  String get operationalStatePostDropoffWaiting => 'Post-dropoff waiting';

  @override
  String get operationalStateReturningToBase => 'Returning to base';

  @override
  String get operationalStateAtBase => 'At base';

  @override
  String get operationalStateApprovedReposition => 'Approved reposition';

  @override
  String get operationalStateOperationalIdle => 'Operational idle';

  @override
  String get operationalStateOffDuty => 'Off duty';

  @override
  String get driverOperationalMonitoringTitle =>
      'Operational vehicle monitoring';

  @override
  String get driverOperationalMonitoringBody =>
      'During operational and availability time, the company monitors service vehicle use for operational review and audit. Access is restricted and there are no automatic penalties in this MVP.';

  @override
  String get placeSelectionRecentRemoveAction => 'Remove from recents';

  @override
  String get adminUsersEditPasswordLabel => 'New password';

  @override
  String get adminUsersEditPasswordHint =>
      'Optional. Fill only if you want to change this user\'s password.';

  @override
  String get tripRequestRepeatAction => 'Request again';

  @override
  String get tripRequestTimerRemainingSuffix => 'remaining';

  @override
  String get tripRequestTimerElapsedSuffix => 'elapsed';

  @override
  String get tripRequestTimerLoading => 'Loading timer…';

  @override
  String get tripRequestTimerUnavailable => 'Timer unavailable.';

  @override
  String get tripRequestNoDriversDialogTitle => 'No drivers available';

  @override
  String get tripRequestNoDriversDialogBody =>
      'We could not find an available driver for this trip. If you need help, contact support.';

  @override
  String tripRequestNoDriversDialogBodyWithPhone(Object phone) {
    return 'We could not find an available driver for this trip. If you need help, contact support at $phone.';
  }

  @override
  String get tripRequestSupportCallAction => 'Call support';

  @override
  String get tripRequestSupportCallUnavailable =>
      'Could not start the support call.';

  @override
  String get tripPackageManagementCatalogDescription =>
      'Manage commercial products with fixed destination, fixed price, and allowed transport types.';

  @override
  String get tripPackageManagementFixedPriceDestinationLabel =>
      'Fixed destination';

  @override
  String get tripPackageManagementDestinationPickerTitle =>
      'Select destination';

  @override
  String get tripPackageManagementDestinationPickerHint => 'Search destination';

  @override
  String get tripPackageManagementDestinationRequiredError =>
      'Select the fixed package destination.';

  @override
  String get tripPackageManagementPhotoRequiredError =>
      'A package photo is required.';

  @override
  String get tripPackageManagementFixedPriceLabel => 'Fixed price';

  @override
  String get tripPackageManagementSalesActiveLabel => 'Sales active';

  @override
  String get tripPackageManagementSalesActiveHint =>
      'When disabled, the package no longer appears for new purchases.';

  @override
  String get tripPackageManagementAllowedTransportTypesTitle =>
      'Allowed transport types';

  @override
  String get tripPackageManagementAllowedTransportTypesHint =>
      'The client can only buy this package with one of the transport types below.';

  @override
  String get tripPackageManagementTransportTypeRequiredError =>
      'Select at least one transport type.';

  @override
  String get tripPackageManagementTransportTypeUnavailableError =>
      'The selected transport types are no longer available.';

  @override
  String get tripPackageManagementDeleteAction => 'Delete';

  @override
  String get tripPackageManagementArchiveTitle => 'Archive package';

  @override
  String get tripPackageManagementArchiveBody =>
      'The package stops appearing in the catalog for new purchases. Approved bookings remain valid.';

  @override
  String get tripPackageManagementArchiveSuccess =>
      'Package archived successfully.';

  @override
  String get tripPackageManagementArchiveError =>
      'Could not archive the package.';

  @override
  String get tripPackageManagementDeleteTitle => 'Delete package';

  @override
  String get tripPackageManagementDeleteBody =>
      'Deleting the template blocks new sales. Future approved bookings remain valid until explicitly cancelled.';

  @override
  String get tripPackageManagementDeleteSuccess =>
      'Package deleted successfully.';

  @override
  String tripPackageManagementDeleteSuccessWithRefunds(Object count) {
    return 'Package deleted successfully. Refunded bookings: $count.';
  }

  @override
  String get tripPackageManagementDeleteError =>
      'Could not delete the package.';

  @override
  String get tripPackageManagementPermissionError =>
      'No permission to manage packages. Refresh the session and confirm catalog permission.';

  @override
  String get confirmActionLabel => 'Confirm';

  @override
  String get chatSupportTitle => 'Support';

  @override
  String get chatSupportEmptyTitle => 'Operational support';

  @override
  String get chatSupportEmptyDescription =>
      'Write a message to speak to the operational team.';

  @override
  String get chatUnavailableError => 'Unable to open chat at this time.';

  @override
  String get chatTripChatTitle => 'Trip chat';

  @override
  String get chatTripChatEmptyTitle => 'Trip chat';

  @override
  String get chatTripChatEmptyDescription =>
      'There are no messages yet on this trip.';

  @override
  String get chatNoActiveTrip => 'No active travel to talk about.';

  @override
  String get chatOpsConversationTitle => 'Conversation';

  @override
  String get chatOpsConversationNotFound => 'Conversation not found.';

  @override
  String get chatOpsConversationEmptyTitle => 'Operational conversation';

  @override
  String get chatOpsConversationEmptyDescription =>
      'There are no messages yet.';

  @override
  String get chatOpsConversationLoadError =>
      'The conversation could not be loaded.';

  @override
  String get chatOpsListTitle => 'Conversations';

  @override
  String get chatOpsFilterAll => 'All';

  @override
  String get chatOpsFilterSupport => 'Support';

  @override
  String get chatOpsFilterTrip => 'Trip';

  @override
  String get chatOpsFilterNeedsAttention => 'Needs attention';

  @override
  String get chatOpsEmptyState => 'No conversations to show.';

  @override
  String get chatOpsNoMessages => 'No messages yet.';

  @override
  String get chatOpsLoadError => 'Unable to load conversations.';

  @override
  String chatOpsSupportThreadTitle(Object clientId) {
    return 'Support · $clientId';
  }

  @override
  String chatOpsTripThreadTitle(Object tripId) {
    return 'Travel · $tripId';
  }

  @override
  String get chatMessagesLoadError => 'Unable to load messages.';

  @override
  String get chatComposerHint => 'Write message';

  @override
  String get chatSendAction => 'To send';

  @override
  String get chatClosedNotice => 'This conversation is closed to new messages.';

  @override
  String get chatMessageTimestampNow => 'Now';

  @override
  String get chatSenderRoleClient => 'Customer';

  @override
  String get chatSenderRoleDriver => 'Driver';

  @override
  String get chatSenderRoleAdmin => 'Admin';

  @override
  String get chatSenderRoleManager => 'Manager';

  @override
  String get chatSenderRoleOps => 'Operation';

  @override
  String get chatSenderRoleSystem => 'System';

  @override
  String get chatSenderRoleUnknown => 'Unknown';

  @override
  String get settingsSupportChatAction => 'Contact support';

  @override
  String get clientDashboardSupportCta => 'Support';

  @override
  String get clientTripCurrentBackHomeAction => 'Back to top';

  @override
  String get clientDashboardViewTripAction => 'Track trip';

  @override
  String get clientTripReuseRouteError =>
      'It was not possible to reuse the travel route.';

  @override
  String get clientTripCancelAndRepeatAction => 'Cancel and order again';

  @override
  String get driverActiveTripChatTooltip => 'Open trip chat';

  @override
  String get driverActiveTripOpeningDialog => 'Opening active trip';

  @override
  String get driverTripsLoadingDialog => 'Uploading trips';

  @override
  String driverActiveTripTerminalFeedback(Object status) {
    return 'Trip $status.';
  }

  @override
  String get driverActiveTripSyncingCurrentState =>
      'Syncing the driver\'s current trip status.';

  @override
  String get validationMaxLength240 => 'Enter a maximum of 240 characters.';

  @override
  String get driverHomeViewTripHistoryAction => 'View travel history';

  @override
  String get managerTripSupportSectionTitle => 'Support';

  @override
  String get managerTripOpenChatAction => 'Open trip chat';

  @override
  String get managerTripSaveSupportAction => 'Save support';

  @override
  String get managerTripCancelSupportAction => 'Cancel trip (support)';

  @override
  String get managerTripCancelDialogTitle => 'Cancel trip';

  @override
  String get managerTripOperationalStateSectionTitle => 'Operational state';

  @override
  String get managerTripDriverRefusalsSectionTitle => 'Driver refusals';

  @override
  String get managerTripSupportSavedSuccess => 'Support updated.';

  @override
  String get managerTripNoDriverRefusals => 'Driver refusals: no records.';

  @override
  String get managerTripInternalNoteLabel => 'Internal note';

  @override
  String get validationMaxLength500 => 'Enter a maximum of 500 characters.';

  @override
  String get validationMinLength3 => 'Enter at least 3 characters.';

  @override
  String managerTripLastUpdatedLabel(Object value) {
    return 'Last updated: $value';
  }

  @override
  String managerTripUpdatedByLabel(Object value) {
    return 'Updated by: $value';
  }

  @override
  String get managerTripDetailLoadError => 'Failed to load the trip.';

  @override
  String get authInvalidSessionReauthenticate =>
      'Invalid session. Re-authenticate yourself.';

  @override
  String get managerTripSupportSaveError => 'Failed to save support.';

  @override
  String get managerTripCancelReasonLabel => 'Required reason';

  @override
  String get managerTripCancelReasonRequired =>
      'Enter the cancellation reason.';

  @override
  String get managerTripCancelSuccess => 'Cancellation sent successfully.';

  @override
  String get managerTripCancelError => 'Failed to cancel trip.';

  @override
  String get clientTripPackageBookingCancelSuccess =>
      'Purchase canceled successfully.';

  @override
  String get clientTripPackageBookingCancelError =>
      'Unable to cancel purchase.';

  @override
  String get clientTripPackageBookingCommercialSectionTitle =>
      'Commercial status';

  @override
  String get clientTripPackageBookingStatusLabel => 'Booking status';

  @override
  String get clientTripPackageBookingScheduleLabel => 'Time';

  @override
  String get clientTripPackageBookingPickupLabel => 'Collection';

  @override
  String get clientTripPackageBookingDestinationLabel => 'Destination';

  @override
  String get clientTripPackageBookingTransportLabel => 'Transport';

  @override
  String get clientTripPackageBookingPriceLabel => 'Price';

  @override
  String get clientTripPackageBookingTotalChargedLabel => 'Total charged';

  @override
  String get clientTripPackageBookingTotalRefundedLabel => 'Total refunded';

  @override
  String get clientTripPackageBookingCancellationUntilLabel =>
      'Cancellation by';

  @override
  String get clientTripPackageBookingTeamDecisionLabel => 'Team decision';

  @override
  String get clientTripPackageBookingApprovalRequestLabel =>
      'Request for approval';

  @override
  String get clientTripPackageBookingDecisionDateLabel => 'Decision taken in';

  @override
  String get clientTripPackageBookingDecisionReasonLabel =>
      'Reason for decision';

  @override
  String get clientTripPackageBookingCancellationReasonLabel =>
      'Reason for cancellation';

  @override
  String get clientTripPackageBookingOperationalSectionTitle =>
      'Operational status';

  @override
  String get clientTripPackageBookingReservationLabel => 'Reservation';

  @override
  String get clientTripPackageBookingTripLabel => 'Trip';

  @override
  String get clientTripPackageBookingOperationalStateLabel =>
      'Operational status';

  @override
  String get clientTripPackageBookingOpsQueueLabel => 'Operational queue';

  @override
  String get clientTripPackageBookingOpsIncidentLabel => 'Operational incident';

  @override
  String get clientTripPackageBookingCancelAction => 'Cancel purchase';

  @override
  String get clientTripPackageBookingCancelUnavailable =>
      'This booking can no longer be canceled by the customer.';

  @override
  String get clientTripPackageBookingTripNotCreated => 'Not yet created';

  @override
  String get clientTripPackageFixedDestinationChip => 'Fixed destination';

  @override
  String get clientTripPackageNoMinSeatsChip => 'No minimum seats';

  @override
  String get clientTripPackageBuySectionTitle => 'Buy package';

  @override
  String get clientTripPackageTransportLabel => 'Transport';

  @override
  String get clientTripPackageConfirmPurchaseAction => 'Confirm purchase';

  @override
  String get clientTripPackageAboutTransportTitle => 'About shipping';

  @override
  String get clientTripPackageCancellationTitle => 'Cancellation';

  @override
  String get clientTripPackageSelectPickupTitle => 'Select collection';

  @override
  String get clientTripPackagesFlexChip =>
      'Collection, date and time chosen by you';

  @override
  String get tripPackageOpsTitle => 'Package operation';

  @override
  String get tripPackageOpsQueueSectionTitle => 'Operational queue';

  @override
  String get tripPackageOpsBookingApprovedSuccess =>
      'Booking successfully approved.';

  @override
  String get tripPackageOpsBookingApproveError =>
      'The booking could not be approved.';

  @override
  String get tripPackageOpsRejectDialogTitle => 'Reject booking';

  @override
  String get tripPackageOpsRejectAction => 'Reject';

  @override
  String get tripPackageOpsBookingRejectedSuccess =>
      'Booking successfully rejected.';

  @override
  String get tripPackageOpsBookingRejectError =>
      'The booking could not be rejected.';

  @override
  String tripPackageOpsBookingIdLabel(Object bookingId) {
    return 'Booking: $bookingId';
  }

  @override
  String get tripPackageManagementArchiveAction => 'Archive';

  @override
  String get adminStatementStructuredFiltersTitle => 'Structured filters';

  @override
  String get adminStatementScopeTitle => 'Scope of the extract';

  @override
  String get adminStatementFilterClientButton => 'Filter customer';

  @override
  String get adminStatementAllClientsButton => 'All customers';

  @override
  String get adminStatementFiltersPresetsTitle => 'Filters and presets';

  @override
  String get adminStatementManualChip => 'Manual';

  @override
  String get adminStatementHeaderTitle => 'Extract';

  @override
  String get adminStatementDateColumn => 'Date';

  @override
  String get adminStatementMovementColumn => 'Movement';

  @override
  String get adminStatementClientColumn => 'Customer';

  @override
  String get adminStatementTypeColumn => 'Type';

  @override
  String get adminStatementReasonColumn => 'Reason';

  @override
  String get adminStatementDeltaColumn => 'Delta';

  @override
  String get adminStatementBalanceAfterColumn => 'Balance after';

  @override
  String get adminStatementTripColumn => 'Trip';

  @override
  String get adminStatementDriverColumn => 'Driver';

  @override
  String get adminStatementVehicleColumn => 'Car';

  @override
  String get adminStatementNoClientFound => 'No customers found.';

  @override
  String get adminStatementClientLoadError => 'Unable to load clients.';

  @override
  String get adminClientStatementTitle => 'Customer Statement';

  @override
  String get adminClientStatementSearchHint => 'Search customer';

  @override
  String get adminDriverStatementFilterDriverButton => 'Filter driver';

  @override
  String get adminDriverStatementAllDriversButton => 'All drivers';

  @override
  String get adminDriverStatementHeaderTitle => 'Driver\'s statement';

  @override
  String get adminDriverStatementReferenceColumn => 'Reference';

  @override
  String get adminDriverStatementRequestColumn => 'Order';

  @override
  String get adminDriverStatementStatusColumn => 'State';

  @override
  String get adminDriverStatementKmColumn => 'km';

  @override
  String get adminDriverStatementDurationColumn => 'Duration';

  @override
  String get adminDriverStatementGrossColumn => 'Gross';

  @override
  String get adminDriverStatementDebtColumn => 'Debt';

  @override
  String get adminDriverStatementNoDriverFound => 'No driver found.';

  @override
  String get adminDriverStatementDriverLoadError => 'Unable to load drivers.';

  @override
  String get adminDriverStatementTitle => 'Driver\'s Statement';

  @override
  String get adminDriverStatementSearchHint => 'Search driver';

  @override
  String get adminDriverStatementTotalTripsTooltip =>
      'Total trips attributed to drivers in this statement.';

  @override
  String get adminDriverStatementCompletedTripsTooltip =>
      'Trips from this extract that have reached completed status.';

  @override
  String get adminDriverStatementTotalDurationTooltip =>
      'Total accumulated time of trips included in this statement.';

  @override
  String get adminHomeSupportConversationsTitle => 'Conversations';

  @override
  String get adminHomeSupportConversationsDescription =>
      'Monitor support and travel chats in real time.';

  @override
  String get adminOpsFilterWithDebt => 'With debt';

  @override
  String get adminOpsFilterWithoutDebt => 'No debt';

  @override
  String get adminOpsPanoramaTitle => 'Operational Overview';

  @override
  String get adminOpsPanoramaTripsHeader => 'Trips';

  @override
  String adminOpsPanoramaGroupingLabel(Object mode) {
    return '$mode cluster';
  }

  @override
  String get adminOpsPanoramaGroupColumn => 'Group';

  @override
  String get adminOpsPanoramaRequestsColumn => 'Orders';

  @override
  String get adminOpsPanoramaCompletedColumn => 'Completed';

  @override
  String get adminOpsPanoramaCancelledColumn => 'Canceled';

  @override
  String get adminOpsPanoramaNoShowColumn => 'No-show';

  @override
  String get adminOpsPanoramaKmColumn => 'km';

  @override
  String get adminOpsPanoramaDurationColumn => 'Duration';

  @override
  String get adminOpsPanoramaGrossColumn => 'Gross';

  @override
  String get adminOpsPanoramaDebtColumn => 'Debt';

  @override
  String get adminOpsPanoramaReferenceColumn => 'Reference';

  @override
  String get adminOpsPanoramaClientColumn => 'Customer';

  @override
  String get adminOpsPanoramaEndColumn => 'End';

  @override
  String get adminOpsPanoramaTotalColumn => 'Total';

  @override
  String get adminOpsPanoramaRequestColumn => 'Order';

  @override
  String get adminOpsPanoramaDriverNameHint => 'Legible name or reference';

  @override
  String get adminOpsPanoramaVehicleHint =>
      'License plate or useful identification';

  @override
  String get adminOpsPanoramaViewFiltersTitle => 'View and filters';

  @override
  String get adminOpsPanoramaClearFiltersTooltip => 'Clear filters';

  @override
  String get adminOpsPanoramaDriverColumn => 'Driver';

  @override
  String get adminOpsPanoramaVehicleColumn => 'Vehicle';

  @override
  String get adminOpsPanoramaStatusColumn => 'Status';

  @override
  String get adminOpsPanoramaLimitWarning =>
      'The result exceeds 5,000 rows. This screen shows the current local cap, but full export is blocked until you refine the filters.';

  @override
  String get commonProcessingLabel => 'Processing...';

  @override
  String durationMinutesShort(Object minutes) {
    return '$minutes min';
  }

  @override
  String get tripPackageManagementDeactivateSalesAction => 'Disable sales';

  @override
  String get tripPackageManagementActivateSalesAction => 'Activate sales';

  @override
  String get tripPackageManagementArchivedChip => 'Archived';

  @override
  String get tripPackageManagementSalesBlockedChip => 'Blocked sales';

  @override
  String tripPackageManagementTransportTypesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count types of transport',
      one: '1 type of transport',
    );
    return '$_temp0';
  }

  @override
  String get tripPackageOpsQueueDescription =>
      'Monitor approval, operational window, driver acceptance and package incidents.';

  @override
  String get tripPackageOpsQueueEmpty =>
      'There are no package bookings in the operational queue.';

  @override
  String get tripPackageOpsRejectReasonLabel => 'Reason for rejection';

  @override
  String tripPackageOpsDepartureLabel(Object value) {
    return 'Output: $value';
  }

  @override
  String tripPackageOpsPickupLabel(Object value) {
    return 'Collection: $value';
  }

  @override
  String tripPackageOpsNextActionLabel(Object value) {
    return 'Next action: $value';
  }

  @override
  String tripPackageOpsIncidentLabel(Object value) {
    return 'Incident: $value';
  }

  @override
  String tripPackageOpsReasonLabel(Object value) {
    return 'Reason: $value';
  }

  @override
  String get tripPackageOpsApproveAction => 'Approve';

  @override
  String get tripPackageOpsNoDateDefined => 'No set date';

  @override
  String get tripPackageOpsQueueLoadError =>
      'Unable to load the packages operational queue.';

  @override
  String get clientTripPackagePurchaseDescription =>
      'Choose collection, day, time and transport. The choice of transport is yours and must be suitable for the group you intend to take.';

  @override
  String get clientTripPackagePickupLabel => 'Collection';

  @override
  String get clientTripPackageSelectPickupHint => 'Select collection';

  @override
  String get clientTripPackageDateLabel => 'Date';

  @override
  String get clientTripPackageSelectDateHint => 'Select date';

  @override
  String get clientTripPackageTimeLabel => 'Time';

  @override
  String get clientTripPackageSelectTimeHint => 'Select time';

  @override
  String get clientTripPackageScheduleTimezoneError =>
      'It was not possible to interpret the date and time chosen in the operational timezone.';

  @override
  String get clientTripPackagePortugalScheduleLabel => 'Time in Portugal';

  @override
  String get clientTripPackageBasePriceLabel => 'Base price';

  @override
  String get clientTripPackageAdjustmentLabel => 'Adjustment';

  @override
  String get clientTripPackageTotalChargeLabel => 'Total to be charged';

  @override
  String get clientTripPackageLateCancellationWarning =>
      'Purchase permitted, but you will no longer be able to cancel this package through the app.';

  @override
  String get clientTripPackageAboutTransportBody =>
      'We do not collect numbers of people. Choose transport that suits the group you intend to take.';

  @override
  String get clientTripPackageCancellationBody =>
      'You can cancel up to 1 hour before the scheduled time. Within the last hour, cancellation by the customer becomes unavailable.';

  @override
  String get clientTripPackagePickupRequiredError => 'Select collection.';

  @override
  String get clientTripPackageScheduleRequiredError =>
      'Select a valid date and time.';

  @override
  String get clientTripPackagesPurchaseDescription =>
      'Choose a package, define collection, date, time and transportation suitable for your group.';

  @override
  String clientTripPackageTransportOptionsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transport options',
      one: '1 transport option',
    );
    return '$_temp0';
  }

  @override
  String clientTripPackageCommercialStatusLabel(Object status) {
    return 'Commercial status: $status';
  }

  @override
  String get reportExportCsv => 'Export CSV';

  @override
  String get reportExportXlsx => 'Export XLSX';
}
