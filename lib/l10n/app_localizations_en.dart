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
  String get clientHomeRecenterAction => 'Center map';

  @override
  String get clientHomeSelectedLocationLabel => 'Selected location';

  @override
  String get clientHomeSearchDestinationCta => 'Search destination';

  @override
  String get clientHomePlanRideTitle => 'Plan your ride';

  @override
  String get pickupInputHint => 'Current location';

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
  String get driverAvailabilityTitle => 'Availability';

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
  String get confirmDestinationCta => 'Confirm destination';

  @override
  String get confirmRequestCta => 'Confirm request';

  @override
  String get cancelRequestCta => 'Cancel request';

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
  String get estimatedFareTitle => 'Estimated fare';

  @override
  String get selectPickupTitle => 'Select pickup';

  @override
  String get selectPickupDescription =>
      'Move the map to the pickup point and confirm.';

  @override
  String get selectDestinationTitle => 'Select destination';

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
}
