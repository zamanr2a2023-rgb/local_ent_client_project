import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('pt', 'PT'),
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Transport'**
  String get appTitle;

  /// No description provided for @routeLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get routeLoginTitle;

  /// No description provided for @routeClientHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Client Home'**
  String get routeClientHomeTitle;

  /// No description provided for @routeDriverHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver Home'**
  String get routeDriverHomeTitle;

  /// No description provided for @routeDriverRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming Requests'**
  String get routeDriverRequestsTitle;

  /// No description provided for @routeTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get routeTripTitle;

  /// No description provided for @routeChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get routeChatTitle;

  /// No description provided for @routePaymentSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get routePaymentSummaryTitle;

  /// No description provided for @routeTripRatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate trip'**
  String get routeTripRatingTitle;

  /// No description provided for @routeOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get routeOnboardingTitle;

  /// No description provided for @routeNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Not Found'**
  String get routeNotFoundTitle;

  /// No description provided for @routeNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The requested page was not found.'**
  String get routeNotFoundMessage;

  /// No description provided for @chatMissingTripMessage.
  ///
  /// In en, this message translates to:
  /// **'Chat is unavailable without an active trip.'**
  String get chatMissingTripMessage;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Local Transport'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'See nearby drivers and trips on the map after you sign in.'**
  String get onboardingWelcomeMessage;

  /// No description provided for @onboardingStartAction.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStartAction;

  /// No description provided for @onboardingBackAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBackAction;

  /// No description provided for @backAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location helps'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationMessage.
  ///
  /// In en, this message translates to:
  /// **'Your location helps us show nearby drivers and improve pickup accuracy.'**
  String get onboardingLocationMessage;

  /// No description provided for @onboardingLocationAllowAction.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get onboardingLocationAllowAction;

  /// No description provided for @onboardingLocationSkipAction.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onboardingLocationSkipAction;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your work credentials to access Local Transport.'**
  String get loginSubtitle;

  /// No description provided for @authFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign in'**
  String get authFailureTitle;

  /// No description provided for @dismissAction.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissAction;

  /// No description provided for @skipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @accountAction.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountAction;

  /// No description provided for @accountSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get accountSheetTitle;

  /// No description provided for @accountSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your session and preferences'**
  String get accountSheetSubtitle;

  /// No description provided for @accountSheetSignedInLabel.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get accountSheetSignedInLabel;

  /// No description provided for @accountSheetPreferencesHint.
  ///
  /// In en, this message translates to:
  /// **'Preferences will be available soon.'**
  String get accountSheetPreferencesHint;

  /// No description provided for @logoutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutAction;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get logoutConfirmMessage;

  /// No description provided for @logoutFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign out. Please try again.'**
  String get logoutFailedMessage;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'client@localtransport.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @loginCta.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginCta;

  /// No description provided for @authMissingCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email and password are required.'**
  String get authMissingCredentials;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'The email address is invalid.'**
  String get authInvalidEmail;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get authInvalidCredentials;

  /// No description provided for @authUnsupportedRole.
  ///
  /// In en, this message translates to:
  /// **'The account role is not supported.'**
  String get authUnsupportedRole;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign in right now. Please try again.'**
  String get authGenericError;

  /// No description provided for @fieldRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequiredError;

  /// No description provided for @clientHomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String clientHomeGreeting(Object name);

  /// No description provided for @clientHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your next ride with comfort.'**
  String get clientHomeSubtitle;

  /// No description provided for @clientHomeServiceArea.
  ///
  /// In en, this message translates to:
  /// **'Cabo Verde'**
  String get clientHomeServiceArea;

  /// No description provided for @clientHomeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby rides'**
  String get clientHomeSheetTitle;

  /// No description provided for @clientHomeRequestSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a ride'**
  String get clientHomeRequestSheetTitle;

  /// No description provided for @clientHomeCompactSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Set pickup and destination'**
  String get clientHomeCompactSearchPlaceholder;

  /// No description provided for @clientHomeRideOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ride options'**
  String get clientHomeRideOptionsTitle;

  /// No description provided for @clientHomeRecentDestinationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent destinations'**
  String get clientHomeRecentDestinationsTitle;

  /// No description provided for @clientHomeFavoriteLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get clientHomeFavoriteLocationsTitle;

  /// No description provided for @clientHomeFavoriteLocationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet.'**
  String get clientHomeFavoriteLocationsEmptyMessage;

  /// No description provided for @clientHomeSuggestedDestinationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested destinations'**
  String get clientHomeSuggestedDestinationsTitle;

  /// No description provided for @clientHomeMatchedLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Matched locations'**
  String get clientHomeMatchedLocationsTitle;

  /// No description provided for @clientHomeMatchedLocationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No locations found.'**
  String get clientHomeMatchedLocationsEmptyMessage;

  /// No description provided for @clientHomeMatchedLocationsLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load matched locations.'**
  String get clientHomeMatchedLocationsLoadFailedMessage;

  /// No description provided for @clientHomeSetDestinationTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your destination'**
  String get clientHomeSetDestinationTitle;

  /// No description provided for @clientHomeDragMapHint.
  ///
  /// In en, this message translates to:
  /// **'Drag map to move pin'**
  String get clientHomeDragMapHint;

  /// No description provided for @clientHomeUpdatingLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Updating location…'**
  String get clientHomeUpdatingLocationLabel;

  /// No description provided for @clientHomeLocatingPickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Locating…'**
  String get clientHomeLocatingPickupLabel;

  /// No description provided for @pickupLocationStatusLocating.
  ///
  /// In en, this message translates to:
  /// **'Locating…'**
  String get pickupLocationStatusLocating;

  /// No description provided for @pickupLocationStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get location. Search or drag the map.'**
  String get pickupLocationStatusFailed;

  /// No description provided for @clientHomeStartTypingMessage.
  ///
  /// In en, this message translates to:
  /// **'Start typing to see suggestions.'**
  String get clientHomeStartTypingMessage;

  /// No description provided for @clientHomeSearchDestinationCta.
  ///
  /// In en, this message translates to:
  /// **'Search destination'**
  String get clientHomeSearchDestinationCta;

  /// No description provided for @clientHomeRecenterAction.
  ///
  /// In en, this message translates to:
  /// **'Center map'**
  String get clientHomeRecenterAction;

  /// No description provided for @clientHomeSelectedLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected location'**
  String get clientHomeSelectedLocationLabel;

  /// No description provided for @clientHomePinnedLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinned location'**
  String get clientHomePinnedLocationLabel;

  /// No description provided for @clientHomePlanRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your ride'**
  String get clientHomePlanRideTitle;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String dashboardGreeting(Object name);

  /// No description provided for @dashboardGuestName.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get dashboardGuestName;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ready when you are.'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardWhereToPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get dashboardWhereToPlaceholder;

  /// No description provided for @dashboardQuickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get dashboardQuickActionsTitle;

  /// No description provided for @dashboardQuickHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get dashboardQuickHomeTitle;

  /// No description provided for @dashboardQuickHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rua da Liberdade 210'**
  String get dashboardQuickHomeSubtitle;

  /// No description provided for @dashboardQuickWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get dashboardQuickWorkTitle;

  /// No description provided for @dashboardQuickWorkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Avenida do Comércio 45'**
  String get dashboardQuickWorkSubtitle;

  /// No description provided for @dashboardQuickSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get dashboardQuickSavedTitle;

  /// No description provided for @dashboardQuickSavedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your favorites list'**
  String get dashboardQuickSavedSubtitle;

  /// No description provided for @dashboardQuickRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get dashboardQuickRecentTitle;

  /// No description provided for @dashboardQuickRecentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Last visited spot'**
  String get dashboardQuickRecentSubtitle;

  /// No description provided for @dashboardRecentDestinationOneTitle.
  ///
  /// In en, this message translates to:
  /// **'Mercado Central'**
  String get dashboardRecentDestinationOneTitle;

  /// No description provided for @dashboardRecentDestinationOneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Praça do Município 12'**
  String get dashboardRecentDestinationOneSubtitle;

  /// No description provided for @dashboardRecentDestinationTwoTitle.
  ///
  /// In en, this message translates to:
  /// **'Estação do Oriente'**
  String get dashboardRecentDestinationTwoTitle;

  /// No description provided for @dashboardRecentDestinationTwoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Av. Dom João II'**
  String get dashboardRecentDestinationTwoSubtitle;

  /// No description provided for @dashboardRecentDestinationThreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Parque da Cidade'**
  String get dashboardRecentDestinationThreeTitle;

  /// No description provided for @dashboardRecentDestinationThreeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rua do Lago 8'**
  String get dashboardRecentDestinationThreeSubtitle;

  /// No description provided for @pickupInputHint.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get pickupInputHint;

  /// No description provided for @destinationPromptPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get destinationPromptPlaceholder;

  /// No description provided for @destinationInputTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get destinationInputTitle;

  /// No description provided for @destinationInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destinationInputLabel;

  /// No description provided for @destinationInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an address or place'**
  String get destinationInputHint;

  /// No description provided for @destinationInputHelper.
  ///
  /// In en, this message translates to:
  /// **'You can fine-tune the destination on the map later.'**
  String get destinationInputHelper;

  /// No description provided for @locationEnableHintMessage.
  ///
  /// In en, this message translates to:
  /// **'Enable location for faster pickup.'**
  String get locationEnableHintMessage;

  /// No description provided for @locationEnableHintAction.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get locationEnableHintAction;

  /// No description provided for @searchOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'Offline — choose from recents or favorites.'**
  String get searchOfflineMessage;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results.'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a more specific address.'**
  String get searchNoResultsHint;

  /// No description provided for @rideOptionsLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load ride options.'**
  String get rideOptionsLoadFailedMessage;

  /// No description provided for @destinationSuggestionsLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load destination suggestions.'**
  String get destinationSuggestionsLoadFailedMessage;

  /// No description provided for @rideOptionBasicLabel.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get rideOptionBasicLabel;

  /// No description provided for @rideOptionBasicDescription.
  ///
  /// In en, this message translates to:
  /// **'Everyday comfort'**
  String get rideOptionBasicDescription;

  /// No description provided for @rideOptionPremiumLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get rideOptionPremiumLabel;

  /// No description provided for @rideOptionPremiumDescription.
  ///
  /// In en, this message translates to:
  /// **'Extra space and quiet'**
  String get rideOptionPremiumDescription;

  /// No description provided for @rideOptionSharedLabel.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get rideOptionSharedLabel;

  /// No description provided for @rideOptionSharedDescription.
  ///
  /// In en, this message translates to:
  /// **'Lower fare with stops'**
  String get rideOptionSharedDescription;

  /// No description provided for @rideOptionEtaLabel.
  ///
  /// In en, this message translates to:
  /// **'ETA {eta}'**
  String rideOptionEtaLabel(Object eta);

  /// No description provided for @destinationSuggestionHomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get destinationSuggestionHomeLabel;

  /// No description provided for @destinationSuggestionHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saved address'**
  String get destinationSuggestionHomeSubtitle;

  /// No description provided for @destinationSuggestionWorkLabel.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get destinationSuggestionWorkLabel;

  /// No description provided for @destinationSuggestionWorkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Frequent destination'**
  String get destinationSuggestionWorkSubtitle;

  /// No description provided for @destinationSuggestionAirportLabel.
  ///
  /// In en, this message translates to:
  /// **'Airport'**
  String get destinationSuggestionAirportLabel;

  /// No description provided for @destinationSuggestionAirportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Main terminal'**
  String get destinationSuggestionAirportSubtitle;

  /// No description provided for @destinationSuggestionCityCenterLabel.
  ///
  /// In en, this message translates to:
  /// **'City center'**
  String get destinationSuggestionCityCenterLabel;

  /// No description provided for @destinationSuggestionCityCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Central district'**
  String get destinationSuggestionCityCenterSubtitle;

  /// No description provided for @destinationSuggestionTrainStationLabel.
  ///
  /// In en, this message translates to:
  /// **'Train station'**
  String get destinationSuggestionTrainStationLabel;

  /// No description provided for @destinationSuggestionTrainStationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Main platform'**
  String get destinationSuggestionTrainStationSubtitle;

  /// No description provided for @driverHomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String driverHomeGreeting(Object name);

  /// No description provided for @driverHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stay ready to accept new trips.'**
  String get driverHomeSubtitle;

  /// No description provided for @availableDriversTitle.
  ///
  /// In en, this message translates to:
  /// **'Available drivers'**
  String get availableDriversTitle;

  /// No description provided for @driverAvailabilityLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load driver availability.'**
  String get driverAvailabilityLoadFailed;

  /// No description provided for @noDriversAvailable.
  ///
  /// In en, this message translates to:
  /// **'No drivers are currently available.'**
  String get noDriversAvailable;

  /// No description provided for @driverStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get driverStatusOnline;

  /// No description provided for @driverStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get driverStatusOffline;

  /// No description provided for @mapUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Map unavailable'**
  String get mapUnavailableTitle;

  /// No description provided for @mapDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Google Maps is disabled for this build.'**
  String get mapDisabledMessage;

  /// No description provided for @mapUnavailableWebMessage.
  ///
  /// In en, this message translates to:
  /// **'Google Maps is not available on web.'**
  String get mapUnavailableWebMessage;

  /// No description provided for @mapMissingApiKeyMessage.
  ///
  /// In en, this message translates to:
  /// **'Google Maps API key is missing.'**
  String get mapMissingApiKeyMessage;

  /// No description provided for @mapPlatformUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Maps platform integration is unavailable.'**
  String get mapPlatformUnavailableMessage;

  /// No description provided for @mapPlatformErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify Google Maps availability.'**
  String get mapPlatformErrorMessage;

  /// No description provided for @mapUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Google Maps is unavailable.'**
  String get mapUnavailableMessage;

  /// No description provided for @mapDisabledTrackingMessage.
  ///
  /// In en, this message translates to:
  /// **'Google Maps is disabled for this build. Track trips on mobile instead.'**
  String get mapDisabledTrackingMessage;

  /// No description provided for @mapDisabledNavigationMessage.
  ///
  /// In en, this message translates to:
  /// **'Google Maps is disabled for this build. Use the mobile app for navigation.'**
  String get mapDisabledNavigationMessage;

  /// No description provided for @defaultClientName.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get defaultClientName;

  /// No description provided for @defaultDriverName.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get defaultDriverName;

  /// No description provided for @locationAccessNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Location access needed'**
  String get locationAccessNeededTitle;

  /// No description provided for @locationAccessNeededMessage.
  ///
  /// In en, this message translates to:
  /// **'Enable location to show your position on the map.'**
  String get locationAccessNeededMessage;

  /// No description provided for @locationBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location blocked'**
  String get locationBlockedTitle;

  /// No description provided for @locationBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Open settings to allow location for Local Transport.'**
  String get locationBlockedMessage;

  /// No description provided for @locationUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get locationUnavailableTitle;

  /// No description provided for @locationPermissionCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to check location permission.'**
  String get locationPermissionCheckFailed;

  /// No description provided for @locationPermissionRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to request location permission.'**
  String get locationPermissionRequestFailed;

  /// No description provided for @locationPermissionOpenSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to open settings right now.'**
  String get locationPermissionOpenSettingsFailed;

  /// No description provided for @allowAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allowAction;

  /// No description provided for @openSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettingsAction;

  /// No description provided for @locationBroadcastNeededMessage.
  ///
  /// In en, this message translates to:
  /// **'Enable location to broadcast your position to riders.'**
  String get locationBroadcastNeededMessage;

  /// No description provided for @locationBlockedSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Open settings to enable location permissions.'**
  String get locationBlockedSettingsMessage;

  /// No description provided for @driversUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Drivers unavailable'**
  String get driversUnavailableTitle;

  /// No description provided for @driversLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load drivers right now.'**
  String get driversLoadFailedMessage;

  /// No description provided for @requestTripCta.
  ///
  /// In en, this message translates to:
  /// **'Request trip'**
  String get requestTripCta;

  /// No description provided for @selectDriverToContinueHelper.
  ///
  /// In en, this message translates to:
  /// **'Select a driver to continue'**
  String get selectDriverToContinueHelper;

  /// No description provided for @driverSelectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver selected'**
  String get driverSelectedLabel;

  /// No description provided for @continueWithDriverCta.
  ///
  /// In en, this message translates to:
  /// **'Continue with {driverName}'**
  String continueWithDriverCta(Object driverName);

  /// No description provided for @welcomeDriver.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeDriver(Object name);

  /// No description provided for @driverOnlineStatus.
  ///
  /// In en, this message translates to:
  /// **'You are online'**
  String get driverOnlineStatus;

  /// No description provided for @driverOfflineStatus.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get driverOfflineStatus;

  /// No description provided for @driverAvailabilityWatchFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load availability.'**
  String get driverAvailabilityWatchFailed;

  /// No description provided for @driverAvailabilityUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to update availability.'**
  String get driverAvailabilityUpdateFailed;

  /// No description provided for @noActiveTripTitle.
  ///
  /// In en, this message translates to:
  /// **'No active trip'**
  String get noActiveTripTitle;

  /// No description provided for @noActiveTripMessage.
  ///
  /// In en, this message translates to:
  /// **'Check incoming requests to accept your next ride.'**
  String get noActiveTripMessage;

  /// No description provided for @viewIncomingRequestsCta.
  ///
  /// In en, this message translates to:
  /// **'View incoming requests'**
  String get viewIncomingRequestsCta;

  /// No description provided for @currentTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Current trip'**
  String get currentTripTitle;

  /// No description provided for @tripClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Client: {client}'**
  String tripClientLabel(Object client);

  /// No description provided for @tripPickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup: {location}'**
  String tripPickupLabel(Object location);

  /// No description provided for @tripDestinationLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination: {location}'**
  String tripDestinationLabel(Object location);

  /// No description provided for @tripStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get tripStatusLabel;

  /// No description provided for @tripFareLabel.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get tripFareLabel;

  /// No description provided for @tripDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get tripDistanceLabel;

  /// No description provided for @tripWaitingLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting time'**
  String get tripWaitingLabel;

  /// No description provided for @tripDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Trip duration'**
  String get tripDurationLabel;

  /// No description provided for @tripEtaLabel.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get tripEtaLabel;

  /// No description provided for @paymentSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment summary'**
  String get paymentSummaryTitle;

  /// No description provided for @paymentSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review the trip breakdown and confirm how you want to pay.'**
  String get paymentSummarySubtitle;

  /// No description provided for @paymentSummaryFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment details unavailable'**
  String get paymentSummaryFailedTitle;

  /// No description provided for @paymentDetailsLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the payment details right now.'**
  String get paymentDetailsLoadFailedMessage;

  /// No description provided for @paymentMethodUpdateFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the payment method right now.'**
  String get paymentMethodUpdateFailedMessage;

  /// No description provided for @paymentBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip breakdown'**
  String get paymentBreakdownTitle;

  /// No description provided for @paymentDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get paymentDistanceLabel;

  /// No description provided for @paymentDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get paymentDurationLabel;

  /// No description provided for @paymentTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total fare'**
  String get paymentTotalLabel;

  /// No description provided for @paymentMethodSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethodSectionTitle;

  /// No description provided for @paymentMethodCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Card •••• {lastFour}'**
  String paymentMethodCardLabel(Object lastFour);

  /// No description provided for @paymentMethodCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentMethodCashLabel;

  /// No description provided for @paymentMethodWalletLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get paymentMethodWalletLabel;

  /// No description provided for @paymentContinueCta.
  ///
  /// In en, this message translates to:
  /// **'Continue to rating'**
  String get paymentContinueCta;

  /// No description provided for @tripRatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your trip'**
  String get tripRatingTitle;

  /// No description provided for @tripRatingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share feedback to help us improve the experience.'**
  String get tripRatingSubtitle;

  /// No description provided for @tripRatingPrompt.
  ///
  /// In en, this message translates to:
  /// **'How was the ride?'**
  String get tripRatingPrompt;

  /// No description provided for @tripRatingFeedbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional feedback (optional)'**
  String get tripRatingFeedbackLabel;

  /// No description provided for @tripRatingFeedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Share anything we should know'**
  String get tripRatingFeedbackHint;

  /// No description provided for @tripRatingSubmitCta.
  ///
  /// In en, this message translates to:
  /// **'Submit rating'**
  String get tripRatingSubmitCta;

  /// No description provided for @tripRatingFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Rating not submitted'**
  String get tripRatingFailedTitle;

  /// No description provided for @tripRatingSubmitFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit your rating right now.'**
  String get tripRatingSubmitFailedMessage;

  /// No description provided for @priceValue.
  ///
  /// In en, this message translates to:
  /// **'{price}'**
  String priceValue(Object price);

  /// No description provided for @distanceValue.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String distanceValue(Object distance);

  /// No description provided for @durationMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutesValue(Object minutes);

  /// No description provided for @openTripDetailsCta.
  ///
  /// In en, this message translates to:
  /// **'Open trip details'**
  String get openTripDetailsCta;

  /// No description provided for @tripStatusRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get tripStatusRequested;

  /// No description provided for @tripStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get tripStatusAccepted;

  /// No description provided for @tripStatusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get tripStatusArrived;

  /// No description provided for @tripStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get tripStatusInProgress;

  /// No description provided for @tripStatusAtDestination.
  ///
  /// In en, this message translates to:
  /// **'Arrived at destination'**
  String get tripStatusAtDestination;

  /// No description provided for @tripStatusExtensionWindow.
  ///
  /// In en, this message translates to:
  /// **'Extension window (1 min)'**
  String get tripStatusExtensionWindow;

  /// No description provided for @tripStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tripStatusCompleted;

  /// No description provided for @tripStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tripStatusCancelled;

  /// No description provided for @acceptTripCta.
  ///
  /// In en, this message translates to:
  /// **'Accept trip'**
  String get acceptTripCta;

  /// No description provided for @markArrivalCta.
  ///
  /// In en, this message translates to:
  /// **'Mark arrival'**
  String get markArrivalCta;

  /// No description provided for @startTripCta.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get startTripCta;

  /// No description provided for @endTripCta.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get endTripCta;

  /// No description provided for @tripStatusLabelValue.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String tripStatusLabelValue(Object status);

  /// No description provided for @tripFareValue.
  ///
  /// In en, this message translates to:
  /// **'Fare: {price}'**
  String tripFareValue(Object price);

  /// No description provided for @requestTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Request trip'**
  String get requestTripTitle;

  /// No description provided for @pickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupLabel;

  /// No description provided for @destinationLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destinationLabel;

  /// No description provided for @locationPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get locationPending;

  /// No description provided for @locationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Location confirmed'**
  String get locationConfirmed;

  /// No description provided for @tripUpdateFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip update failed'**
  String get tripUpdateFailedTitle;

  /// No description provided for @confirmPickupCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm pickup'**
  String get confirmPickupCta;

  /// No description provided for @confirmDestinationCta.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get confirmDestinationCta;

  /// No description provided for @confirmRequestCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm request'**
  String get confirmRequestCta;

  /// No description provided for @cancelRequestCta.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequestCta;

  /// No description provided for @cancelRequestConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel request?'**
  String get cancelRequestConfirmTitle;

  /// No description provided for @cancelRequestConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancelling removes the request immediately.'**
  String get cancelRequestConfirmMessage;

  /// No description provided for @cancelRequestPolicyWindowMessage.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation for {duration}.'**
  String cancelRequestPolicyWindowMessage(Object duration);

  /// No description provided for @cancelRequestPolicyUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the cancellation policy right now.'**
  String get cancelRequestPolicyUnavailableMessage;

  /// No description provided for @cancelRequestKeepCta.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get cancelRequestKeepCta;

  /// No description provided for @cancelRequestConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm cancellation'**
  String get cancelRequestConfirmCta;

  /// No description provided for @cancelTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip?'**
  String get cancelTripTitle;

  /// No description provided for @cancelTripMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancelling ends the trip immediately.'**
  String get cancelTripMessage;

  /// No description provided for @cancelTripKeepCta.
  ///
  /// In en, this message translates to:
  /// **'Keep trip'**
  String get cancelTripKeepCta;

  /// No description provided for @cancelTripConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm cancellation'**
  String get cancelTripConfirmCta;

  /// No description provided for @cancelTripBeforeArrivalFeeMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee before arrival: {amount}'**
  String cancelTripBeforeArrivalFeeMessage(Object amount);

  /// No description provided for @cancelTripAfterArrivalFeeMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee after arrival: {amount}'**
  String cancelTripAfterArrivalFeeMessage(Object amount);

  /// No description provided for @cancelTripNoFeeMessage.
  ///
  /// In en, this message translates to:
  /// **'No cancellation fee.'**
  String get cancelTripNoFeeMessage;

  /// No description provided for @cancelTripFeeUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to calculate cancellation fee.'**
  String get cancelTripFeeUnavailableMessage;

  /// No description provided for @contactDriverCta.
  ///
  /// In en, this message translates to:
  /// **'Contact driver'**
  String get contactDriverCta;

  /// No description provided for @driverRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get driverRatingLabel;

  /// No description provided for @driverRatingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get driverRatingUnavailable;

  /// No description provided for @reviewConfirmationCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver & estimate'**
  String get reviewConfirmationCardTitle;

  /// No description provided for @valueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get valueUnavailable;

  /// No description provided for @clearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAction;

  /// No description provided for @clearDestinationLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear destination'**
  String get clearDestinationLabel;

  /// No description provided for @estimatedFareTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated fare'**
  String get estimatedFareTitle;

  /// No description provided for @selectPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm pickup'**
  String get selectPickupTitle;

  /// No description provided for @selectPickupDescription.
  ///
  /// In en, this message translates to:
  /// **'Move the map to the pickup point and confirm.'**
  String get selectPickupDescription;

  /// No description provided for @selectDestinationTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get selectDestinationTitle;

  /// No description provided for @confirmDestinationTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm destination'**
  String get confirmDestinationTitle;

  /// No description provided for @selectDestinationDescription.
  ///
  /// In en, this message translates to:
  /// **'Move the map to the destination and confirm.'**
  String get selectDestinationDescription;

  /// No description provided for @reviewConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Review & confirm'**
  String get reviewConfirmTitle;

  /// No description provided for @reviewConfirmDescription.
  ///
  /// In en, this message translates to:
  /// **'Review the estimate and confirm the request.'**
  String get reviewConfirmDescription;

  /// No description provided for @tripEstimateFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to estimate the trip.'**
  String get tripEstimateFailedMessage;

  /// No description provided for @tripRequestFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to request the trip.'**
  String get tripRequestFailedMessage;

  /// No description provided for @tripWatchFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to watch the trip.'**
  String get tripWatchFailedMessage;

  /// No description provided for @tripInTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip in progress'**
  String get tripInTripTitle;

  /// No description provided for @tripInTripEtaLabel.
  ///
  /// In en, this message translates to:
  /// **'ETA to destination'**
  String get tripInTripEtaLabel;

  /// No description provided for @tripInTripDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance remaining'**
  String get tripInTripDistanceLabel;

  /// No description provided for @tripUpdateFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the trip.'**
  String get tripUpdateFailedMessage;

  /// No description provided for @tripTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip tracking'**
  String get tripTrackingTitle;

  /// No description provided for @tripDataUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Trip data is not available yet.'**
  String get tripDataUnavailableMessage;

  /// No description provided for @waitingForTripDetailsMessage.
  ///
  /// In en, this message translates to:
  /// **'Waiting for trip details...'**
  String get waitingForTripDetailsMessage;

  /// No description provided for @etaCountdownLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated arrival'**
  String get etaCountdownLabel;

  /// No description provided for @etaCountdownValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes}:{seconds}'**
  String etaCountdownValue(Object minutes, Object seconds);

  /// No description provided for @driverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver: {name}'**
  String driverLabel(Object name);

  /// No description provided for @driverNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverNameLabel;

  /// No description provided for @vehicleInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicleInfoLabel;

  /// No description provided for @vehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle: {model} • {plate}'**
  String vehicleLabel(Object model, Object plate);

  /// No description provided for @shareEtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip ETA'**
  String get shareEtaTitle;

  /// No description provided for @shareEtaSubject.
  ///
  /// In en, this message translates to:
  /// **'Trip ETA'**
  String get shareEtaSubject;

  /// No description provided for @shareEtaDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver:'**
  String get shareEtaDriverLabel;

  /// No description provided for @shareEtaClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Client:'**
  String get shareEtaClientLabel;

  /// No description provided for @shareEtaEtaLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated arrival:'**
  String get shareEtaEtaLabel;

  /// No description provided for @shareEtaFooterLabel.
  ///
  /// In en, this message translates to:
  /// **'Sent via'**
  String get shareEtaFooterLabel;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @shareEtaCta.
  ///
  /// In en, this message translates to:
  /// **'Share ETA'**
  String get shareEtaCta;

  /// No description provided for @safetyEmergencyCta.
  ///
  /// In en, this message translates to:
  /// **'Safety/Emergency'**
  String get safetyEmergencyCta;

  /// No description provided for @openInGoogleMapsCta.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get openInGoogleMapsCta;

  /// No description provided for @cancelTripCta.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip'**
  String get cancelTripCta;

  /// No description provided for @safetySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get safetySheetTitle;

  /// No description provided for @safetySheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contact emergency services or support for immediate assistance.'**
  String get safetySheetSubtitle;

  /// No description provided for @safetyEmergencyNumber.
  ///
  /// In en, this message translates to:
  /// **'112'**
  String get safetyEmergencyNumber;

  /// No description provided for @safetySupportNumber.
  ///
  /// In en, this message translates to:
  /// **'800123456'**
  String get safetySupportNumber;

  /// No description provided for @safetyEmergencyCallCta.
  ///
  /// In en, this message translates to:
  /// **'Call emergency services ({number})'**
  String safetyEmergencyCallCta(Object number);

  /// No description provided for @safetySupportCallCta.
  ///
  /// In en, this message translates to:
  /// **'Call support ({number})'**
  String safetySupportCallCta(Object number);

  /// No description provided for @activeTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Active trip'**
  String get activeTripTitle;

  /// No description provided for @routeUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Route update'**
  String get routeUpdateTitle;

  /// No description provided for @routeUpdateFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the route.'**
  String get routeUpdateFailedMessage;

  /// No description provided for @noActiveTripAssignedMessage.
  ///
  /// In en, this message translates to:
  /// **'No active trip assigned yet.'**
  String get noActiveTripAssignedMessage;

  /// No description provided for @noActiveTripIncomingMessage.
  ///
  /// In en, this message translates to:
  /// **'Head to incoming requests to accept a ride.'**
  String get noActiveTripIncomingMessage;

  /// No description provided for @driverTripWatchFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load the active trip.'**
  String get driverTripWatchFailed;

  /// No description provided for @driverTripUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the trip.'**
  String get driverTripUpdateFailed;

  /// No description provided for @incomingRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming requests'**
  String get incomingRequestsTitle;

  /// No description provided for @incomingRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, review and respond to assigned requests.'**
  String incomingRequestsSubtitle(Object name);

  /// No description provided for @requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requestsTitle;

  /// No description provided for @requestsUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests unavailable'**
  String get requestsUnavailableTitle;

  /// No description provided for @requestsLoadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load trip requests right now.'**
  String get requestsLoadFailedMessage;

  /// No description provided for @noIncomingRequestsMessage.
  ///
  /// In en, this message translates to:
  /// **'No incoming requests right now.'**
  String get noIncomingRequestsMessage;

  /// No description provided for @tripIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Trip {id}'**
  String tripIdLabel(Object id);

  /// No description provided for @tripIdTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip ID'**
  String get tripIdTitle;

  /// No description provided for @tripReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip receipt'**
  String get tripReceiptTitle;

  /// No description provided for @tripReceiptBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Fare breakdown'**
  String get tripReceiptBreakdownTitle;

  /// No description provided for @totalFareLabel.
  ///
  /// In en, this message translates to:
  /// **'Total fare'**
  String get totalFareLabel;

  /// No description provided for @fareMultiplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Fare multiplier'**
  String get fareMultiplierLabel;

  /// No description provided for @doneCta.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneCta;

  /// No description provided for @tripRouteSummary.
  ///
  /// In en, this message translates to:
  /// **'Pickup {pickup} → {destination}'**
  String tripRouteSummary(Object pickup, Object destination);

  /// No description provided for @tripRouteLabelsSummary.
  ///
  /// In en, this message translates to:
  /// **'{pickup} → {destination}'**
  String tripRouteLabelsSummary(Object pickup, Object destination);

  /// No description provided for @selectRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Select a request to see details.'**
  String get selectRequestMessage;

  /// No description provided for @tripPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip preview'**
  String get tripPreviewTitle;

  /// No description provided for @tripPreviewRouteDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Route details'**
  String get tripPreviewRouteDetailsTitle;

  /// No description provided for @tripPreviewFareBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Fare breakdown'**
  String get tripPreviewFareBreakdownTitle;

  /// No description provided for @tripPreviewDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get tripPreviewDisclaimerTitle;

  /// No description provided for @tripPreviewEstimatedFareLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated fare'**
  String get tripPreviewEstimatedFareLabel;

  /// No description provided for @tripPreviewEstimatedEtaLabel.
  ///
  /// In en, this message translates to:
  /// **'ETA to pickup'**
  String get tripPreviewEstimatedEtaLabel;

  /// No description provided for @tripPreviewDriversAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Drivers available'**
  String get tripPreviewDriversAvailableLabel;

  /// No description provided for @tripPreviewAvailabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get tripPreviewAvailabilityLabel;

  /// No description provided for @tripPreviewAvailabilityHigh.
  ///
  /// In en, this message translates to:
  /// **'High availability'**
  String get tripPreviewAvailabilityHigh;

  /// No description provided for @tripPreviewAvailabilityLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited availability'**
  String get tripPreviewAvailabilityLimited;

  /// No description provided for @tripPreviewAvailabilityNone.
  ///
  /// In en, this message translates to:
  /// **'No availability'**
  String get tripPreviewAvailabilityNone;

  /// No description provided for @tripPreviewCancellationSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellation'**
  String get tripPreviewCancellationSectionTitle;

  /// No description provided for @tripPreviewCancellationPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancellation policy'**
  String get tripPreviewCancellationPolicyLabel;

  /// No description provided for @tripPreviewCancellationPolicySummary.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation within {minutes} minutes'**
  String tripPreviewCancellationPolicySummary(Object minutes);

  /// No description provided for @tripPreviewCancellationPolicyDetails.
  ///
  /// In en, this message translates to:
  /// **'After the free cancellation window, standard cancellation fees apply.'**
  String get tripPreviewCancellationPolicyDetails;

  /// No description provided for @tripPreviewMockDataDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Estimates are calculated based on current data and may vary upon request confirmation.'**
  String get tripPreviewMockDataDisclaimer;

  /// No description provided for @tripPreviewLearnMoreCta.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get tripPreviewLearnMoreCta;

  /// No description provided for @tripPreviewCalculatingMessage.
  ///
  /// In en, this message translates to:
  /// **'Calculating…'**
  String get tripPreviewCalculatingMessage;

  /// No description provided for @tripPreviewEstimateFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimates unavailable'**
  String get tripPreviewEstimateFailedTitle;

  /// No description provided for @tripPreviewEstimateFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t calculate estimates right now.'**
  String get tripPreviewEstimateFailedMessage;

  /// No description provided for @estimatingMessage.
  ///
  /// In en, this message translates to:
  /// **'Calculating estimate...'**
  String get estimatingMessage;

  /// No description provided for @unavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailableMessage;

  /// No description provided for @estimatedFareValue.
  ///
  /// In en, this message translates to:
  /// **'Estimated fare: {price}'**
  String estimatedFareValue(Object price);

  /// No description provided for @requestUpdateFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to update the request.'**
  String get requestUpdateFailedMessage;

  /// No description provided for @rejectTripCta.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectTripCta;

  /// No description provided for @chatUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat unavailable'**
  String get chatUnavailableTitle;

  /// No description provided for @chatMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message the driver'**
  String get chatMessageHint;

  /// No description provided for @chatSenderClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get chatSenderClientLabel;

  /// No description provided for @chatSenderDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get chatSenderDriverLabel;

  /// No description provided for @chatSenderAdminLabel.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get chatSenderAdminLabel;

  /// No description provided for @sendMessageAction.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendMessageAction;

  /// No description provided for @chatEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get chatEmptyMessage;

  /// No description provided for @chatWatchFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load chat updates right now.'**
  String get chatWatchFailedMessage;

  /// No description provided for @chatSendFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to send message right now.'**
  String get chatSendFailedMessage;

  /// No description provided for @routePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Route preview'**
  String get routePreviewTitle;

  /// No description provided for @routePreviewMessage.
  ///
  /// In en, this message translates to:
  /// **'Showing a simplified route overview.'**
  String get routePreviewMessage;

  /// No description provided for @expandAction.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get expandAction;

  /// No description provided for @collapseAction.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapseAction;

  /// No description provided for @clientDriversAvailableCount.
  ///
  /// In en, this message translates to:
  /// **'{count} drivers nearby'**
  String clientDriversAvailableCount(Object count);

  /// No description provided for @driverIncomingTripsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} requests waiting'**
  String driverIncomingTripsCount(Object count);

  /// No description provided for @routeAdminHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Home'**
  String get routeAdminHomeTitle;

  /// No description provided for @clientTabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get clientTabHome;

  /// No description provided for @clientTabReservations.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get clientTabReservations;

  /// No description provided for @clientTabTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get clientTabTrips;

  /// No description provided for @clientTabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get clientTabAccount;

  /// No description provided for @driverTabAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get driverTabAvailability;

  /// No description provided for @driverTabTrips.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get driverTabTrips;

  /// No description provided for @driverTabHistory.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get driverTabHistory;

  /// No description provided for @driverTabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get driverTabAccount;

  /// No description provided for @adminTabDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminTabDashboard;

  /// No description provided for @adminTabUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminTabUsers;

  /// No description provided for @adminTabFleet.
  ///
  /// In en, this message translates to:
  /// **'Fleet'**
  String get adminTabFleet;

  /// No description provided for @adminTabTariffs.
  ///
  /// In en, this message translates to:
  /// **'Tariffs'**
  String get adminTabTariffs;

  /// No description provided for @adminTabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get adminTabReports;

  /// No description provided for @adminTabAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit'**
  String get adminTabAudit;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @ctaRequestRide.
  ///
  /// In en, this message translates to:
  /// **'Confirm & request'**
  String get ctaRequestRide;

  /// No description provided for @ctaGoOnline.
  ///
  /// In en, this message translates to:
  /// **'Go online'**
  String get ctaGoOnline;

  /// No description provided for @ctaGoOffline.
  ///
  /// In en, this message translates to:
  /// **'Go offline'**
  String get ctaGoOffline;

  /// No description provided for @ctaAcceptTrip.
  ///
  /// In en, this message translates to:
  /// **'Accept trip'**
  String get ctaAcceptTrip;

  /// No description provided for @ctaDeclineTrip.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get ctaDeclineTrip;

  /// No description provided for @ctaSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get ctaSignOut;

  /// No description provided for @loadingMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading map'**
  String get loadingMapTitle;

  /// No description provided for @loadingMapMessage.
  ///
  /// In en, this message translates to:
  /// **'Getting the map ready.'**
  String get loadingMapMessage;

  /// No description provided for @errorMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map unavailable'**
  String get errorMapTitle;

  /// No description provided for @emptyDriversTitle.
  ///
  /// In en, this message translates to:
  /// **'No drivers available'**
  String get emptyDriversTitle;

  /// No description provided for @emptyDriversMessage.
  ///
  /// In en, this message translates to:
  /// **'No drivers are nearby right now.'**
  String get emptyDriversMessage;

  /// No description provided for @clientRideReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to request'**
  String get clientRideReadyTitle;

  /// No description provided for @clientRideReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Select pickup and destination to continue.'**
  String get clientRideReadyMessage;

  /// No description provided for @clientRequestingRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Requesting ride'**
  String get clientRequestingRideTitle;

  /// No description provided for @clientRequestingRideMessage.
  ///
  /// In en, this message translates to:
  /// **'Finding a driver nearby.'**
  String get clientRequestingRideMessage;

  /// No description provided for @clientRequestSubmittingTitle.
  ///
  /// In en, this message translates to:
  /// **'Requesting…'**
  String get clientRequestSubmittingTitle;

  /// No description provided for @clientRequestSubmittingMessage.
  ///
  /// In en, this message translates to:
  /// **'Submitting your request.'**
  String get clientRequestSubmittingMessage;

  /// No description provided for @clientSearchingDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Searching for a driver…'**
  String get clientSearchingDriverTitle;

  /// No description provided for @clientSearchingDriverMessage.
  ///
  /// In en, this message translates to:
  /// **'Looking for nearby availability.'**
  String get clientSearchingDriverMessage;

  /// No description provided for @clientDriverAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver assigned'**
  String get clientDriverAssignedTitle;

  /// No description provided for @clientDriverAssignedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your driver is reviewing the request.'**
  String get clientDriverAssignedMessage;

  /// No description provided for @clientDriverAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver confirmed'**
  String get clientDriverAcceptedTitle;

  /// No description provided for @clientDriverAcceptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your driver accepted the trip.'**
  String get clientDriverAcceptedMessage;

  /// No description provided for @clientDriverOnTheWayStatus.
  ///
  /// In en, this message translates to:
  /// **'Driver on the way'**
  String get clientDriverOnTheWayStatus;

  /// No description provided for @clientDriverArrivedStatus.
  ///
  /// In en, this message translates to:
  /// **'Driver arrived at pickup'**
  String get clientDriverArrivedStatus;

  /// No description provided for @clientNotAttendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver unavailable'**
  String get clientNotAttendedTitle;

  /// No description provided for @clientNotAttendedMessage.
  ///
  /// In en, this message translates to:
  /// **'The driver could not take the trip. Try again.'**
  String get clientNotAttendedMessage;

  /// No description provided for @clientNoShowTitle.
  ///
  /// In en, this message translates to:
  /// **'No-show recorded'**
  String get clientNoShowTitle;

  /// No description provided for @clientNoShowMessage.
  ///
  /// In en, this message translates to:
  /// **'The driver marked a no-show.'**
  String get clientNoShowMessage;

  /// No description provided for @clientNoShowFeeMessage.
  ///
  /// In en, this message translates to:
  /// **'The driver marked a no-show. Fee applied: €{fee}.'**
  String clientNoShowFeeMessage(Object fee);

  /// No description provided for @clientRequestFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request failed'**
  String get clientRequestFailedTitle;

  /// No description provided for @clientRequestFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to request a ride right now.'**
  String get clientRequestFailedMessage;

  /// No description provided for @clientBackToHomeCta.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get clientBackToHomeCta;

  /// No description provided for @clientRequestAgainCta.
  ///
  /// In en, this message translates to:
  /// **'Request again'**
  String get clientRequestAgainCta;

  /// No description provided for @clientCloseCta.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get clientCloseCta;

  /// No description provided for @recoveryRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t restore your trip'**
  String get recoveryRequiredTitle;

  /// No description provided for @recoveryRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Retry or return home to start again.'**
  String get recoveryRequiredMessage;

  /// No description provided for @clientCancelTripCta.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride'**
  String get clientCancelTripCta;

  /// No description provided for @clientCancelTripConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride?'**
  String get clientCancelTripConfirmTitle;

  /// No description provided for @clientCancelTripConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancelling ends the ride immediately.'**
  String get clientCancelTripConfirmMessage;

  /// No description provided for @clientCancelTripConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm cancellation'**
  String get clientCancelTripConfirmCta;

  /// No description provided for @clientCancelTripFeeHint.
  ///
  /// In en, this message translates to:
  /// **'A cancellation fee may apply depending on the current status.'**
  String get clientCancelTripFeeHint;

  /// No description provided for @clientCancelTripFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to cancel the ride.'**
  String get clientCancelTripFailedMessage;

  /// No description provided for @clientCancelTripNoFeeMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancellation without fees.'**
  String get clientCancelTripNoFeeMessage;

  /// No description provided for @clientCancelTripFeeMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee applied: €{amount}.'**
  String clientCancelTripFeeMessage(Object amount);

  /// No description provided for @clientCancelTripResetCta.
  ///
  /// In en, this message translates to:
  /// **'Request a new ride'**
  String get clientCancelTripResetCta;

  /// No description provided for @clientTripCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip cancelled'**
  String get clientTripCancelledTitle;

  /// No description provided for @clientTripCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'The trip was cancelled.'**
  String get clientTripCancelledMessage;

  /// No description provided for @clientTripCancelledByDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver cancelled'**
  String get clientTripCancelledByDriverTitle;

  /// No description provided for @clientTripCancelledByDriverMessage.
  ///
  /// In en, this message translates to:
  /// **'The driver cancelled the trip.'**
  String get clientTripCancelledByDriverMessage;

  /// No description provided for @keepTripCta.
  ///
  /// In en, this message translates to:
  /// **'Keep trip'**
  String get keepTripCta;

  /// No description provided for @driverCancelTripCta.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride'**
  String get driverCancelTripCta;

  /// No description provided for @driverCancelTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride'**
  String get driverCancelTripTitle;

  /// No description provided for @driverCancelTripSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a reason to log.'**
  String get driverCancelTripSubtitle;

  /// No description provided for @driverCancelTripReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get driverCancelTripReasonLabel;

  /// No description provided for @driverCancelTripNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional note (optional)'**
  String get driverCancelTripNoteLabel;

  /// No description provided for @driverCancelTripNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a detail if needed.'**
  String get driverCancelTripNoteHint;

  /// No description provided for @driverCancelTripConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm cancellation'**
  String get driverCancelTripConfirmCta;

  /// No description provided for @driverCancelTripFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to cancel the trip.'**
  String get driverCancelTripFailedMessage;

  /// No description provided for @driverNoShowFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to mark the no-show.'**
  String get driverNoShowFailedMessage;

  /// No description provided for @driverCancelReasonVehicleIssue.
  ///
  /// In en, this message translates to:
  /// **'Vehicle issue'**
  String get driverCancelReasonVehicleIssue;

  /// No description provided for @driverCancelReasonUnsafeConditions.
  ///
  /// In en, this message translates to:
  /// **'Unsafe conditions'**
  String get driverCancelReasonUnsafeConditions;

  /// No description provided for @driverCancelReasonDelayedTooLong.
  ///
  /// In en, this message translates to:
  /// **'Delay is too long'**
  String get driverCancelReasonDelayedTooLong;

  /// No description provided for @driverCancelReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get driverCancelReasonOther;

  /// No description provided for @requestExtraTimeCta.
  ///
  /// In en, this message translates to:
  /// **'Request extra time'**
  String get requestExtraTimeCta;

  /// No description provided for @extensionAcceptCta.
  ///
  /// In en, this message translates to:
  /// **'Accept extra time'**
  String get extensionAcceptCta;

  /// No description provided for @extensionDeclineCta.
  ///
  /// In en, this message translates to:
  /// **'Decline extra time'**
  String get extensionDeclineCta;

  /// No description provided for @extensionRequestPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Extra time request sent.'**
  String get extensionRequestPendingMessage;

  /// No description provided for @extensionRequestAcceptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Extra time approved.'**
  String get extensionRequestAcceptedMessage;

  /// No description provided for @extensionRequestDeclinedMessage.
  ///
  /// In en, this message translates to:
  /// **'Extra time declined.'**
  String get extensionRequestDeclinedMessage;

  /// No description provided for @extensionRequestExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Extra time window expired.'**
  String get extensionRequestExpiredMessage;

  /// No description provided for @clientDebtLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to request trip'**
  String get clientDebtLimitTitle;

  /// No description provided for @clientDebtLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'Your balance reached the debt limit. Please top up to request a new trip.'**
  String get clientDebtLimitMessage;

  /// No description provided for @driverDetailsLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading driver details.'**
  String get driverDetailsLoadingMessage;

  /// No description provided for @driverDetailsFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load driver details.'**
  String get driverDetailsFailedMessage;

  /// No description provided for @loadingAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking availability'**
  String get loadingAvailabilityTitle;

  /// No description provided for @loadingAvailabilityMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching your current status.'**
  String get loadingAvailabilityMessage;

  /// No description provided for @errorAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Availability unavailable'**
  String get errorAvailabilityTitle;

  /// No description provided for @emptyDriverProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile missing'**
  String get emptyDriverProfileTitle;

  /// No description provided for @emptyDriverProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'We could not load your driver profile.'**
  String get emptyDriverProfileMessage;

  /// No description provided for @driverAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get driverAvailabilityTitle;

  /// No description provided for @driverAvailabilityOnlineMessage.
  ///
  /// In en, this message translates to:
  /// **'You are visible to riders and can receive trips.'**
  String get driverAvailabilityOnlineMessage;

  /// No description provided for @driverAvailabilityOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'You are offline and will not receive trips.'**
  String get driverAvailabilityOfflineMessage;

  /// No description provided for @loadingTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading trips'**
  String get loadingTripsTitle;

  /// No description provided for @loadingTripsMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching trip updates.'**
  String get loadingTripsMessage;

  /// No description provided for @errorTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trips unavailable'**
  String get errorTripsTitle;

  /// No description provided for @errorTripsMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load trips right now.'**
  String get errorTripsMessage;

  /// No description provided for @emptyIncomingTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'No incoming trips'**
  String get emptyIncomingTripsTitle;

  /// No description provided for @emptyIncomingTripsMessage.
  ///
  /// In en, this message translates to:
  /// **'Stay online to receive new requests.'**
  String get emptyIncomingTripsMessage;

  /// No description provided for @driverIncomingTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming trips'**
  String get driverIncomingTripsTitle;

  /// No description provided for @driverTripRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'New trip request'**
  String get driverTripRequestTitle;

  /// No description provided for @driverTripRequestRoute.
  ///
  /// In en, this message translates to:
  /// **'Pickup {pickupLat}, {pickupLng} → Dropoff {dropoffLat}, {dropoffLng}'**
  String driverTripRequestRoute(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  );

  /// No description provided for @driverNavigateToPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Navigate to pickup'**
  String get driverNavigateToPickupTitle;

  /// No description provided for @driverMarkEnRouteCta.
  ///
  /// In en, this message translates to:
  /// **'Mark enroute'**
  String get driverMarkEnRouteCta;

  /// No description provided for @driverMarkArrivedCta.
  ///
  /// In en, this message translates to:
  /// **'Arrived at pickup'**
  String get driverMarkArrivedCta;

  /// No description provided for @driverMarkNoShowCta.
  ///
  /// In en, this message translates to:
  /// **'Mark no-show'**
  String get driverMarkNoShowCta;

  /// No description provided for @driverStartTripCta.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get driverStartTripCta;

  /// No description provided for @driverArriveDestinationCta.
  ///
  /// In en, this message translates to:
  /// **'Arrive at destination'**
  String get driverArriveDestinationCta;

  /// No description provided for @driverStartExtensionWindowCta.
  ///
  /// In en, this message translates to:
  /// **'Start extension window'**
  String get driverStartExtensionWindowCta;

  /// No description provided for @driverFinalizeTripCta.
  ///
  /// In en, this message translates to:
  /// **'Finalize trip'**
  String get driverFinalizeTripCta;

  /// No description provided for @loadingReservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading reservations'**
  String get loadingReservationsTitle;

  /// No description provided for @loadingReservationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching your upcoming rides.'**
  String get loadingReservationsMessage;

  /// No description provided for @errorReservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservations unavailable'**
  String get errorReservationsTitle;

  /// No description provided for @errorReservationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load reservations.'**
  String get errorReservationsMessage;

  /// No description provided for @emptyReservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No reservations'**
  String get emptyReservationsTitle;

  /// No description provided for @emptyReservationsMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have upcoming reservations.'**
  String get emptyReservationsMessage;

  /// No description provided for @createReservationCta.
  ///
  /// In en, this message translates to:
  /// **'Create reservation'**
  String get createReservationCta;

  /// No description provided for @createReservationTitle.
  ///
  /// In en, this message translates to:
  /// **'New reservation'**
  String get createReservationTitle;

  /// No description provided for @createReservationSubmitCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm reservation'**
  String get createReservationSubmitCta;

  /// No description provided for @createReservationErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to create reservation'**
  String get createReservationErrorTitle;

  /// No description provided for @reservationDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Reservation date'**
  String get reservationDateLabel;

  /// No description provided for @reservationDatePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select a date.'**
  String get reservationDatePlaceholder;

  /// No description provided for @reservationDateRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select a date.'**
  String get reservationDateRequiredError;

  /// No description provided for @reservationTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reservation time'**
  String get reservationTimeLabel;

  /// No description provided for @reservationTimePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select a time.'**
  String get reservationTimePlaceholder;

  /// No description provided for @reservationTimeRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select a time.'**
  String get reservationTimeRequiredError;

  /// No description provided for @selectDateCta.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get selectDateCta;

  /// No description provided for @selectTimeCta.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get selectTimeCta;

  /// No description provided for @reservationPickupSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup location'**
  String get reservationPickupSectionTitle;

  /// No description provided for @reservationPickupLatitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup latitude'**
  String get reservationPickupLatitudeLabel;

  /// No description provided for @reservationPickupLongitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup longitude'**
  String get reservationPickupLongitudeLabel;

  /// No description provided for @reservationDestinationSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get reservationDestinationSectionTitle;

  /// No description provided for @reservationDestinationLatitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination latitude'**
  String get reservationDestinationLatitudeLabel;

  /// No description provided for @reservationDestinationLongitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination longitude'**
  String get reservationDestinationLongitudeLabel;

  /// No description provided for @reservationPastTimeError.
  ///
  /// In en, this message translates to:
  /// **'The selected time has already passed. Choose a different time.'**
  String get reservationPastTimeError;

  /// No description provided for @reservationDriverUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'No drivers are available for that time.'**
  String get reservationDriverUnavailableError;

  /// No description provided for @reservationVehicleUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'No vehicles are available for that time.'**
  String get reservationVehicleUnavailableError;

  /// No description provided for @reservationCoordinateInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid coordinate.'**
  String get reservationCoordinateInvalidError;

  /// No description provided for @genericErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericErrorMessage;

  /// No description provided for @reservationStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Status: scheduled'**
  String get reservationStatusScheduled;

  /// No description provided for @reservationStatusDispatched.
  ///
  /// In en, this message translates to:
  /// **'Status: dispatched'**
  String get reservationStatusDispatched;

  /// No description provided for @reservationStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Status: completed'**
  String get reservationStatusCompleted;

  /// No description provided for @reservationStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Status: not attended'**
  String get reservationStatusFailed;

  /// No description provided for @reservationFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'We could not assign a driver in time.'**
  String get reservationFailedMessage;

  /// No description provided for @reservationScheduledLabel.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for {date} at {time}'**
  String reservationScheduledLabel(Object date, Object time);

  /// No description provided for @reservationRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup {pickupLat}, {pickupLng} → Dropoff {dropoffLat}, {dropoffLng}'**
  String reservationRouteLabel(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  );

  /// No description provided for @emptyTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get emptyTripsTitle;

  /// No description provided for @emptyTripsMessage.
  ///
  /// In en, this message translates to:
  /// **'Your trip history will appear here.'**
  String get emptyTripsMessage;

  /// No description provided for @tripStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get tripStatusAssigned;

  /// No description provided for @tripStatusArriving.
  ///
  /// In en, this message translates to:
  /// **'Arriving'**
  String get tripStatusArriving;

  /// No description provided for @tripStatusCancelledClient.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by client'**
  String get tripStatusCancelledClient;

  /// No description provided for @tripStatusCancelledDriver.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by driver'**
  String get tripStatusCancelledDriver;

  /// No description provided for @tripStatusNoShow.
  ///
  /// In en, this message translates to:
  /// **'No show'**
  String get tripStatusNoShow;

  /// No description provided for @tripStatusFinalized.
  ///
  /// In en, this message translates to:
  /// **'Finalized'**
  String get tripStatusFinalized;

  /// No description provided for @tripStatusCharged.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get tripStatusCharged;

  /// No description provided for @tripStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get tripStatusDeclined;

  /// No description provided for @tripDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date {date}'**
  String tripDateLabel(Object date);

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @loadingAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading account'**
  String get loadingAccountTitle;

  /// No description provided for @loadingAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching your profile.'**
  String get loadingAccountMessage;

  /// No description provided for @errorAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account unavailable'**
  String get errorAccountTitle;

  /// No description provided for @errorAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load account details.'**
  String get errorAccountMessage;

  /// No description provided for @emptyAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account missing'**
  String get emptyAccountTitle;

  /// No description provided for @emptyAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'We could not find your account details.'**
  String get emptyAccountMessage;

  /// No description provided for @accountBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount} €'**
  String accountBalanceLabel(Object amount);

  /// No description provided for @driverProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver profile'**
  String get driverProfileTitle;

  /// No description provided for @driverProfileStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String driverProfileStatus(Object status);

  /// No description provided for @driverProfileVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle {id}'**
  String driverProfileVehicle(Object id);

  /// No description provided for @driverStatusBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get driverStatusBusy;

  /// No description provided for @loadingDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading dashboard'**
  String get loadingDashboardTitle;

  /// No description provided for @loadingDashboardMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching the latest KPIs.'**
  String get loadingDashboardMessage;

  /// No description provided for @errorDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard unavailable'**
  String get errorDashboardTitle;

  /// No description provided for @errorDashboardMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load dashboard metrics.'**
  String get errorDashboardMessage;

  /// No description provided for @emptyDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get emptyDashboardTitle;

  /// No description provided for @emptyDashboardMessage.
  ///
  /// In en, this message translates to:
  /// **'KPIs will appear once trips start.'**
  String get emptyDashboardMessage;

  /// No description provided for @dashboardRidesTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Rides today: {count}'**
  String dashboardRidesTodayLabel(Object count);

  /// No description provided for @dashboardActiveDriversLabel.
  ///
  /// In en, this message translates to:
  /// **'Active drivers: {count}'**
  String dashboardActiveDriversLabel(Object count);

  /// No description provided for @dashboardRevenueLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue today: {amount} €'**
  String dashboardRevenueLabel(Object amount);

  /// No description provided for @loadingUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading users'**
  String get loadingUsersTitle;

  /// No description provided for @loadingUsersMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching user list.'**
  String get loadingUsersMessage;

  /// No description provided for @errorUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users unavailable'**
  String get errorUsersTitle;

  /// No description provided for @errorUsersMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load users.'**
  String get errorUsersMessage;

  /// No description provided for @emptyUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get emptyUsersTitle;

  /// No description provided for @emptyUsersMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no users to display.'**
  String get emptyUsersMessage;

  /// No description provided for @adminUserDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'User details'**
  String get adminUserDetailsTitle;

  /// No description provided for @adminUserBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String adminUserBalanceLabel(Object amount);

  /// No description provided for @adminUserDebtLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Debt limit {amount}'**
  String adminUserDebtLimitLabel(Object amount);

  /// No description provided for @adminUserAvailabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Availability {status}'**
  String adminUserAvailabilityLabel(Object status);

  /// No description provided for @adminUserAvailabilityOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get adminUserAvailabilityOnline;

  /// No description provided for @adminUserAvailabilityOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get adminUserAvailabilityOffline;

  /// No description provided for @adminUserAvailabilityBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get adminUserAvailabilityBusy;

  /// No description provided for @adminUserAvailabilityUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get adminUserAvailabilityUnknown;

  /// No description provided for @adminAdjustBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust balance'**
  String get adminAdjustBalanceTitle;

  /// No description provided for @adminAdjustBalanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Apply a positive or negative adjustment with a reason.'**
  String get adminAdjustBalanceSubtitle;

  /// No description provided for @adminBalanceDeltaLabel.
  ///
  /// In en, this message translates to:
  /// **'Adjustment amount'**
  String get adminBalanceDeltaLabel;

  /// No description provided for @adminBalanceDeltaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. -5.00'**
  String get adminBalanceDeltaHint;

  /// No description provided for @adminBalanceDeltaHelper.
  ///
  /// In en, this message translates to:
  /// **'Use negative values to decrease balance.'**
  String get adminBalanceDeltaHelper;

  /// No description provided for @adminBalanceReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get adminBalanceReasonLabel;

  /// No description provided for @adminBalanceReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Manual correction'**
  String get adminBalanceReasonHint;

  /// No description provided for @adminBalanceApplyCta.
  ///
  /// In en, this message translates to:
  /// **'Apply adjustment'**
  String get adminBalanceApplyCta;

  /// No description provided for @adminBalanceUpdateSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Balance updated.'**
  String get adminBalanceUpdateSuccessMessage;

  /// No description provided for @adminBalanceUpdateFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to update balance.'**
  String get adminBalanceUpdateFailedMessage;

  /// No description provided for @adminBalanceDeltaInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get adminBalanceDeltaInvalidMessage;

  /// No description provided for @adminBalanceReasonRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Reason is required.'**
  String get adminBalanceReasonRequiredMessage;

  /// No description provided for @roleClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get roleClientLabel;

  /// No description provided for @roleDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriverLabel;

  /// No description provided for @roleAdminLabel.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdminLabel;

  /// No description provided for @loadingFleetTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading fleet'**
  String get loadingFleetTitle;

  /// No description provided for @loadingFleetMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching vehicles.'**
  String get loadingFleetMessage;

  /// No description provided for @errorFleetTitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet unavailable'**
  String get errorFleetTitle;

  /// No description provided for @errorFleetMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load fleet.'**
  String get errorFleetMessage;

  /// No description provided for @emptyFleetTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles'**
  String get emptyFleetTitle;

  /// No description provided for @emptyFleetMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no vehicles to display.'**
  String get emptyFleetMessage;

  /// No description provided for @fleetVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle {plate}'**
  String fleetVehicleTitle(Object plate);

  /// No description provided for @fleetVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'{make} {model} · {color} · {capacity} seats'**
  String fleetVehicleDetails(
    Object make,
    Object model,
    Object color,
    Object capacity,
  );

  /// No description provided for @adminFleetAssignedDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver {name}'**
  String adminFleetAssignedDriverLabel(Object name);

  /// No description provided for @adminFleetAvailabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Availability {status}'**
  String adminFleetAvailabilityLabel(Object status);

  /// No description provided for @adminFleetDriverUnassignedLabel.
  ///
  /// In en, this message translates to:
  /// **'No driver assigned'**
  String get adminFleetDriverUnassignedLabel;

  /// No description provided for @adminFleetAssignDriverCta.
  ///
  /// In en, this message translates to:
  /// **'Assign driver'**
  String get adminFleetAssignDriverCta;

  /// No description provided for @adminFleetAssignDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign driver'**
  String get adminFleetAssignDriverTitle;

  /// No description provided for @adminFleetAssignDriverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a driver for this vehicle.'**
  String get adminFleetAssignDriverSubtitle;

  /// No description provided for @adminFleetAssignDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get adminFleetAssignDriverLabel;

  /// No description provided for @adminFleetAssignDriverUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get adminFleetAssignDriverUnassigned;

  /// No description provided for @adminFleetAssignDriverOption.
  ///
  /// In en, this message translates to:
  /// **'{name} · {status}'**
  String adminFleetAssignDriverOption(Object name, Object status);

  /// No description provided for @adminFleetAssignDriverConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm assignment'**
  String get adminFleetAssignDriverConfirmCta;

  /// No description provided for @adminFleetAssignDriverSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Assignment updated.'**
  String get adminFleetAssignDriverSuccessMessage;

  /// No description provided for @adminFleetAssignDriverFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to update assignment.'**
  String get adminFleetAssignDriverFailedMessage;

  /// No description provided for @adminFleetAssignDriverBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Driver is on an active trip.'**
  String get adminFleetAssignDriverBlockedMessage;

  /// No description provided for @loadingTariffsTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading tariffs'**
  String get loadingTariffsTitle;

  /// No description provided for @loadingTariffsMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching pricing configuration.'**
  String get loadingTariffsMessage;

  /// No description provided for @errorTariffsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tariffs unavailable'**
  String get errorTariffsTitle;

  /// No description provided for @errorTariffsMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load tariffs.'**
  String get errorTariffsMessage;

  /// No description provided for @emptyTariffsTitle.
  ///
  /// In en, this message translates to:
  /// **'No tariffs available'**
  String get emptyTariffsTitle;

  /// No description provided for @emptyTariffsMessage.
  ///
  /// In en, this message translates to:
  /// **'There is no tariff configuration to display.'**
  String get emptyTariffsMessage;

  /// No description provided for @adminTariffSaveSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Tariff settings updated.'**
  String get adminTariffSaveSuccessMessage;

  /// No description provided for @adminTariffSaveFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to update tariff settings.'**
  String get adminTariffSaveFailedMessage;

  /// No description provided for @adminTariffInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the values and try again.'**
  String get adminTariffInvalidMessage;

  /// No description provided for @adminTariffCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3.50'**
  String get adminTariffCurrencyHint;

  /// No description provided for @adminTariffMinutesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5'**
  String get adminTariffMinutesHint;

  /// No description provided for @adminTariffMultiplierHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1.25'**
  String get adminTariffMultiplierHint;

  /// No description provided for @adminTariffBaseFareFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Base fare (€)'**
  String get adminTariffBaseFareFieldLabel;

  /// No description provided for @adminTariffPerKmFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Per km (€)'**
  String get adminTariffPerKmFieldLabel;

  /// No description provided for @adminTariffPerMinuteFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Per minute (€)'**
  String get adminTariffPerMinuteFieldLabel;

  /// No description provided for @adminTariffWaitingPerMinuteFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting per minute (€)'**
  String get adminTariffWaitingPerMinuteFieldLabel;

  /// No description provided for @adminTariffPenaltyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Penalty (€)'**
  String get adminTariffPenaltyFieldLabel;

  /// No description provided for @adminTariffMinimumFareFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum fare (€)'**
  String get adminTariffMinimumFareFieldLabel;

  /// No description provided for @adminTariffCancelBeforeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancellation before arrival (€)'**
  String get adminTariffCancelBeforeFieldLabel;

  /// No description provided for @adminTariffCancelAfterFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancellation after arrival (€)'**
  String get adminTariffCancelAfterFieldLabel;

  /// No description provided for @adminTariffNoShowThresholdFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'No-show threshold (minutes)'**
  String get adminTariffNoShowThresholdFieldLabel;

  /// No description provided for @adminTariffNoShowFeeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'No-show fee (€)'**
  String get adminTariffNoShowFeeFieldLabel;

  /// No description provided for @adminTariffSaveConfigCta.
  ///
  /// In en, this message translates to:
  /// **'Save tariff configuration'**
  String get adminTariffSaveConfigCta;

  /// No description provided for @adminTariffHolidayMultiplierFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Holiday multiplier'**
  String get adminTariffHolidayMultiplierFieldLabel;

  /// No description provided for @adminTariffTimeBandMultiplierFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Time band multiplier'**
  String get adminTariffTimeBandMultiplierFieldLabel;

  /// No description provided for @adminTariffWeekdayMultiplierFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekday multiplier'**
  String get adminTariffWeekdayMultiplierFieldLabel;

  /// No description provided for @adminTariffSaveMultipliersCta.
  ///
  /// In en, this message translates to:
  /// **'Save multipliers'**
  String get adminTariffSaveMultipliersCta;

  /// No description provided for @tariffConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Tariff configuration'**
  String get tariffConfigTitle;

  /// No description provided for @tariffBaseFareLabel.
  ///
  /// In en, this message translates to:
  /// **'Base fare {amount} €'**
  String tariffBaseFareLabel(Object amount);

  /// No description provided for @tariffPerKmLabel.
  ///
  /// In en, this message translates to:
  /// **'Per km {amount} €'**
  String tariffPerKmLabel(Object amount);

  /// No description provided for @tariffPerMinuteLabel.
  ///
  /// In en, this message translates to:
  /// **'Per minute {amount} €'**
  String tariffPerMinuteLabel(Object amount);

  /// No description provided for @tariffWaitingPerMinuteLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting per minute {amount} €'**
  String tariffWaitingPerMinuteLabel(Object amount);

  /// No description provided for @tariffPenaltyLabel.
  ///
  /// In en, this message translates to:
  /// **'Penalty {amount} €'**
  String tariffPenaltyLabel(Object amount);

  /// No description provided for @tariffMinimumFareLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum fare {amount} €'**
  String tariffMinimumFareLabel(Object amount);

  /// No description provided for @tariffNoShowThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'No-show threshold {value}'**
  String tariffNoShowThresholdLabel(Object value);

  /// No description provided for @tariffNoShowFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'No-show fee {amount} €'**
  String tariffNoShowFeeLabel(Object amount);

  /// No description provided for @tariffMultipliersTitle.
  ///
  /// In en, this message translates to:
  /// **'Tariff multipliers'**
  String get tariffMultipliersTitle;

  /// No description provided for @tariffHolidayMultiplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Holiday {multiplier}×'**
  String tariffHolidayMultiplierLabel(Object multiplier);

  /// No description provided for @tariffTimeBandMultiplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Time band {multiplier}×'**
  String tariffTimeBandMultiplierLabel(Object multiplier);

  /// No description provided for @tariffWeekdayMultiplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekday {multiplier}×'**
  String tariffWeekdayMultiplierLabel(Object multiplier);

  /// No description provided for @tariffPeakMultiplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Peak {multiplier}×'**
  String tariffPeakMultiplierLabel(Object multiplier);

  /// No description provided for @tariffNightMultiplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Night {multiplier}×'**
  String tariffNightMultiplierLabel(Object multiplier);

  /// No description provided for @loadingReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading reports'**
  String get loadingReportsTitle;

  /// No description provided for @loadingReportsMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching trip reports.'**
  String get loadingReportsMessage;

  /// No description provided for @errorReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports unavailable'**
  String get errorReportsTitle;

  /// No description provided for @errorReportsMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load reports.'**
  String get errorReportsMessage;

  /// No description provided for @emptyReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports available'**
  String get emptyReportsTitle;

  /// No description provided for @emptyReportsMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no trips in the selected period.'**
  String get emptyReportsMessage;

  /// No description provided for @adminReportsFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get adminReportsFiltersTitle;

  /// No description provided for @adminReportsDateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get adminReportsDateRangeLabel;

  /// No description provided for @adminReportsDateRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{start} - {end}'**
  String adminReportsDateRangeValue(Object start, Object end);

  /// No description provided for @adminReportsDateRangeCta.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get adminReportsDateRangeCta;

  /// No description provided for @adminReportsDateRangePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select period'**
  String get adminReportsDateRangePickerTitle;

  /// No description provided for @adminReportsGroupingLabel.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get adminReportsGroupingLabel;

  /// No description provided for @adminReportsGroupingClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get adminReportsGroupingClient;

  /// No description provided for @adminReportsGroupingDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get adminReportsGroupingDriver;

  /// No description provided for @adminReportsGroupingVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get adminReportsGroupingVehicle;

  /// No description provided for @adminReportsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get adminReportsSummaryTitle;

  /// No description provided for @adminReportsMetricTripsLabel.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get adminReportsMetricTripsLabel;

  /// No description provided for @adminReportsMetricDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get adminReportsMetricDurationLabel;

  /// No description provided for @adminReportsMetricDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get adminReportsMetricDistanceLabel;

  /// No description provided for @adminReportsMetricCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get adminReportsMetricCostLabel;

  /// No description provided for @adminReportsMetricDebtLabel.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get adminReportsMetricDebtLabel;

  /// No description provided for @adminReportsExportCta.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get adminReportsExportCta;

  /// No description provided for @adminReportsExportCopiedMessage.
  ///
  /// In en, this message translates to:
  /// **'CSV copied to clipboard.'**
  String get adminReportsExportCopiedMessage;

  /// No description provided for @adminReportsTableTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get adminReportsTableTitle;

  /// No description provided for @adminReportsRowMetrics.
  ///
  /// In en, this message translates to:
  /// **'Trips {trips} • Time {duration} • Distance {distance} • Costs {cost} • Debt {debt}'**
  String adminReportsRowMetrics(
    Object trips,
    Object duration,
    Object distance,
    Object cost,
    Object debt,
  );

  /// No description provided for @adminReportsUnassignedDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Unassigned driver'**
  String get adminReportsUnassignedDriverLabel;

  /// No description provided for @adminReportsUnassignedVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Unassigned vehicle'**
  String get adminReportsUnassignedVehicleLabel;

  /// No description provided for @adminReportsUnknownClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown client'**
  String get adminReportsUnknownClientLabel;

  /// No description provided for @adminReportsUnknownDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown driver'**
  String get adminReportsUnknownDriverLabel;

  /// No description provided for @adminReportsUnknownVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown vehicle'**
  String get adminReportsUnknownVehicleLabel;

  /// No description provided for @adminReportsCsvSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get adminReportsCsvSummaryLabel;

  /// No description provided for @reportTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip {id}'**
  String reportTripTitle(Object id);

  /// No description provided for @reportTripDate.
  ///
  /// In en, this message translates to:
  /// **'Requested {date}'**
  String reportTripDate(Object date);

  /// No description provided for @reportTripFare.
  ///
  /// In en, this message translates to:
  /// **'Fare {amount} €'**
  String reportTripFare(Object amount);

  /// No description provided for @loadingAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading audit log'**
  String get loadingAuditTitle;

  /// No description provided for @loadingAuditMessage.
  ///
  /// In en, this message translates to:
  /// **'Fetching recent activity.'**
  String get loadingAuditMessage;

  /// No description provided for @errorAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit unavailable'**
  String get errorAuditTitle;

  /// No description provided for @errorAuditMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load audit log.'**
  String get errorAuditMessage;

  /// No description provided for @emptyAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'No audit entries'**
  String get emptyAuditTitle;

  /// No description provided for @emptyAuditMessage.
  ///
  /// In en, this message translates to:
  /// **'No administrative actions recorded yet.'**
  String get emptyAuditMessage;

  /// No description provided for @adminAuditFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get adminAuditFiltersTitle;

  /// No description provided for @adminAuditDateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get adminAuditDateRangeLabel;

  /// No description provided for @adminAuditDateRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{start} - {end}'**
  String adminAuditDateRangeValue(Object start, Object end);

  /// No description provided for @adminAuditDateRangeCta.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get adminAuditDateRangeCta;

  /// No description provided for @adminAuditDateRangePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select period'**
  String get adminAuditDateRangePickerTitle;

  /// No description provided for @adminAuditActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get adminAuditActionLabel;

  /// No description provided for @adminAuditActionAll.
  ///
  /// In en, this message translates to:
  /// **'All actions'**
  String get adminAuditActionAll;

  /// No description provided for @adminAuditActionBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustments'**
  String get adminAuditActionBalance;

  /// No description provided for @adminAuditActionTariff.
  ///
  /// In en, this message translates to:
  /// **'Tariff changes'**
  String get adminAuditActionTariff;

  /// No description provided for @adminAuditBalanceAdjustmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment'**
  String get adminAuditBalanceAdjustmentTitle;

  /// No description provided for @adminAuditBalanceAdjustmentDetail.
  ///
  /// In en, this message translates to:
  /// **'Amount {amount} • Reason {reason}'**
  String adminAuditBalanceAdjustmentDetail(Object amount, Object reason);

  /// No description provided for @adminAuditTariffUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Tariff update'**
  String get adminAuditTariffUpdateTitle;

  /// No description provided for @adminAuditTariffUpdateDetail.
  ///
  /// In en, this message translates to:
  /// **'Base {base} • Km {perKm} • Min {perMinute}'**
  String adminAuditTariffUpdateDetail(
    Object base,
    Object perKm,
    Object perMinute,
  );

  /// No description provided for @adminAuditTariffMultiplierUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Tariff multipliers updated'**
  String get adminAuditTariffMultiplierUpdateTitle;

  /// No description provided for @adminAuditTariffMultiplierUpdateDetail.
  ///
  /// In en, this message translates to:
  /// **'Holiday {holiday}× • Time band {timeBand}× • Weekday {weekday}×'**
  String adminAuditTariffMultiplierUpdateDetail(
    Object holiday,
    Object timeBand,
    Object weekday,
  );

  /// No description provided for @auditEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Action {action}'**
  String auditEntryTitle(Object action);

  /// No description provided for @auditEntryMeta.
  ///
  /// In en, this message translates to:
  /// **'Actor {actor} · Target {target}'**
  String auditEntryMeta(Object actor, Object target);

  /// No description provided for @auditEntryTimestamp.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String auditEntryTimestamp(Object date, Object time);

  /// No description provided for @accountDebtLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Debt limit {amount} €'**
  String accountDebtLimitLabel(Object amount);

  /// No description provided for @accountSuspendedLabel.
  ///
  /// In en, this message translates to:
  /// **'Account suspended'**
  String get accountSuspendedLabel;

  /// No description provided for @accountRoleSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get accountRoleSectionTitle;

  /// No description provided for @accountRoleSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Current role: {role}'**
  String accountRoleSectionSubtitle(Object role);

  /// No description provided for @accountRoleSwitchCta.
  ///
  /// In en, this message translates to:
  /// **'Switch role'**
  String get accountRoleSwitchCta;

  /// No description provided for @accountRoleSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch role'**
  String get accountRoleSwitchTitle;

  /// No description provided for @accountRoleSwitchMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose the experience you want to open.'**
  String get accountRoleSwitchMessage;

  /// No description provided for @accountClientSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Client details'**
  String get accountClientSectionTitle;

  /// No description provided for @accountDriverMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'Driver details are not available yet.'**
  String get accountDriverMissingMessage;

  /// No description provided for @accountAdminSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin overview'**
  String get accountAdminSectionTitle;

  /// No description provided for @accountAdminSectionMessage.
  ///
  /// In en, this message translates to:
  /// **'Manage fleet, users, and reports from the admin area.'**
  String get accountAdminSectionMessage;

  /// No description provided for @tripTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip timeline'**
  String get tripTimelineTitle;

  /// No description provided for @tripTimelineOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip overview'**
  String get tripTimelineOverviewTitle;

  /// No description provided for @tripDateFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get tripDateFieldLabel;

  /// No description provided for @tripTimeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get tripTimeFieldLabel;

  /// No description provided for @tripRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get tripRouteLabel;

  /// No description provided for @tripMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Route map'**
  String get tripMapTitle;

  /// No description provided for @reservationSelectPickupCta.
  ///
  /// In en, this message translates to:
  /// **'Select pickup'**
  String get reservationSelectPickupCta;

  /// No description provided for @reservationSelectDestinationCta.
  ///
  /// In en, this message translates to:
  /// **'Select destination'**
  String get reservationSelectDestinationCta;

  /// No description provided for @reservationLocationPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select a location'**
  String get reservationLocationPlaceholder;

  /// No description provided for @editPickupAction.
  ///
  /// In en, this message translates to:
  /// **'Edit pickup'**
  String get editPickupAction;

  /// No description provided for @editDestinationAction.
  ///
  /// In en, this message translates to:
  /// **'Edit destination'**
  String get editDestinationAction;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @editReservationTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reservation'**
  String get editReservationTitle;

  /// No description provided for @updateReservationSubmitCta.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get updateReservationSubmitCta;

  /// No description provided for @editReservationCta.
  ///
  /// In en, this message translates to:
  /// **'Edit reservation'**
  String get editReservationCta;

  /// No description provided for @updateReservationErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to update reservation'**
  String get updateReservationErrorTitle;

  /// No description provided for @offlineModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline mode'**
  String get offlineModeTitle;

  /// No description provided for @offlineSearchCachedMessage.
  ///
  /// In en, this message translates to:
  /// **'Showing recently searched locations. Connect to search new locations.'**
  String get offlineSearchCachedMessage;

  /// No description provided for @offlineEstimatesMessage.
  ///
  /// In en, this message translates to:
  /// **'Estimates are not available offline. Connect to see pricing.'**
  String get offlineEstimatesMessage;

  /// No description provided for @offlineRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get offlineRecoveryTitle;

  /// No description provided for @offlineRecoveryMessage.
  ///
  /// In en, this message translates to:
  /// **'Synchronizing your location data...'**
  String get offlineRecoveryMessage;

  /// No description provided for @useCurrentLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocationLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
