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
  String get routeLoginTitle => 'Login';

  @override
  String get routeClientHomeTitle => 'Client Home';

  @override
  String get routeDriverHomeTitle => 'Driver Home';

  @override
  String get routeDriverRequestsTitle => 'Incoming Requests';

  @override
  String get routeTripTitle => 'Trip';

  @override
  String get routeChatTitle => 'Chat';

  @override
  String get routePaymentSummaryTitle => 'Payment';

  @override
  String get routeTripRatingTitle => 'Rate trip';

  @override
  String get routeOnboardingTitle => 'Welcome';

  @override
  String get routeNotFoundTitle => 'Not Found';

  @override
  String get routeNotFoundMessage => 'The requested page was not found.';

  @override
  String get chatMissingTripMessage =>
      'Chat is unavailable without an active trip.';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Local Transport';

  @override
  String get onboardingWelcomeMessage =>
      'See nearby drivers and trips on the map after you sign in.';

  @override
  String get onboardingStartAction => 'Get started';

  @override
  String get onboardingBackAction => 'Back';

  @override
  String get backAction => 'Back';

  @override
  String get onboardingLocationTitle => 'Location helps';

  @override
  String get onboardingLocationMessage =>
      'Your location helps us show nearby drivers and improve pickup accuracy.';

  @override
  String get onboardingLocationAllowAction => 'Allow location';

  @override
  String get onboardingLocationSkipAction => 'Not now';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle =>
      'Enter your work credentials to access Local Transport.';

  @override
  String get authFailureTitle => 'Unable to sign in';

  @override
  String get dismissAction => 'Dismiss';

  @override
  String get skipAction => 'Skip';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get accountAction => 'Account';

  @override
  String get accountSheetTitle => 'Your account';

  @override
  String get accountSheetSubtitle => 'Manage your session and preferences';

  @override
  String get accountSheetSignedInLabel => 'Signed in';

  @override
  String get accountSheetPreferencesHint =>
      'Preferences will be available soon.';

  @override
  String get logoutAction => 'Sign out';

  @override
  String get logoutConfirmTitle => 'Sign out?';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to sign out?';

  @override
  String get logoutFailedMessage => 'Unable to sign out. Please try again.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'client@localtransport.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get loginCta => 'Login';

  @override
  String get authMissingCredentials => 'Email and password are required.';

  @override
  String get authInvalidEmail => 'The email address is invalid.';

  @override
  String get authInvalidCredentials => 'The email or password is incorrect.';

  @override
  String get authUnsupportedRole => 'The account role is not supported.';

  @override
  String get authGenericError =>
      'Unable to sign in right now. Please try again.';

  @override
  String get fieldRequiredError => 'Required';

  @override
  String clientHomeGreeting(Object name) {
    return 'Hi, $name';
  }

  @override
  String get clientHomeSubtitle => 'Plan your next ride with comfort.';

  @override
  String get clientHomeServiceArea => 'Cabo Verde';

  @override
  String get clientHomeSheetTitle => 'Nearby rides';

  @override
  String get clientHomeRequestSheetTitle => 'Request a ride';

  @override
  String get clientHomeCompactSearchPlaceholder => 'Set pickup and destination';

  @override
  String get clientHomeRideOptionsTitle => 'Ride options';

  @override
  String get clientHomeRecentDestinationsTitle => 'Recent destinations';

  @override
  String get clientHomeFavoriteLocationsTitle => 'Favorites';

  @override
  String get clientHomeFavoriteLocationsEmptyMessage => 'No favorites yet.';

  @override
  String get clientHomeSuggestedDestinationsTitle => 'Suggested destinations';

  @override
  String get clientHomeMatchedLocationsTitle => 'Matched locations';

  @override
  String get clientHomeMatchedLocationsEmptyMessage => 'No locations found.';

  @override
  String get clientHomeMatchedLocationsLoadFailedMessage =>
      'Unable to load matched locations.';

  @override
  String get clientHomeSetDestinationTitle => 'Set your destination';

  @override
  String get clientHomeDragMapHint => 'Drag map to move pin';

  @override
  String get clientHomeUpdatingLocationLabel => 'Updating location…';

  @override
  String get clientHomeLocatingPickupLabel => 'Locating…';

  @override
  String get pickupLocationStatusLocating => 'Locating…';

  @override
  String get pickupLocationStatusFailed =>
      'Couldn\'t get location. Search or drag the map.';

  @override
  String get clientHomeStartTypingMessage => 'Start typing to see suggestions.';

  @override
  String get clientHomeSearchDestinationCta => 'Search destination';

  @override
  String get clientHomeRecenterAction => 'Center map';

  @override
  String get clientHomeSelectedLocationLabel => 'Selected location';

  @override
  String get clientHomePinnedLocationLabel => 'Pinned location';

  @override
  String get clientHomePlanRideTitle => 'Plan your ride';

  @override
  String dashboardGreeting(Object name) {
    return 'Good afternoon, $name';
  }

  @override
  String get dashboardGuestName => 'Guest';

  @override
  String get dashboardSubtitle => 'Ready when you are.';

  @override
  String get dashboardWhereToPlaceholder => 'Where to?';

  @override
  String get dashboardQuickActionsTitle => 'Quick actions';

  @override
  String get dashboardQuickHomeTitle => 'Home';

  @override
  String get dashboardQuickHomeSubtitle => 'Rua da Liberdade 210';

  @override
  String get dashboardQuickWorkTitle => 'Work';

  @override
  String get dashboardQuickWorkSubtitle => 'Avenida do Comércio 45';

  @override
  String get dashboardQuickSavedTitle => 'Saved places';

  @override
  String get dashboardQuickSavedSubtitle => 'Your favorites list';

  @override
  String get dashboardQuickRecentTitle => 'Recent';

  @override
  String get dashboardQuickRecentSubtitle => 'Last visited spot';

  @override
  String get dashboardRecentDestinationOneTitle => 'Mercado Central';

  @override
  String get dashboardRecentDestinationOneSubtitle => 'Praça do Município 12';

  @override
  String get dashboardRecentDestinationTwoTitle => 'Estação do Oriente';

  @override
  String get dashboardRecentDestinationTwoSubtitle => 'Av. Dom João II';

  @override
  String get dashboardRecentDestinationThreeTitle => 'Parque da Cidade';

  @override
  String get dashboardRecentDestinationThreeSubtitle => 'Rua do Lago 8';

  @override
  String get pickupInputHint => 'Current location';

  @override
  String get destinationPromptPlaceholder => 'Where to?';

  @override
  String get destinationInputTitle => 'Where to?';

  @override
  String get destinationInputLabel => 'Destination';

  @override
  String get destinationInputHint => 'Enter an address or place';

  @override
  String get destinationInputHelper =>
      'You can fine-tune the destination on the map later.';

  @override
  String get locationEnableHintMessage => 'Enable location for faster pickup.';

  @override
  String get locationEnableHintAction => 'Enable';

  @override
  String get searchOfflineMessage =>
      'Offline — choose from recents or favorites.';

  @override
  String get searchNoResultsTitle => 'No results.';

  @override
  String get searchNoResultsHint => 'Try a more specific address.';

  @override
  String get rideOptionsLoadFailedMessage => 'Unable to load ride options.';

  @override
  String get destinationSuggestionsLoadFailedMessage =>
      'Unable to load destination suggestions.';

  @override
  String get rideOptionBasicLabel => 'Basic';

  @override
  String get rideOptionBasicDescription => 'Everyday comfort';

  @override
  String get rideOptionPremiumLabel => 'Premium';

  @override
  String get rideOptionPremiumDescription => 'Extra space and quiet';

  @override
  String get rideOptionSharedLabel => 'Shared';

  @override
  String get rideOptionSharedDescription => 'Lower fare with stops';

  @override
  String rideOptionEtaLabel(Object eta) {
    return 'ETA $eta';
  }

  @override
  String get destinationSuggestionHomeLabel => 'Home';

  @override
  String get destinationSuggestionHomeSubtitle => 'Saved address';

  @override
  String get destinationSuggestionWorkLabel => 'Work';

  @override
  String get destinationSuggestionWorkSubtitle => 'Frequent destination';

  @override
  String get destinationSuggestionAirportLabel => 'Airport';

  @override
  String get destinationSuggestionAirportSubtitle => 'Main terminal';

  @override
  String get destinationSuggestionCityCenterLabel => 'City center';

  @override
  String get destinationSuggestionCityCenterSubtitle => 'Central district';

  @override
  String get destinationSuggestionTrainStationLabel => 'Train station';

  @override
  String get destinationSuggestionTrainStationSubtitle => 'Main platform';

  @override
  String driverHomeGreeting(Object name) {
    return 'Hi, $name';
  }

  @override
  String get driverHomeSubtitle => 'Stay ready to accept new trips.';

  @override
  String get availableDriversTitle => 'Available drivers';

  @override
  String get driverAvailabilityLoadFailed =>
      'Unable to load driver availability.';

  @override
  String get noDriversAvailable => 'No drivers are currently available.';

  @override
  String get driverStatusOnline => 'Online';

  @override
  String get driverStatusOffline => 'Offline';

  @override
  String get mapUnavailableTitle => 'Map unavailable';

  @override
  String get mapDisabledMessage => 'Google Maps is disabled for this build.';

  @override
  String get mapUnavailableWebMessage => 'Google Maps is not available on web.';

  @override
  String get mapMissingApiKeyMessage => 'Google Maps API key is missing.';

  @override
  String get mapPlatformUnavailableMessage =>
      'Maps platform integration is unavailable.';

  @override
  String get mapPlatformErrorMessage =>
      'Unable to verify Google Maps availability.';

  @override
  String get mapUnavailableMessage => 'Google Maps is unavailable.';

  @override
  String get mapDisabledTrackingMessage =>
      'Google Maps is disabled for this build. Track trips on mobile instead.';

  @override
  String get mapDisabledNavigationMessage =>
      'Google Maps is disabled for this build. Use the mobile app for navigation.';

  @override
  String get defaultClientName => 'Client';

  @override
  String get defaultDriverName => 'Driver';

  @override
  String get locationAccessNeededTitle => 'Location access needed';

  @override
  String get locationAccessNeededMessage =>
      'Enable location to show your position on the map.';

  @override
  String get locationBlockedTitle => 'Location blocked';

  @override
  String get locationBlockedMessage =>
      'Open settings to allow location for Local Transport.';

  @override
  String get locationUnavailableTitle => 'Location unavailable';

  @override
  String get locationPermissionCheckFailed =>
      'Unable to check location permission.';

  @override
  String get locationPermissionRequestFailed =>
      'Unable to request location permission.';

  @override
  String get locationPermissionOpenSettingsFailed =>
      'Unable to open settings right now.';

  @override
  String get allowAction => 'Allow';

  @override
  String get openSettingsAction => 'Open settings';

  @override
  String get locationBroadcastNeededMessage =>
      'Enable location to broadcast your position to riders.';

  @override
  String get locationBlockedSettingsMessage =>
      'Open settings to enable location permissions.';

  @override
  String get driversUnavailableTitle => 'Drivers unavailable';

  @override
  String get driversLoadFailedMessage => 'Unable to load drivers right now.';

  @override
  String get requestTripCta => 'Request trip';

  @override
  String get selectDriverToContinueHelper => 'Select a driver to continue';

  @override
  String get driverSelectedLabel => 'Driver selected';

  @override
  String continueWithDriverCta(Object driverName) {
    return 'Continue with $driverName';
  }

  @override
  String welcomeDriver(Object name) {
    return 'Welcome, $name';
  }

  @override
  String get driverOnlineStatus => 'You are online';

  @override
  String get driverOfflineStatus => 'You are offline';

  @override
  String get driverAvailabilityWatchFailed => 'Unable to load availability.';

  @override
  String get driverAvailabilityUpdateFailed => 'Unable to update availability.';

  @override
  String get noActiveTripTitle => 'No active trip';

  @override
  String get noActiveTripMessage =>
      'Check incoming requests to accept your next ride.';

  @override
  String get viewIncomingRequestsCta => 'View incoming requests';

  @override
  String get currentTripTitle => 'Current trip';

  @override
  String tripClientLabel(Object client) {
    return 'Client: $client';
  }

  @override
  String tripPickupLabel(Object location) {
    return 'Pickup: $location';
  }

  @override
  String tripDestinationLabel(Object location) {
    return 'Destination: $location';
  }

  @override
  String get tripStatusLabel => 'Status';

  @override
  String get tripFareLabel => 'Fare';

  @override
  String get tripDistanceLabel => 'Distance';

  @override
  String get tripWaitingLabel => 'Waiting time';

  @override
  String get tripDurationLabel => 'Trip duration';

  @override
  String get tripEtaLabel => 'ETA';

  @override
  String get paymentSummaryTitle => 'Payment summary';

  @override
  String get paymentSummarySubtitle =>
      'Review the trip breakdown and confirm how you want to pay.';

  @override
  String get paymentSummaryFailedTitle => 'Payment details unavailable';

  @override
  String get paymentDetailsLoadFailedMessage =>
      'Unable to load the payment details right now.';

  @override
  String get paymentMethodUpdateFailedMessage =>
      'Unable to update the payment method right now.';

  @override
  String get paymentBreakdownTitle => 'Trip breakdown';

  @override
  String get paymentDistanceLabel => 'Distance';

  @override
  String get paymentDurationLabel => 'Duration';

  @override
  String get paymentTotalLabel => 'Total fare';

  @override
  String get paymentMethodSectionTitle => 'Payment method';

  @override
  String paymentMethodCardLabel(Object lastFour) {
    return 'Card •••• $lastFour';
  }

  @override
  String get paymentMethodCashLabel => 'Cash';

  @override
  String get paymentMethodWalletLabel => 'Wallet';

  @override
  String get paymentContinueCta => 'Continue to rating';

  @override
  String get tripRatingTitle => 'Rate your trip';

  @override
  String get tripRatingSubtitle =>
      'Share feedback to help us improve the experience.';

  @override
  String get tripRatingPrompt => 'How was the ride?';

  @override
  String get tripRatingFeedbackLabel => 'Additional feedback (optional)';

  @override
  String get tripRatingFeedbackHint => 'Share anything we should know';

  @override
  String get tripRatingSubmitCta => 'Submit rating';

  @override
  String get tripRatingFailedTitle => 'Rating not submitted';

  @override
  String get tripRatingSubmitFailedMessage =>
      'Unable to submit your rating right now.';

  @override
  String priceValue(Object price) {
    return '$price';
  }

  @override
  String distanceValue(Object distance) {
    return '$distance km';
  }

  @override
  String durationMinutesValue(Object minutes) {
    return '$minutes min';
  }

  @override
  String get openTripDetailsCta => 'Open trip details';

  @override
  String get tripStatusRequested => 'Requested';

  @override
  String get tripStatusAccepted => 'Accepted';

  @override
  String get tripStatusArrived => 'Arrived';

  @override
  String get tripStatusInProgress => 'In progress';

  @override
  String get tripStatusAtDestination => 'Arrived at destination';

  @override
  String get tripStatusExtensionWindow => 'Extension window (1 min)';

  @override
  String get tripStatusCompleted => 'Completed';

  @override
  String get tripStatusCancelled => 'Cancelled';

  @override
  String get acceptTripCta => 'Accept trip';

  @override
  String get markArrivalCta => 'Mark arrival';

  @override
  String get startTripCta => 'Start trip';

  @override
  String get endTripCta => 'End trip';

  @override
  String tripStatusLabelValue(Object status) {
    return 'Status: $status';
  }

  @override
  String tripFareValue(Object price) {
    return 'Fare: $price';
  }

  @override
  String get requestTripTitle => 'Request trip';

  @override
  String get pickupLabel => 'Pickup';

  @override
  String get destinationLabel => 'Destination';

  @override
  String get locationPending => 'Waiting for confirmation';

  @override
  String get locationConfirmed => 'Location confirmed';

  @override
  String get tripUpdateFailedTitle => 'Trip update failed';

  @override
  String get confirmPickupCta => 'Confirm pickup';

  @override
  String get confirmDestinationCta => 'Continue';

  @override
  String get confirmRequestCta => 'Confirm request';

  @override
  String get cancelRequestCta => 'Cancel request';

  @override
  String get cancelRequestConfirmTitle => 'Cancel request?';

  @override
  String get cancelRequestConfirmMessage =>
      'Cancelling removes the request immediately.';

  @override
  String cancelRequestPolicyWindowMessage(Object duration) {
    return 'Free cancellation for $duration.';
  }

  @override
  String get cancelRequestPolicyUnavailableMessage =>
      'Unable to load the cancellation policy right now.';

  @override
  String get cancelRequestKeepCta => 'Keep request';

  @override
  String get cancelRequestConfirmCta => 'Confirm cancellation';

  @override
  String get cancelTripTitle => 'Cancel trip?';

  @override
  String get cancelTripMessage => 'Cancelling ends the trip immediately.';

  @override
  String get cancelTripKeepCta => 'Keep trip';

  @override
  String get cancelTripConfirmCta => 'Confirm cancellation';

  @override
  String cancelTripBeforeArrivalFeeMessage(Object amount) {
    return 'Cancellation fee before arrival: $amount';
  }

  @override
  String cancelTripAfterArrivalFeeMessage(Object amount) {
    return 'Cancellation fee after arrival: $amount';
  }

  @override
  String get cancelTripNoFeeMessage => 'No cancellation fee.';

  @override
  String get cancelTripFeeUnavailableMessage =>
      'Unable to calculate cancellation fee.';

  @override
  String get contactDriverCta => 'Contact driver';

  @override
  String get driverRatingLabel => 'Rating';

  @override
  String get driverRatingUnavailable => 'No ratings yet';

  @override
  String get reviewConfirmationCardTitle => 'Driver & estimate';

  @override
  String get valueUnavailable => 'Unavailable';

  @override
  String get clearAction => 'Clear';

  @override
  String get clearDestinationLabel => 'Clear destination';

  @override
  String get estimatedFareTitle => 'Estimated fare';

  @override
  String get selectPickupTitle => 'Confirm pickup';

  @override
  String get selectPickupDescription =>
      'Move the map to the pickup point and confirm.';

  @override
  String get selectDestinationTitle => 'Where to?';

  @override
  String get confirmDestinationTitle => 'Confirm destination';

  @override
  String get selectDestinationDescription =>
      'Move the map to the destination and confirm.';

  @override
  String get reviewConfirmTitle => 'Review & confirm';

  @override
  String get reviewConfirmDescription =>
      'Review the estimate and confirm the request.';

  @override
  String get tripEstimateFailedMessage => 'Unable to estimate the trip.';

  @override
  String get tripRequestFailedMessage => 'Unable to request the trip.';

  @override
  String get tripWatchFailedMessage => 'Unable to watch the trip.';

  @override
  String get tripInTripTitle => 'Trip in progress';

  @override
  String get tripInTripEtaLabel => 'ETA to destination';

  @override
  String get tripInTripDistanceLabel => 'Distance remaining';

  @override
  String get tripUpdateFailedMessage => 'Unable to update the trip.';

  @override
  String get tripTrackingTitle => 'Trip tracking';

  @override
  String get tripDataUnavailableMessage => 'Trip data is not available yet.';

  @override
  String get waitingForTripDetailsMessage => 'Waiting for trip details...';

  @override
  String get etaCountdownLabel => 'Estimated arrival';

  @override
  String etaCountdownValue(Object minutes, Object seconds) {
    return '$minutes:$seconds';
  }

  @override
  String driverLabel(Object name) {
    return 'Driver: $name';
  }

  @override
  String get driverNameLabel => 'Driver';

  @override
  String get vehicleInfoLabel => 'Vehicle';

  @override
  String vehicleLabel(Object model, Object plate) {
    return 'Vehicle: $model • $plate';
  }

  @override
  String get shareEtaTitle => 'Trip ETA';

  @override
  String get shareEtaSubject => 'Trip ETA';

  @override
  String get shareEtaDriverLabel => 'Driver:';

  @override
  String get shareEtaClientLabel => 'Client:';

  @override
  String get shareEtaEtaLabel => 'Estimated arrival:';

  @override
  String get shareEtaFooterLabel => 'Sent via';

  @override
  String get chatTitle => 'Chat';

  @override
  String get shareEtaCta => 'Share ETA';

  @override
  String get safetyEmergencyCta => 'Safety/Emergency';

  @override
  String get openInGoogleMapsCta => 'Open in Google Maps';

  @override
  String get cancelTripCta => 'Cancel trip';

  @override
  String get safetySheetTitle => 'Need help?';

  @override
  String get safetySheetSubtitle =>
      'Contact emergency services or support for immediate assistance.';

  @override
  String get safetyEmergencyNumber => '112';

  @override
  String get safetySupportNumber => '800123456';

  @override
  String safetyEmergencyCallCta(Object number) {
    return 'Call emergency services ($number)';
  }

  @override
  String safetySupportCallCta(Object number) {
    return 'Call support ($number)';
  }

  @override
  String get activeTripTitle => 'Active trip';

  @override
  String get routeUpdateTitle => 'Route update';

  @override
  String get routeUpdateFailedMessage => 'Unable to update the route.';

  @override
  String get noActiveTripAssignedMessage => 'No active trip assigned yet.';

  @override
  String get noActiveTripIncomingMessage =>
      'Head to incoming requests to accept a ride.';

  @override
  String get driverTripWatchFailed => 'Unable to load the active trip.';

  @override
  String get driverTripUpdateFailed => 'Unable to update the trip.';

  @override
  String get incomingRequestsTitle => 'Incoming requests';

  @override
  String incomingRequestsSubtitle(Object name) {
    return 'Hello $name, review and respond to assigned requests.';
  }

  @override
  String get requestsTitle => 'Requests';

  @override
  String get requestsUnavailableTitle => 'Requests unavailable';

  @override
  String get requestsLoadFailedMessage =>
      'Unable to load trip requests right now.';

  @override
  String get noIncomingRequestsMessage => 'No incoming requests right now.';

  @override
  String tripIdLabel(Object id) {
    return 'Trip $id';
  }

  @override
  String get tripIdTitle => 'Trip ID';

  @override
  String get tripReceiptTitle => 'Trip receipt';

  @override
  String get tripReceiptBreakdownTitle => 'Fare breakdown';

  @override
  String get totalFareLabel => 'Total fare';

  @override
  String get fareMultiplierLabel => 'Fare multiplier';

  @override
  String get doneCta => 'Done';

  @override
  String tripRouteSummary(Object pickup, Object destination) {
    return 'Pickup $pickup → $destination';
  }

  @override
  String tripRouteLabelsSummary(Object pickup, Object destination) {
    return '$pickup → $destination';
  }

  @override
  String get selectRequestMessage => 'Select a request to see details.';

  @override
  String get tripPreviewTitle => 'Trip preview';

  @override
  String get tripPreviewRouteDetailsTitle => 'Route details';

  @override
  String get tripPreviewFareBreakdownTitle => 'Fare breakdown';

  @override
  String get tripPreviewDisclaimerTitle => 'Disclaimer';

  @override
  String get tripPreviewEstimatedFareLabel => 'Estimated fare';

  @override
  String get tripPreviewEstimatedEtaLabel => 'ETA to pickup';

  @override
  String get tripPreviewDriversAvailableLabel => 'Drivers available';

  @override
  String get tripPreviewAvailabilityLabel => 'Availability';

  @override
  String get tripPreviewAvailabilityHigh => 'High availability';

  @override
  String get tripPreviewAvailabilityLimited => 'Limited availability';

  @override
  String get tripPreviewAvailabilityNone => 'No availability';

  @override
  String get tripPreviewCancellationSectionTitle => 'Cancellation';

  @override
  String get tripPreviewCancellationPolicyLabel => 'Cancellation policy';

  @override
  String tripPreviewCancellationPolicySummary(Object minutes) {
    return 'Free cancellation within $minutes minutes';
  }

  @override
  String get tripPreviewCancellationPolicyDetails =>
      'After the free cancellation window, standard cancellation fees apply.';

  @override
  String get tripPreviewMockDataDisclaimer =>
      'Estimates are calculated based on current data and may vary upon request confirmation.';

  @override
  String get tripPreviewLearnMoreCta => 'Learn more';

  @override
  String get tripPreviewCalculatingMessage => 'Calculating…';

  @override
  String get tripPreviewEstimateFailedTitle => 'Estimates unavailable';

  @override
  String get tripPreviewEstimateFailedMessage =>
      'Couldn\'t calculate estimates right now.';

  @override
  String get estimatingMessage => 'Calculating estimate...';

  @override
  String get unavailableMessage => 'Unavailable';

  @override
  String estimatedFareValue(Object price) {
    return 'Estimated fare: $price';
  }

  @override
  String get requestUpdateFailedMessage => 'Unable to update the request.';

  @override
  String get rejectTripCta => 'Reject';

  @override
  String get chatUnavailableTitle => 'Chat unavailable';

  @override
  String get chatMessageHint => 'Message the driver';

  @override
  String get chatSenderClientLabel => 'Client';

  @override
  String get chatSenderDriverLabel => 'Driver';

  @override
  String get chatSenderAdminLabel => 'System';

  @override
  String get sendMessageAction => 'Send';

  @override
  String get chatEmptyMessage => 'No messages yet.';

  @override
  String get chatWatchFailedMessage => 'Unable to load chat updates right now.';

  @override
  String get chatSendFailedMessage => 'Unable to send message right now.';

  @override
  String get routePreviewTitle => 'Route preview';

  @override
  String get routePreviewMessage => 'Showing a simplified route overview.';

  @override
  String get expandAction => 'Expand';

  @override
  String get collapseAction => 'Collapse';

  @override
  String clientDriversAvailableCount(Object count) {
    return '$count drivers nearby';
  }

  @override
  String driverIncomingTripsCount(Object count) {
    return '$count requests waiting';
  }

  @override
  String get routeAdminHomeTitle => 'Admin Home';

  @override
  String get clientTabHome => 'Home';

  @override
  String get clientTabReservations => 'Reservations';

  @override
  String get clientTabTrips => 'Trips';

  @override
  String get clientTabAccount => 'Account';

  @override
  String get driverTabAvailability => 'Availability';

  @override
  String get driverTabTrips => 'Incoming';

  @override
  String get driverTabHistory => 'Trips';

  @override
  String get driverTabAccount => 'Account';

  @override
  String get adminTabDashboard => 'Dashboard';

  @override
  String get adminTabUsers => 'Users';

  @override
  String get adminTabFleet => 'Fleet';

  @override
  String get adminTabTariffs => 'Tariffs';

  @override
  String get adminTabReports => 'Reports';

  @override
  String get adminTabAudit => 'Audit';

  @override
  String get retryAction => 'Retry';

  @override
  String get ctaRequestRide => 'Confirm & request';

  @override
  String get ctaGoOnline => 'Go online';

  @override
  String get ctaGoOffline => 'Go offline';

  @override
  String get ctaAcceptTrip => 'Accept trip';

  @override
  String get ctaDeclineTrip => 'Decline';

  @override
  String get ctaSignOut => 'Sign out';

  @override
  String get loadingMapTitle => 'Loading map';

  @override
  String get loadingMapMessage => 'Getting the map ready.';

  @override
  String get errorMapTitle => 'Map unavailable';

  @override
  String get emptyDriversTitle => 'No drivers available';

  @override
  String get emptyDriversMessage => 'No drivers are nearby right now.';

  @override
  String get clientRideReadyTitle => 'Ready to request';

  @override
  String get clientRideReadyMessage =>
      'Select pickup and destination to continue.';

  @override
  String get clientRequestingRideTitle => 'Requesting ride';

  @override
  String get clientRequestingRideMessage => 'Finding a driver nearby.';

  @override
  String get clientRequestSubmittingTitle => 'Requesting…';

  @override
  String get clientRequestSubmittingMessage => 'Submitting your request.';

  @override
  String get clientSearchingDriverTitle => 'Searching for a driver…';

  @override
  String get clientSearchingDriverMessage => 'Looking for nearby availability.';

  @override
  String get clientDriverAssignedTitle => 'Driver assigned';

  @override
  String get clientDriverAssignedMessage =>
      'Your driver is reviewing the request.';

  @override
  String get clientDriverAcceptedTitle => 'Driver confirmed';

  @override
  String get clientDriverAcceptedMessage => 'Your driver accepted the trip.';

  @override
  String get clientDriverOnTheWayStatus => 'Driver on the way';

  @override
  String get clientDriverArrivedStatus => 'Driver arrived at pickup';

  @override
  String get clientNotAttendedTitle => 'Driver unavailable';

  @override
  String get clientNotAttendedMessage =>
      'The driver could not take the trip. Try again.';

  @override
  String get clientNoShowTitle => 'No-show recorded';

  @override
  String get clientNoShowMessage => 'The driver marked a no-show.';

  @override
  String clientNoShowFeeMessage(Object fee) {
    return 'The driver marked a no-show. Fee applied: €$fee.';
  }

  @override
  String get clientRequestFailedTitle => 'Request failed';

  @override
  String get clientRequestFailedMessage =>
      'Unable to request a ride right now.';

  @override
  String get clientBackToHomeCta => 'Back to home';

  @override
  String get clientRequestAgainCta => 'Request again';

  @override
  String get clientCloseCta => 'Close';

  @override
  String get recoveryRequiredTitle => 'We couldn’t restore your trip';

  @override
  String get recoveryRequiredMessage => 'Retry or return home to start again.';

  @override
  String get clientCancelTripCta => 'Cancel ride';

  @override
  String get clientCancelTripConfirmTitle => 'Cancel ride?';

  @override
  String get clientCancelTripConfirmMessage =>
      'Cancelling ends the ride immediately.';

  @override
  String get clientCancelTripConfirmCta => 'Confirm cancellation';

  @override
  String get clientCancelTripFeeHint =>
      'A cancellation fee may apply depending on the current status.';

  @override
  String get clientCancelTripFailedMessage => 'Unable to cancel the ride.';

  @override
  String get clientCancelTripNoFeeMessage => 'Cancellation without fees.';

  @override
  String clientCancelTripFeeMessage(Object amount) {
    return 'Cancellation fee applied: €$amount.';
  }

  @override
  String get clientCancelTripResetCta => 'Request a new ride';

  @override
  String get clientTripCancelledTitle => 'Trip cancelled';

  @override
  String get clientTripCancelledMessage => 'The trip was cancelled.';

  @override
  String get clientTripCancelledByDriverTitle => 'Driver cancelled';

  @override
  String get clientTripCancelledByDriverMessage =>
      'The driver cancelled the trip.';

  @override
  String get keepTripCta => 'Keep trip';

  @override
  String get driverCancelTripCta => 'Cancel ride';

  @override
  String get driverCancelTripTitle => 'Cancel ride';

  @override
  String get driverCancelTripSubtitle => 'Select a reason to log.';

  @override
  String get driverCancelTripReasonLabel => 'Reason';

  @override
  String get driverCancelTripNoteLabel => 'Additional note (optional)';

  @override
  String get driverCancelTripNoteHint => 'Add a detail if needed.';

  @override
  String get driverCancelTripConfirmCta => 'Confirm cancellation';

  @override
  String get driverCancelTripFailedMessage => 'Unable to cancel the trip.';

  @override
  String get driverNoShowFailedMessage => 'Unable to mark the no-show.';

  @override
  String get driverCancelReasonVehicleIssue => 'Vehicle issue';

  @override
  String get driverCancelReasonUnsafeConditions => 'Unsafe conditions';

  @override
  String get driverCancelReasonDelayedTooLong => 'Delay is too long';

  @override
  String get driverCancelReasonOther => 'Other reason';

  @override
  String get requestExtraTimeCta => 'Request extra time';

  @override
  String get extensionAcceptCta => 'Accept extra time';

  @override
  String get extensionDeclineCta => 'Decline extra time';

  @override
  String get extensionRequestPendingMessage => 'Extra time request sent.';

  @override
  String get extensionRequestAcceptedMessage => 'Extra time approved.';

  @override
  String get extensionRequestDeclinedMessage => 'Extra time declined.';

  @override
  String get extensionRequestExpiredMessage => 'Extra time window expired.';

  @override
  String get clientDebtLimitTitle => 'Unable to request trip';

  @override
  String get clientDebtLimitMessage =>
      'Your balance reached the debt limit. Please top up to request a new trip.';

  @override
  String get driverDetailsLoadingMessage => 'Loading driver details.';

  @override
  String get driverDetailsFailedMessage => 'Unable to load driver details.';

  @override
  String get loadingAvailabilityTitle => 'Checking availability';

  @override
  String get loadingAvailabilityMessage => 'Fetching your current status.';

  @override
  String get errorAvailabilityTitle => 'Availability unavailable';

  @override
  String get emptyDriverProfileTitle => 'Profile missing';

  @override
  String get emptyDriverProfileMessage =>
      'We could not load your driver profile.';

  @override
  String get driverAvailabilityTitle => 'Availability';

  @override
  String get driverAvailabilityOnlineMessage =>
      'You are visible to riders and can receive trips.';

  @override
  String get driverAvailabilityOfflineMessage =>
      'You are offline and will not receive trips.';

  @override
  String get loadingTripsTitle => 'Loading trips';

  @override
  String get loadingTripsMessage => 'Fetching trip updates.';

  @override
  String get errorTripsTitle => 'Trips unavailable';

  @override
  String get errorTripsMessage => 'Unable to load trips right now.';

  @override
  String get emptyIncomingTripsTitle => 'No incoming trips';

  @override
  String get emptyIncomingTripsMessage =>
      'Stay online to receive new requests.';

  @override
  String get driverIncomingTripsTitle => 'Incoming trips';

  @override
  String get driverTripRequestTitle => 'New trip request';

  @override
  String driverTripRequestRoute(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  ) {
    return 'Pickup $pickupLat, $pickupLng → Dropoff $dropoffLat, $dropoffLng';
  }

  @override
  String get driverNavigateToPickupTitle => 'Navigate to pickup';

  @override
  String get driverMarkEnRouteCta => 'Mark enroute';

  @override
  String get driverMarkArrivedCta => 'Arrived at pickup';

  @override
  String get driverMarkNoShowCta => 'Mark no-show';

  @override
  String get driverStartTripCta => 'Start trip';

  @override
  String get driverArriveDestinationCta => 'Arrive at destination';

  @override
  String get driverStartExtensionWindowCta => 'Start extension window';

  @override
  String get driverFinalizeTripCta => 'Finalize trip';

  @override
  String get loadingReservationsTitle => 'Loading reservations';

  @override
  String get loadingReservationsMessage => 'Fetching your upcoming rides.';

  @override
  String get errorReservationsTitle => 'Reservations unavailable';

  @override
  String get errorReservationsMessage => 'Unable to load reservations.';

  @override
  String get emptyReservationsTitle => 'No reservations';

  @override
  String get emptyReservationsMessage =>
      'You do not have upcoming reservations.';

  @override
  String get createReservationCta => 'Create reservation';

  @override
  String get createReservationTitle => 'New reservation';

  @override
  String get createReservationSubmitCta => 'Confirm reservation';

  @override
  String get createReservationErrorTitle => 'Unable to create reservation';

  @override
  String get reservationDateLabel => 'Reservation date';

  @override
  String get reservationDatePlaceholder => 'Select a date.';

  @override
  String get reservationDateRequiredError => 'Select a date.';

  @override
  String get reservationTimeLabel => 'Reservation time';

  @override
  String get reservationTimePlaceholder => 'Select a time.';

  @override
  String get reservationTimeRequiredError => 'Select a time.';

  @override
  String get selectDateCta => 'Choose date';

  @override
  String get selectTimeCta => 'Choose time';

  @override
  String get reservationPickupSectionTitle => 'Pickup location';

  @override
  String get reservationPickupLatitudeLabel => 'Pickup latitude';

  @override
  String get reservationPickupLongitudeLabel => 'Pickup longitude';

  @override
  String get reservationDestinationSectionTitle => 'Destination';

  @override
  String get reservationDestinationLatitudeLabel => 'Destination latitude';

  @override
  String get reservationDestinationLongitudeLabel => 'Destination longitude';

  @override
  String get reservationPastTimeError =>
      'The selected time has already passed. Choose a different time.';

  @override
  String get reservationDriverUnavailableError =>
      'No drivers are available for that time.';

  @override
  String get reservationVehicleUnavailableError =>
      'No vehicles are available for that time.';

  @override
  String get reservationCoordinateInvalidError => 'Enter a valid coordinate.';

  @override
  String get genericErrorMessage => 'Something went wrong. Please try again.';

  @override
  String get reservationStatusScheduled => 'Status: scheduled';

  @override
  String get reservationStatusDispatched => 'Status: dispatched';

  @override
  String get reservationStatusCompleted => 'Status: completed';

  @override
  String get reservationStatusFailed => 'Status: not attended';

  @override
  String get reservationFailedMessage =>
      'We could not assign a driver in time.';

  @override
  String reservationScheduledLabel(Object date, Object time) {
    return 'Scheduled for $date at $time';
  }

  @override
  String reservationRouteLabel(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  ) {
    return 'Pickup $pickupLat, $pickupLng → Dropoff $dropoffLat, $dropoffLng';
  }

  @override
  String get emptyTripsTitle => 'No trips yet';

  @override
  String get emptyTripsMessage => 'Your trip history will appear here.';

  @override
  String get tripStatusAssigned => 'Assigned';

  @override
  String get tripStatusArriving => 'Arriving';

  @override
  String get tripStatusCancelledClient => 'Cancelled by client';

  @override
  String get tripStatusCancelledDriver => 'Cancelled by driver';

  @override
  String get tripStatusNoShow => 'No show';

  @override
  String get tripStatusFinalized => 'Finalized';

  @override
  String get tripStatusCharged => 'Charged';

  @override
  String get tripStatusDeclined => 'Declined';

  @override
  String tripDateLabel(Object date) {
    return 'Date $date';
  }

  @override
  String get accountTitle => 'Account';

  @override
  String get loadingAccountTitle => 'Loading account';

  @override
  String get loadingAccountMessage => 'Fetching your profile.';

  @override
  String get errorAccountTitle => 'Account unavailable';

  @override
  String get errorAccountMessage => 'Unable to load account details.';

  @override
  String get emptyAccountTitle => 'Account missing';

  @override
  String get emptyAccountMessage => 'We could not find your account details.';

  @override
  String accountBalanceLabel(Object amount) {
    return 'Balance $amount €';
  }

  @override
  String get driverProfileTitle => 'Driver profile';

  @override
  String driverProfileStatus(Object status) {
    return 'Status: $status';
  }

  @override
  String driverProfileVehicle(Object id) {
    return 'Vehicle $id';
  }

  @override
  String get driverStatusBusy => 'Busy';

  @override
  String get loadingDashboardTitle => 'Loading dashboard';

  @override
  String get loadingDashboardMessage => 'Fetching the latest KPIs.';

  @override
  String get errorDashboardTitle => 'Dashboard unavailable';

  @override
  String get errorDashboardMessage => 'Unable to load dashboard metrics.';

  @override
  String get emptyDashboardTitle => 'No activity yet';

  @override
  String get emptyDashboardMessage => 'KPIs will appear once trips start.';

  @override
  String dashboardRidesTodayLabel(Object count) {
    return 'Rides today: $count';
  }

  @override
  String dashboardActiveDriversLabel(Object count) {
    return 'Active drivers: $count';
  }

  @override
  String dashboardRevenueLabel(Object amount) {
    return 'Revenue today: $amount €';
  }

  @override
  String get loadingUsersTitle => 'Loading users';

  @override
  String get loadingUsersMessage => 'Fetching user list.';

  @override
  String get errorUsersTitle => 'Users unavailable';

  @override
  String get errorUsersMessage => 'Unable to load users.';

  @override
  String get emptyUsersTitle => 'No users found';

  @override
  String get emptyUsersMessage => 'There are no users to display.';

  @override
  String get adminUserDetailsTitle => 'User details';

  @override
  String adminUserBalanceLabel(Object amount) {
    return 'Balance $amount';
  }

  @override
  String adminUserDebtLimitLabel(Object amount) {
    return 'Debt limit $amount';
  }

  @override
  String adminUserAvailabilityLabel(Object status) {
    return 'Availability $status';
  }

  @override
  String get adminUserAvailabilityOnline => 'Online';

  @override
  String get adminUserAvailabilityOffline => 'Offline';

  @override
  String get adminUserAvailabilityBusy => 'Busy';

  @override
  String get adminUserAvailabilityUnknown => 'Unknown';

  @override
  String get adminAdjustBalanceTitle => 'Adjust balance';

  @override
  String get adminAdjustBalanceSubtitle =>
      'Apply a positive or negative adjustment with a reason.';

  @override
  String get adminBalanceDeltaLabel => 'Adjustment amount';

  @override
  String get adminBalanceDeltaHint => 'e.g. -5.00';

  @override
  String get adminBalanceDeltaHelper =>
      'Use negative values to decrease balance.';

  @override
  String get adminBalanceReasonLabel => 'Reason';

  @override
  String get adminBalanceReasonHint => 'e.g. Manual correction';

  @override
  String get adminBalanceApplyCta => 'Apply adjustment';

  @override
  String get adminBalanceUpdateSuccessMessage => 'Balance updated.';

  @override
  String get adminBalanceUpdateFailedMessage => 'Unable to update balance.';

  @override
  String get adminBalanceDeltaInvalidMessage => 'Enter a valid amount.';

  @override
  String get adminBalanceReasonRequiredMessage => 'Reason is required.';

  @override
  String get roleClientLabel => 'Client';

  @override
  String get roleDriverLabel => 'Driver';

  @override
  String get roleAdminLabel => 'Admin';

  @override
  String get loadingFleetTitle => 'Loading fleet';

  @override
  String get loadingFleetMessage => 'Fetching vehicles.';

  @override
  String get errorFleetTitle => 'Fleet unavailable';

  @override
  String get errorFleetMessage => 'Unable to load fleet.';

  @override
  String get emptyFleetTitle => 'No vehicles';

  @override
  String get emptyFleetMessage => 'There are no vehicles to display.';

  @override
  String fleetVehicleTitle(Object plate) {
    return 'Vehicle $plate';
  }

  @override
  String fleetVehicleDetails(
    Object make,
    Object model,
    Object color,
    Object capacity,
  ) {
    return '$make $model · $color · $capacity seats';
  }

  @override
  String adminFleetAssignedDriverLabel(Object name) {
    return 'Driver $name';
  }

  @override
  String adminFleetAvailabilityLabel(Object status) {
    return 'Availability $status';
  }

  @override
  String get adminFleetDriverUnassignedLabel => 'No driver assigned';

  @override
  String get adminFleetAssignDriverCta => 'Assign driver';

  @override
  String get adminFleetAssignDriverTitle => 'Assign driver';

  @override
  String get adminFleetAssignDriverSubtitle =>
      'Choose a driver for this vehicle.';

  @override
  String get adminFleetAssignDriverLabel => 'Driver';

  @override
  String get adminFleetAssignDriverUnassigned => 'Unassigned';

  @override
  String adminFleetAssignDriverOption(Object name, Object status) {
    return '$name · $status';
  }

  @override
  String get adminFleetAssignDriverConfirmCta => 'Confirm assignment';

  @override
  String get adminFleetAssignDriverSuccessMessage => 'Assignment updated.';

  @override
  String get adminFleetAssignDriverFailedMessage =>
      'Unable to update assignment.';

  @override
  String get adminFleetAssignDriverBlockedMessage =>
      'Driver is on an active trip.';

  @override
  String get loadingTariffsTitle => 'Loading tariffs';

  @override
  String get loadingTariffsMessage => 'Fetching pricing configuration.';

  @override
  String get errorTariffsTitle => 'Tariffs unavailable';

  @override
  String get errorTariffsMessage => 'Unable to load tariffs.';

  @override
  String get emptyTariffsTitle => 'No tariffs available';

  @override
  String get emptyTariffsMessage =>
      'There is no tariff configuration to display.';

  @override
  String get adminTariffSaveSuccessMessage => 'Tariff settings updated.';

  @override
  String get adminTariffSaveFailedMessage =>
      'Unable to update tariff settings.';

  @override
  String get adminTariffInvalidMessage => 'Check the values and try again.';

  @override
  String get adminTariffCurrencyHint => 'e.g. 3.50';

  @override
  String get adminTariffMinutesHint => 'e.g. 5';

  @override
  String get adminTariffMultiplierHint => 'e.g. 1.25';

  @override
  String get adminTariffBaseFareFieldLabel => 'Base fare (€)';

  @override
  String get adminTariffPerKmFieldLabel => 'Per km (€)';

  @override
  String get adminTariffPerMinuteFieldLabel => 'Per minute (€)';

  @override
  String get adminTariffWaitingPerMinuteFieldLabel => 'Waiting per minute (€)';

  @override
  String get adminTariffPenaltyFieldLabel => 'Penalty (€)';

  @override
  String get adminTariffMinimumFareFieldLabel => 'Minimum fare (€)';

  @override
  String get adminTariffCancelBeforeFieldLabel =>
      'Cancellation before arrival (€)';

  @override
  String get adminTariffCancelAfterFieldLabel =>
      'Cancellation after arrival (€)';

  @override
  String get adminTariffNoShowThresholdFieldLabel =>
      'No-show threshold (minutes)';

  @override
  String get adminTariffNoShowFeeFieldLabel => 'No-show fee (€)';

  @override
  String get adminTariffSaveConfigCta => 'Save tariff configuration';

  @override
  String get adminTariffHolidayMultiplierFieldLabel => 'Holiday multiplier';

  @override
  String get adminTariffTimeBandMultiplierFieldLabel => 'Time band multiplier';

  @override
  String get adminTariffWeekdayMultiplierFieldLabel => 'Weekday multiplier';

  @override
  String get adminTariffSaveMultipliersCta => 'Save multipliers';

  @override
  String get tariffConfigTitle => 'Tariff configuration';

  @override
  String tariffBaseFareLabel(Object amount) {
    return 'Base fare $amount €';
  }

  @override
  String tariffPerKmLabel(Object amount) {
    return 'Per km $amount €';
  }

  @override
  String tariffPerMinuteLabel(Object amount) {
    return 'Per minute $amount €';
  }

  @override
  String tariffWaitingPerMinuteLabel(Object amount) {
    return 'Waiting per minute $amount €';
  }

  @override
  String tariffPenaltyLabel(Object amount) {
    return 'Penalty $amount €';
  }

  @override
  String tariffMinimumFareLabel(Object amount) {
    return 'Minimum fare $amount €';
  }

  @override
  String tariffNoShowThresholdLabel(Object value) {
    return 'No-show threshold $value';
  }

  @override
  String tariffNoShowFeeLabel(Object amount) {
    return 'No-show fee $amount €';
  }

  @override
  String get tariffMultipliersTitle => 'Tariff multipliers';

  @override
  String tariffHolidayMultiplierLabel(Object multiplier) {
    return 'Holiday $multiplier×';
  }

  @override
  String tariffTimeBandMultiplierLabel(Object multiplier) {
    return 'Time band $multiplier×';
  }

  @override
  String tariffWeekdayMultiplierLabel(Object multiplier) {
    return 'Weekday $multiplier×';
  }

  @override
  String tariffPeakMultiplierLabel(Object multiplier) {
    return 'Peak $multiplier×';
  }

  @override
  String tariffNightMultiplierLabel(Object multiplier) {
    return 'Night $multiplier×';
  }

  @override
  String get loadingReportsTitle => 'Loading reports';

  @override
  String get loadingReportsMessage => 'Fetching trip reports.';

  @override
  String get errorReportsTitle => 'Reports unavailable';

  @override
  String get errorReportsMessage => 'Unable to load reports.';

  @override
  String get emptyReportsTitle => 'No reports available';

  @override
  String get emptyReportsMessage =>
      'There are no trips in the selected period.';

  @override
  String get adminReportsFiltersTitle => 'Filters';

  @override
  String get adminReportsDateRangeLabel => 'Date range';

  @override
  String adminReportsDateRangeValue(Object start, Object end) {
    return '$start - $end';
  }

  @override
  String get adminReportsDateRangeCta => 'Change';

  @override
  String get adminReportsDateRangePickerTitle => 'Select period';

  @override
  String get adminReportsGroupingLabel => 'Group by';

  @override
  String get adminReportsGroupingClient => 'Client';

  @override
  String get adminReportsGroupingDriver => 'Driver';

  @override
  String get adminReportsGroupingVehicle => 'Vehicle';

  @override
  String get adminReportsSummaryTitle => 'Summary';

  @override
  String get adminReportsMetricTripsLabel => 'Trips';

  @override
  String get adminReportsMetricDurationLabel => 'Total time';

  @override
  String get adminReportsMetricDistanceLabel => 'Distance';

  @override
  String get adminReportsMetricCostLabel => 'Costs';

  @override
  String get adminReportsMetricDebtLabel => 'Debt';

  @override
  String get adminReportsExportCta => 'Export CSV';

  @override
  String get adminReportsExportCopiedMessage => 'CSV copied to clipboard.';

  @override
  String get adminReportsTableTitle => 'Details';

  @override
  String adminReportsRowMetrics(
    Object trips,
    Object duration,
    Object distance,
    Object cost,
    Object debt,
  ) {
    return 'Trips $trips • Time $duration • Distance $distance • Costs $cost • Debt $debt';
  }

  @override
  String get adminReportsUnassignedDriverLabel => 'Unassigned driver';

  @override
  String get adminReportsUnassignedVehicleLabel => 'Unassigned vehicle';

  @override
  String get adminReportsUnknownClientLabel => 'Unknown client';

  @override
  String get adminReportsUnknownDriverLabel => 'Unknown driver';

  @override
  String get adminReportsUnknownVehicleLabel => 'Unknown vehicle';

  @override
  String get adminReportsCsvSummaryLabel => 'Summary';

  @override
  String reportTripTitle(Object id) {
    return 'Trip $id';
  }

  @override
  String reportTripDate(Object date) {
    return 'Requested $date';
  }

  @override
  String reportTripFare(Object amount) {
    return 'Fare $amount €';
  }

  @override
  String get loadingAuditTitle => 'Loading audit log';

  @override
  String get loadingAuditMessage => 'Fetching recent activity.';

  @override
  String get errorAuditTitle => 'Audit unavailable';

  @override
  String get errorAuditMessage => 'Unable to load audit log.';

  @override
  String get emptyAuditTitle => 'No audit entries';

  @override
  String get emptyAuditMessage => 'No administrative actions recorded yet.';

  @override
  String get adminAuditFiltersTitle => 'Filters';

  @override
  String get adminAuditDateRangeLabel => 'Date range';

  @override
  String adminAuditDateRangeValue(Object start, Object end) {
    return '$start - $end';
  }

  @override
  String get adminAuditDateRangeCta => 'Change';

  @override
  String get adminAuditDateRangePickerTitle => 'Select period';

  @override
  String get adminAuditActionLabel => 'Action';

  @override
  String get adminAuditActionAll => 'All actions';

  @override
  String get adminAuditActionBalance => 'Balance adjustments';

  @override
  String get adminAuditActionTariff => 'Tariff changes';

  @override
  String get adminAuditBalanceAdjustmentTitle => 'Balance adjustment';

  @override
  String adminAuditBalanceAdjustmentDetail(Object amount, Object reason) {
    return 'Amount $amount • Reason $reason';
  }

  @override
  String get adminAuditTariffUpdateTitle => 'Tariff update';

  @override
  String adminAuditTariffUpdateDetail(
    Object base,
    Object perKm,
    Object perMinute,
  ) {
    return 'Base $base • Km $perKm • Min $perMinute';
  }

  @override
  String get adminAuditTariffMultiplierUpdateTitle =>
      'Tariff multipliers updated';

  @override
  String adminAuditTariffMultiplierUpdateDetail(
    Object holiday,
    Object timeBand,
    Object weekday,
  ) {
    return 'Holiday $holiday× • Time band $timeBand× • Weekday $weekday×';
  }

  @override
  String auditEntryTitle(Object action) {
    return 'Action $action';
  }

  @override
  String auditEntryMeta(Object actor, Object target) {
    return 'Actor $actor · Target $target';
  }

  @override
  String auditEntryTimestamp(Object date, Object time) {
    return '$date at $time';
  }

  @override
  String accountDebtLimitLabel(Object amount) {
    return 'Debt limit $amount €';
  }

  @override
  String get accountSuspendedLabel => 'Account suspended';

  @override
  String get accountRoleSectionTitle => 'Role';

  @override
  String accountRoleSectionSubtitle(Object role) {
    return 'Current role: $role';
  }

  @override
  String get accountRoleSwitchCta => 'Switch role';

  @override
  String get accountRoleSwitchTitle => 'Switch role';

  @override
  String get accountRoleSwitchMessage =>
      'Choose the experience you want to open.';

  @override
  String get accountClientSectionTitle => 'Client details';

  @override
  String get accountDriverMissingMessage =>
      'Driver details are not available yet.';

  @override
  String get accountAdminSectionTitle => 'Admin overview';

  @override
  String get accountAdminSectionMessage =>
      'Manage fleet, users, and reports from the admin area.';

  @override
  String get tripTimelineTitle => 'Trip timeline';

  @override
  String get tripTimelineOverviewTitle => 'Trip overview';

  @override
  String get tripDateFieldLabel => 'Date';

  @override
  String get tripTimeFieldLabel => 'Time';

  @override
  String get tripRouteLabel => 'Route';

  @override
  String get tripMapTitle => 'Route map';

  @override
  String get reservationSelectPickupCta => 'Select pickup';

  @override
  String get reservationSelectDestinationCta => 'Select destination';

  @override
  String get reservationLocationPlaceholder => 'Select a location';

  @override
  String get editPickupAction => 'Edit pickup';

  @override
  String get editDestinationAction => 'Edit destination';

  @override
  String get editAction => 'Edit';

  @override
  String get editReservationTitle => 'Edit reservation';

  @override
  String get updateReservationSubmitCta => 'Save changes';

  @override
  String get editReservationCta => 'Edit reservation';

  @override
  String get updateReservationErrorTitle => 'Unable to update reservation';

  @override
  String get offlineModeTitle => 'Offline mode';

  @override
  String get offlineSearchCachedMessage =>
      'Showing recently searched locations. Connect to search new locations.';

  @override
  String get offlineEstimatesMessage =>
      'Estimates are not available offline. Connect to see pricing.';

  @override
  String get offlineRecoveryTitle => 'Syncing';

  @override
  String get offlineRecoveryMessage => 'Synchronizing your location data...';

  @override
  String get useCurrentLocationLabel => 'Use current location';
}
