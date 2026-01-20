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
  /// In pt_PT, this message translates to:
  /// **'Local Transport'**
  String get appTitle;

  /// No description provided for @routeLoginTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar sessão'**
  String get routeLoginTitle;

  /// No description provided for @routeClientHomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Início do cliente'**
  String get routeClientHomeTitle;

  /// No description provided for @routeDriverHomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Início do motorista'**
  String get routeDriverHomeTitle;

  /// No description provided for @routeDriverRequestsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedidos pendentes'**
  String get routeDriverRequestsTitle;

  /// No description provided for @routeTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem'**
  String get routeTripTitle;

  /// No description provided for @routeChatTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chat'**
  String get routeChatTitle;

  /// No description provided for @routePaymentSummaryTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pagamento'**
  String get routePaymentSummaryTitle;

  /// No description provided for @routeTripRatingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Avaliar viagem'**
  String get routeTripRatingTitle;

  /// No description provided for @routeOnboardingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bem-vindo'**
  String get routeOnboardingTitle;

  /// No description provided for @routeNotFoundTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não encontrado'**
  String get routeNotFoundTitle;

  /// No description provided for @routeNotFoundMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A página solicitada não foi encontrada.'**
  String get routeNotFoundMessage;

  /// No description provided for @chatMissingTripMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O chat não está disponível sem uma viagem ativa.'**
  String get chatMissingTripMessage;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bem-vindo ao Local Transport'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veja motoristas e viagens próximos no mapa após iniciar sessão.'**
  String get onboardingWelcomeMessage;

  /// No description provided for @onboardingStartAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Começar'**
  String get onboardingStartAction;

  /// No description provided for @onboardingBackAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Voltar'**
  String get onboardingBackAction;

  /// No description provided for @backAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Voltar'**
  String get backAction;

  /// No description provided for @onboardingLocationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A localização ajuda'**
  String get onboardingLocationTitle;

  /// No description provided for @onboardingLocationMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A sua localização permite mostrar motoristas próximos e melhorar a precisão das recolhas.'**
  String get onboardingLocationMessage;

  /// No description provided for @onboardingLocationAllowAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permitir localização'**
  String get onboardingLocationAllowAction;

  /// No description provided for @onboardingLocationSkipAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agora não'**
  String get onboardingLocationSkipAction;

  /// No description provided for @loginTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar sessão'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza as suas credenciais de trabalho para aceder ao Local Transport.'**
  String get loginSubtitle;

  /// No description provided for @authFailureTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível iniciar sessão'**
  String get authFailureTitle;

  /// No description provided for @dismissAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fechar'**
  String get dismissAction;

  /// No description provided for @skipAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ignorar'**
  String get skipAction;

  /// No description provided for @cancelAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get cancelAction;

  /// No description provided for @accountAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta'**
  String get accountAction;

  /// No description provided for @accountSheetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A sua conta'**
  String get accountSheetTitle;

  /// No description provided for @accountSheetSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gerir sessão e preferências'**
  String get accountSheetSubtitle;

  /// No description provided for @accountSheetSignedInLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sessão iniciada'**
  String get accountSheetSignedInLabel;

  /// No description provided for @accountSheetPreferencesHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'As preferências ficam disponíveis em breve.'**
  String get accountSheetPreferencesHint;

  /// No description provided for @logoutAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar sessão'**
  String get logoutAction;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar sessão?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tem a certeza de que pretende terminar a sessão?'**
  String get logoutConfirmMessage;

  /// No description provided for @logoutFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível terminar a sessão. Tente novamente.'**
  String get logoutFailedMessage;

  /// No description provided for @emailLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'client@localtransport.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Palavra-passe'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza a sua palavra-passe'**
  String get passwordHint;

  /// No description provided for @loginCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Entrar'**
  String get loginCta;

  /// No description provided for @authMissingCredentials.
  ///
  /// In pt_PT, this message translates to:
  /// **'O email e a palavra-passe são obrigatórios.'**
  String get authMissingCredentials;

  /// No description provided for @authInvalidEmail.
  ///
  /// In pt_PT, this message translates to:
  /// **'O endereço de email não é válido.'**
  String get authInvalidEmail;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In pt_PT, this message translates to:
  /// **'O email ou a palavra-passe estão incorretos.'**
  String get authInvalidCredentials;

  /// No description provided for @authUnsupportedRole.
  ///
  /// In pt_PT, this message translates to:
  /// **'A conta não tem um perfil suportado.'**
  String get authUnsupportedRole;

  /// No description provided for @authGenericError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível iniciar sessão de momento. Tente novamente.'**
  String get authGenericError;

  /// No description provided for @fieldRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Obrigatório'**
  String get fieldRequiredError;

  /// No description provided for @routeAdminHomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Início da administração'**
  String get routeAdminHomeTitle;

  /// No description provided for @clientTabHome.
  ///
  /// In pt_PT, this message translates to:
  /// **'Início'**
  String get clientTabHome;

  /// No description provided for @clientTabReservations.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reservas'**
  String get clientTabReservations;

  /// No description provided for @clientTabTrips.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens'**
  String get clientTabTrips;

  /// No description provided for @clientTabAccount.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta'**
  String get clientTabAccount;

  /// No description provided for @driverTabAvailability.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponibilidade'**
  String get driverTabAvailability;

  /// No description provided for @driverTabTrips.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedidos'**
  String get driverTabTrips;

  /// No description provided for @driverTabHistory.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens'**
  String get driverTabHistory;

  /// No description provided for @driverTabAccount.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta'**
  String get driverTabAccount;

  /// No description provided for @adminTabDashboard.
  ///
  /// In pt_PT, this message translates to:
  /// **'Painel'**
  String get adminTabDashboard;

  /// No description provided for @adminTabUsers.
  ///
  /// In pt_PT, this message translates to:
  /// **'Utilizadores'**
  String get adminTabUsers;

  /// No description provided for @adminTabFleet.
  ///
  /// In pt_PT, this message translates to:
  /// **'Frota'**
  String get adminTabFleet;

  /// No description provided for @adminTabTariffs.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifas'**
  String get adminTabTariffs;

  /// No description provided for @adminTabReports.
  ///
  /// In pt_PT, this message translates to:
  /// **'Relatórios'**
  String get adminTabReports;

  /// No description provided for @adminTabAudit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Auditoria'**
  String get adminTabAudit;

  /// No description provided for @retryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get retryAction;

  /// No description provided for @ctaRequestRide.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir viagem'**
  String get ctaRequestRide;

  /// No description provided for @ctaGoOnline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ficar online'**
  String get ctaGoOnline;

  /// No description provided for @ctaGoOffline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ficar offline'**
  String get ctaGoOffline;

  /// No description provided for @ctaAcceptTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceitar viagem'**
  String get ctaAcceptTrip;

  /// No description provided for @ctaDeclineTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusar'**
  String get ctaDeclineTrip;

  /// No description provided for @ctaSignOut.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar sessão'**
  String get ctaSignOut;

  /// No description provided for @loadingMapTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar mapa'**
  String get loadingMapTitle;

  /// No description provided for @loadingMapMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A preparar o mapa.'**
  String get loadingMapMessage;

  /// No description provided for @errorMapTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mapa indisponível'**
  String get errorMapTitle;

  /// No description provided for @emptyDriversTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas disponíveis'**
  String get emptyDriversTitle;

  /// No description provided for @emptyDriversMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem motoristas próximos de momento.'**
  String get emptyDriversMessage;

  /// No description provided for @clientRideReadyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pronto para pedir'**
  String get clientRideReadyTitle;

  /// No description provided for @clientRideReadyMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Defina recolha e destino para continuar.'**
  String get clientRideReadyMessage;

  /// No description provided for @clientRequestingRideTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A pedir viagem'**
  String get clientRequestingRideTitle;

  /// No description provided for @clientRequestingRideMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A procurar um motorista próximo.'**
  String get clientRequestingRideMessage;

  /// No description provided for @clientDriverAssignedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista atribuído'**
  String get clientDriverAssignedTitle;

  /// No description provided for @clientDriverAssignedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista está a rever o pedido.'**
  String get clientDriverAssignedMessage;

  /// No description provided for @clientDriverAcceptedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista confirmado'**
  String get clientDriverAcceptedTitle;

  /// No description provided for @clientDriverAcceptedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista aceitou a viagem.'**
  String get clientDriverAcceptedMessage;

  /// No description provided for @clientDriverOnTheWayStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista a caminho'**
  String get clientDriverOnTheWayStatus;

  /// No description provided for @clientDriverArrivedStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista chegou à recolha'**
  String get clientDriverArrivedStatus;

  /// No description provided for @clientNotAttendedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista indisponível'**
  String get clientNotAttendedTitle;

  /// No description provided for @clientNotAttendedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista não conseguiu aceitar. Tente novamente.'**
  String get clientNotAttendedMessage;

  /// No description provided for @clientNoShowTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não comparência registada'**
  String get clientNoShowTitle;

  /// No description provided for @clientNoShowMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista marcou uma não comparência.'**
  String get clientNoShowMessage;

  /// No description provided for @clientNoShowFeeMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista marcou uma não comparência. Taxa aplicada: {fee} €.'**
  String clientNoShowFeeMessage(Object fee);

  /// No description provided for @clientRequestFailedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido falhou'**
  String get clientRequestFailedTitle;

  /// No description provided for @clientRequestFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível pedir a viagem agora.'**
  String get clientRequestFailedMessage;

  /// No description provided for @clientCancelTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get clientCancelTripCta;

  /// No description provided for @clientCancelTripConfirmTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem?'**
  String get clientCancelTripConfirmTitle;

  /// No description provided for @clientCancelTripConfirmMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cancelamento termina a viagem imediatamente.'**
  String get clientCancelTripConfirmMessage;

  /// No description provided for @clientCancelTripConfirmCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar cancelamento'**
  String get clientCancelTripConfirmCta;

  /// No description provided for @clientCancelTripFeeHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Poderá ser aplicada uma taxa de cancelamento dependendo do estado atual.'**
  String get clientCancelTripFeeHint;

  /// No description provided for @clientCancelTripFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível cancelar a viagem.'**
  String get clientCancelTripFailedMessage;

  /// No description provided for @clientCancelTripNoFeeMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento sem custos.'**
  String get clientCancelTripNoFeeMessage;

  /// No description provided for @clientCancelTripFeeMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxa de cancelamento aplicada: {amount} €.'**
  String clientCancelTripFeeMessage(Object amount);

  /// No description provided for @clientCancelTripResetCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir nova viagem'**
  String get clientCancelTripResetCta;

  /// No description provided for @clientTripCancelledTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem cancelada'**
  String get clientTripCancelledTitle;

  /// No description provided for @clientTripCancelledMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A viagem foi cancelada.'**
  String get clientTripCancelledMessage;

  /// No description provided for @clientTripCancelledByDriverTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista cancelou'**
  String get clientTripCancelledByDriverTitle;

  /// No description provided for @clientTripCancelledByDriverMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista cancelou a viagem.'**
  String get clientTripCancelledByDriverMessage;

  /// No description provided for @keepTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Manter viagem'**
  String get keepTripCta;

  /// No description provided for @driverCancelTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get driverCancelTripCta;

  /// No description provided for @driverCancelTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get driverCancelTripTitle;

  /// No description provided for @driverCancelTripSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione um motivo para registo.'**
  String get driverCancelTripSubtitle;

  /// No description provided for @driverCancelTripReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get driverCancelTripReasonLabel;

  /// No description provided for @driverCancelTripNoteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nota adicional (opcional)'**
  String get driverCancelTripNoteLabel;

  /// No description provided for @driverCancelTripNoteHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escreva um detalhe, se necessário.'**
  String get driverCancelTripNoteHint;

  /// No description provided for @driverCancelTripConfirmCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar cancelamento'**
  String get driverCancelTripConfirmCta;

  /// No description provided for @driverCancelTripFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível cancelar a viagem.'**
  String get driverCancelTripFailedMessage;

  /// No description provided for @driverNoShowFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível marcar a não comparência.'**
  String get driverNoShowFailedMessage;

  /// No description provided for @driverCancelReasonVehicleIssue.
  ///
  /// In pt_PT, this message translates to:
  /// **'Problema no veículo'**
  String get driverCancelReasonVehicleIssue;

  /// No description provided for @driverCancelReasonUnsafeConditions.
  ///
  /// In pt_PT, this message translates to:
  /// **'Condições inseguras'**
  String get driverCancelReasonUnsafeConditions;

  /// No description provided for @driverCancelReasonDelayedTooLong.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atraso demasiado longo'**
  String get driverCancelReasonDelayedTooLong;

  /// No description provided for @driverCancelReasonOther.
  ///
  /// In pt_PT, this message translates to:
  /// **'Outro motivo'**
  String get driverCancelReasonOther;

  /// No description provided for @requestExtraTimeCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir tempo extra'**
  String get requestExtraTimeCta;

  /// No description provided for @extensionAcceptCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceitar tempo extra'**
  String get extensionAcceptCta;

  /// No description provided for @extensionDeclineCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusar tempo extra'**
  String get extensionDeclineCta;

  /// No description provided for @extensionRequestPendingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de tempo extra enviado.'**
  String get extensionRequestPendingMessage;

  /// No description provided for @extensionRequestAcceptedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo extra aprovado.'**
  String get extensionRequestAcceptedMessage;

  /// No description provided for @extensionRequestDeclinedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo extra recusado.'**
  String get extensionRequestDeclinedMessage;

  /// No description provided for @extensionRequestExpiredMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Janela de tempo extra terminou.'**
  String get extensionRequestExpiredMessage;

  /// No description provided for @clientDebtLimitTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível pedir a viagem'**
  String get clientDebtLimitTitle;

  /// No description provided for @clientDebtLimitMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O seu saldo atingiu o limite de dívida. Recarregue para pedir uma nova viagem.'**
  String get clientDebtLimitMessage;

  /// No description provided for @driverDetailsLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar os detalhes do motorista.'**
  String get driverDetailsLoadingMessage;

  /// No description provided for @driverDetailsFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os detalhes do motorista.'**
  String get driverDetailsFailedMessage;

  /// No description provided for @loadingAvailabilityTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A verificar disponibilidade'**
  String get loadingAvailabilityTitle;

  /// No description provided for @loadingAvailabilityMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter o seu estado atual.'**
  String get loadingAvailabilityMessage;

  /// No description provided for @errorAvailabilityTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponibilidade indisponível'**
  String get errorAvailabilityTitle;

  /// No description provided for @emptyDriverProfileTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Perfil em falta'**
  String get emptyDriverProfileTitle;

  /// No description provided for @emptyDriverProfileMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o seu perfil de motorista.'**
  String get emptyDriverProfileMessage;

  /// No description provided for @driverAvailabilityOnlineMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Está visível para clientes e pode receber viagens.'**
  String get driverAvailabilityOnlineMessage;

  /// No description provided for @driverAvailabilityOfflineMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Está offline e não receberá viagens.'**
  String get driverAvailabilityOfflineMessage;

  /// No description provided for @loadingTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar viagens'**
  String get loadingTripsTitle;

  /// No description provided for @loadingTripsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter atualizações das viagens.'**
  String get loadingTripsMessage;

  /// No description provided for @errorTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens indisponíveis'**
  String get errorTripsTitle;

  /// No description provided for @errorTripsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as viagens.'**
  String get errorTripsMessage;

  /// No description provided for @emptyIncomingTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem pedidos'**
  String get emptyIncomingTripsTitle;

  /// No description provided for @emptyIncomingTripsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mantenha-se online para receber novos pedidos.'**
  String get emptyIncomingTripsMessage;

  /// No description provided for @driverIncomingTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedidos recebidos'**
  String get driverIncomingTripsTitle;

  /// No description provided for @driverTripRequestTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Novo pedido de viagem'**
  String get driverTripRequestTitle;

  /// No description provided for @driverTripRequestRoute.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha {pickupLat}, {pickupLng} → Destino {dropoffLat}, {dropoffLng}'**
  String driverTripRequestRoute(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  );

  /// No description provided for @driverNavigateToPickupTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Navegar para a recolha'**
  String get driverNavigateToPickupTitle;

  /// No description provided for @driverMarkEnRouteCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'A caminho da recolha'**
  String get driverMarkEnRouteCta;

  /// No description provided for @driverMarkArrivedCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cheguei à recolha'**
  String get driverMarkArrivedCta;

  /// No description provided for @driverMarkNoShowCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Marcar não comparência'**
  String get driverMarkNoShowCta;

  /// No description provided for @driverStartTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar viagem'**
  String get driverStartTripCta;

  /// No description provided for @driverArriveDestinationCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegar ao destino'**
  String get driverArriveDestinationCta;

  /// No description provided for @driverStartExtensionWindowCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar janela de extensão'**
  String get driverStartExtensionWindowCta;

  /// No description provided for @driverFinalizeTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Finalizar viagem'**
  String get driverFinalizeTripCta;

  /// No description provided for @loadingReservationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar reservas'**
  String get loadingReservationsTitle;

  /// No description provided for @loadingReservationsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter as suas reservas.'**
  String get loadingReservationsMessage;

  /// No description provided for @errorReservationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reservas indisponíveis'**
  String get errorReservationsTitle;

  /// No description provided for @errorReservationsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as reservas.'**
  String get errorReservationsMessage;

  /// No description provided for @emptyReservationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem reservas'**
  String get emptyReservationsTitle;

  /// No description provided for @emptyReservationsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem reservas futuras.'**
  String get emptyReservationsMessage;

  /// No description provided for @createReservationCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Criar reserva'**
  String get createReservationCta;

  /// No description provided for @createReservationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nova reserva'**
  String get createReservationTitle;

  /// No description provided for @createReservationSubmitCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar reserva'**
  String get createReservationSubmitCta;

  /// No description provided for @createReservationErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível criar a reserva'**
  String get createReservationErrorTitle;

  /// No description provided for @reservationDateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data da reserva'**
  String get reservationDateLabel;

  /// No description provided for @reservationDatePlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione uma data.'**
  String get reservationDatePlaceholder;

  /// No description provided for @reservationDateRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione uma data.'**
  String get reservationDateRequiredError;

  /// No description provided for @reservationTimeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora da reserva'**
  String get reservationTimeLabel;

  /// No description provided for @reservationTimePlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione uma hora.'**
  String get reservationTimePlaceholder;

  /// No description provided for @reservationTimeRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione uma hora.'**
  String get reservationTimeRequiredError;

  /// No description provided for @selectDateCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolher data'**
  String get selectDateCta;

  /// No description provided for @selectTimeCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolher hora'**
  String get selectTimeCta;

  /// No description provided for @reservationPickupSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local de recolha'**
  String get reservationPickupSectionTitle;

  /// No description provided for @reservationPickupLatitudeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Latitude da recolha'**
  String get reservationPickupLatitudeLabel;

  /// No description provided for @reservationPickupLongitudeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Longitude da recolha'**
  String get reservationPickupLongitudeLabel;

  /// No description provided for @reservationDestinationSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get reservationDestinationSectionTitle;

  /// No description provided for @reservationDestinationLatitudeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Latitude do destino'**
  String get reservationDestinationLatitudeLabel;

  /// No description provided for @reservationDestinationLongitudeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Longitude do destino'**
  String get reservationDestinationLongitudeLabel;

  /// No description provided for @reservationPastTimeError.
  ///
  /// In pt_PT, this message translates to:
  /// **'A hora selecionada já passou. Escolha outro horário.'**
  String get reservationPastTimeError;

  /// No description provided for @reservationDriverUnavailableError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não há motoristas disponíveis para esse horário.'**
  String get reservationDriverUnavailableError;

  /// No description provided for @reservationVehicleUnavailableError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não há veículos disponíveis para esse horário.'**
  String get reservationVehicleUnavailableError;

  /// No description provided for @reservationCoordinateInvalidError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza uma coordenada válida.'**
  String get reservationCoordinateInvalidError;

  /// No description provided for @genericErrorMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ocorreu um erro inesperado. Tente novamente.'**
  String get genericErrorMessage;

  /// No description provided for @reservationStatusScheduled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado: agendada'**
  String get reservationStatusScheduled;

  /// No description provided for @reservationStatusDispatched.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado: em despacho'**
  String get reservationStatusDispatched;

  /// No description provided for @reservationStatusCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado: concluída'**
  String get reservationStatusCompleted;

  /// No description provided for @reservationStatusFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado: não atendida'**
  String get reservationStatusFailed;

  /// No description provided for @reservationFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atribuir um motorista a tempo.'**
  String get reservationFailedMessage;

  /// No description provided for @reservationScheduledLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agendada para {date} às {time}'**
  String reservationScheduledLabel(Object date, Object time);

  /// No description provided for @reservationRouteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha {pickupLat}, {pickupLng} → Destino {dropoffLat}, {dropoffLng}'**
  String reservationRouteLabel(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  );

  /// No description provided for @emptyTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagens'**
  String get emptyTripsTitle;

  /// No description provided for @emptyTripsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O histórico de viagens será apresentado aqui.'**
  String get emptyTripsMessage;

  /// No description provided for @tripStatusAssigned.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista atribuído'**
  String get tripStatusAssigned;

  /// No description provided for @tripStatusArriving.
  ///
  /// In pt_PT, this message translates to:
  /// **'A caminho'**
  String get tripStatusArriving;

  /// No description provided for @tripStatusCancelledClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelada pelo cliente'**
  String get tripStatusCancelledClient;

  /// No description provided for @tripStatusCancelledDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelada pelo motorista'**
  String get tripStatusCancelledDriver;

  /// No description provided for @tripStatusNoShow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente ausente'**
  String get tripStatusNoShow;

  /// No description provided for @tripStatusFinalized.
  ///
  /// In pt_PT, this message translates to:
  /// **'Finalizada'**
  String get tripStatusFinalized;

  /// No description provided for @tripStatusCharged.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cobrança concluída'**
  String get tripStatusCharged;

  /// No description provided for @tripStatusDeclined.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusada'**
  String get tripStatusDeclined;

  /// No description provided for @tripDateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data {date}'**
  String tripDateLabel(Object date);

  /// No description provided for @accountTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta'**
  String get accountTitle;

  /// No description provided for @loadingAccountTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar conta'**
  String get loadingAccountTitle;

  /// No description provided for @loadingAccountMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter o seu perfil.'**
  String get loadingAccountMessage;

  /// No description provided for @errorAccountTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta indisponível'**
  String get errorAccountTitle;

  /// No description provided for @errorAccountMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a conta.'**
  String get errorAccountMessage;

  /// No description provided for @emptyAccountTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta em falta'**
  String get emptyAccountTitle;

  /// No description provided for @emptyAccountMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível encontrar os seus dados.'**
  String get emptyAccountMessage;

  /// No description provided for @accountBalanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo {amount} €'**
  String accountBalanceLabel(Object amount);

  /// No description provided for @driverProfileTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Perfil de motorista'**
  String get driverProfileTitle;

  /// No description provided for @driverProfileStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado: {status}'**
  String driverProfileStatus(Object status);

  /// No description provided for @driverProfileVehicle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo {id}'**
  String driverProfileVehicle(Object id);

  /// No description provided for @driverStatusBusy.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ocupado'**
  String get driverStatusBusy;

  /// No description provided for @loadingDashboardTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar painel'**
  String get loadingDashboardTitle;

  /// No description provided for @loadingDashboardMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter os indicadores.'**
  String get loadingDashboardMessage;

  /// No description provided for @errorDashboardTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Painel indisponível'**
  String get errorDashboardTitle;

  /// No description provided for @errorDashboardMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os indicadores.'**
  String get errorDashboardMessage;

  /// No description provided for @emptyDashboardTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem atividade'**
  String get emptyDashboardTitle;

  /// No description provided for @emptyDashboardMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os indicadores surgirão quando houver viagens.'**
  String get emptyDashboardMessage;

  /// No description provided for @dashboardRidesTodayLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens hoje: {count}'**
  String dashboardRidesTodayLabel(Object count);

  /// No description provided for @dashboardActiveDriversLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motoristas ativos: {count}'**
  String dashboardActiveDriversLabel(Object count);

  /// No description provided for @dashboardRevenueLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Receita hoje: {amount} €'**
  String dashboardRevenueLabel(Object amount);

  /// No description provided for @loadingUsersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar utilizadores'**
  String get loadingUsersTitle;

  /// No description provided for @loadingUsersMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter a lista de utilizadores.'**
  String get loadingUsersMessage;

  /// No description provided for @errorUsersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Utilizadores indisponíveis'**
  String get errorUsersTitle;

  /// No description provided for @errorUsersMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os utilizadores.'**
  String get errorUsersMessage;

  /// No description provided for @emptyUsersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem utilizadores'**
  String get emptyUsersTitle;

  /// No description provided for @emptyUsersMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem utilizadores para mostrar.'**
  String get emptyUsersMessage;

  /// No description provided for @adminUserDetailsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhes do utilizador'**
  String get adminUserDetailsTitle;

  /// No description provided for @adminUserBalanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo {amount}'**
  String adminUserBalanceLabel(Object amount);

  /// No description provided for @adminUserDebtLimitLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de dívida {amount}'**
  String adminUserDebtLimitLabel(Object amount);

  /// No description provided for @adminUserAvailabilityLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponibilidade {status}'**
  String adminUserAvailabilityLabel(Object status);

  /// No description provided for @adminUserAvailabilityOnline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Online'**
  String get adminUserAvailabilityOnline;

  /// No description provided for @adminUserAvailabilityOffline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Offline'**
  String get adminUserAvailabilityOffline;

  /// No description provided for @adminUserAvailabilityBusy.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ocupado'**
  String get adminUserAvailabilityBusy;

  /// No description provided for @adminUserAvailabilityUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indisponível'**
  String get adminUserAvailabilityUnknown;

  /// No description provided for @adminAdjustBalanceTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajustar saldo'**
  String get adminAdjustBalanceTitle;

  /// No description provided for @adminAdjustBalanceSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplique um ajuste positivo ou negativo com uma justificação.'**
  String get adminAdjustBalanceSubtitle;

  /// No description provided for @adminBalanceDeltaLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Montante do ajuste'**
  String get adminBalanceDeltaLabel;

  /// No description provided for @adminBalanceDeltaHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'ex.: -5,00'**
  String get adminBalanceDeltaHint;

  /// No description provided for @adminBalanceDeltaHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Use valores negativos para reduzir o saldo.'**
  String get adminBalanceDeltaHelper;

  /// No description provided for @adminBalanceReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get adminBalanceReasonLabel;

  /// No description provided for @adminBalanceReasonHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'ex.: Correção manual'**
  String get adminBalanceReasonHint;

  /// No description provided for @adminBalanceApplyCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplicar ajuste'**
  String get adminBalanceApplyCta;

  /// No description provided for @adminBalanceUpdateSuccessMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo atualizado.'**
  String get adminBalanceUpdateSuccessMessage;

  /// No description provided for @adminBalanceUpdateFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar o saldo.'**
  String get adminBalanceUpdateFailedMessage;

  /// No description provided for @adminBalanceDeltaInvalidMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza um valor válido.'**
  String get adminBalanceDeltaInvalidMessage;

  /// No description provided for @adminBalanceReasonRequiredMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motivo é obrigatório.'**
  String get adminBalanceReasonRequiredMessage;

  /// No description provided for @roleClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get roleClientLabel;

  /// No description provided for @roleDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get roleDriverLabel;

  /// No description provided for @roleAdminLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Admin'**
  String get roleAdminLabel;

  /// No description provided for @loadingFleetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar frota'**
  String get loadingFleetTitle;

  /// No description provided for @loadingFleetMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter veículos.'**
  String get loadingFleetMessage;

  /// No description provided for @errorFleetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Frota indisponível'**
  String get errorFleetTitle;

  /// No description provided for @errorFleetMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a frota.'**
  String get errorFleetMessage;

  /// No description provided for @emptyFleetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem veículos'**
  String get emptyFleetTitle;

  /// No description provided for @emptyFleetMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem veículos para mostrar.'**
  String get emptyFleetMessage;

  /// No description provided for @fleetVehicleTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo {plate}'**
  String fleetVehicleTitle(Object plate);

  /// No description provided for @fleetVehicleDetails.
  ///
  /// In pt_PT, this message translates to:
  /// **'{make} {model} · {color} · {capacity} lugares'**
  String fleetVehicleDetails(
    Object make,
    Object model,
    Object color,
    Object capacity,
  );

  /// No description provided for @adminFleetAssignedDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista {name}'**
  String adminFleetAssignedDriverLabel(Object name);

  /// No description provided for @adminFleetAvailabilityLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponibilidade {status}'**
  String adminFleetAvailabilityLabel(Object status);

  /// No description provided for @adminFleetDriverUnassignedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motorista atribuído'**
  String get adminFleetDriverUnassignedLabel;

  /// No description provided for @adminFleetAssignDriverCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuir motorista'**
  String get adminFleetAssignDriverCta;

  /// No description provided for @adminFleetAssignDriverTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuir motorista'**
  String get adminFleetAssignDriverTitle;

  /// No description provided for @adminFleetAssignDriverSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha um motorista para este veículo.'**
  String get adminFleetAssignDriverSubtitle;

  /// No description provided for @adminFleetAssignDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get adminFleetAssignDriverLabel;

  /// No description provided for @adminFleetAssignDriverUnassigned.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem atribuição'**
  String get adminFleetAssignDriverUnassigned;

  /// No description provided for @adminFleetAssignDriverOption.
  ///
  /// In pt_PT, this message translates to:
  /// **'{name} · {status}'**
  String adminFleetAssignDriverOption(Object name, Object status);

  /// No description provided for @adminFleetAssignDriverConfirmCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar atribuição'**
  String get adminFleetAssignDriverConfirmCta;

  /// No description provided for @adminFleetAssignDriverSuccessMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuição atualizada.'**
  String get adminFleetAssignDriverSuccessMessage;

  /// No description provided for @adminFleetAssignDriverFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a atribuição.'**
  String get adminFleetAssignDriverFailedMessage;

  /// No description provided for @adminFleetAssignDriverBlockedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista está numa viagem ativa.'**
  String get adminFleetAssignDriverBlockedMessage;

  /// No description provided for @loadingTariffsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar tarifas'**
  String get loadingTariffsTitle;

  /// No description provided for @loadingTariffsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter configuração de preços.'**
  String get loadingTariffsMessage;

  /// No description provided for @errorTariffsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifas indisponíveis'**
  String get errorTariffsTitle;

  /// No description provided for @errorTariffsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as tarifas.'**
  String get errorTariffsMessage;

  /// No description provided for @emptyTariffsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem tarifas'**
  String get emptyTariffsTitle;

  /// No description provided for @emptyTariffsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existe configuração tarifária para mostrar.'**
  String get emptyTariffsMessage;

  /// No description provided for @adminTariffSaveSuccessMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração tarifária atualizada.'**
  String get adminTariffSaveSuccessMessage;

  /// No description provided for @adminTariffSaveFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a configuração tarifária.'**
  String get adminTariffSaveFailedMessage;

  /// No description provided for @adminTariffInvalidMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Verifique os valores e tente novamente.'**
  String get adminTariffInvalidMessage;

  /// No description provided for @adminTariffCurrencyHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'ex.: 3,50'**
  String get adminTariffCurrencyHint;

  /// No description provided for @adminTariffMinutesHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'ex.: 5'**
  String get adminTariffMinutesHint;

  /// No description provided for @adminTariffMultiplierHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'ex.: 1,25'**
  String get adminTariffMultiplierHint;

  /// No description provided for @adminTariffBaseFareFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa base (€)'**
  String get adminTariffBaseFareFieldLabel;

  /// No description provided for @adminTariffPerKmFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por km (€)'**
  String get adminTariffPerKmFieldLabel;

  /// No description provided for @adminTariffPerMinuteFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por minuto (€)'**
  String get adminTariffPerMinuteFieldLabel;

  /// No description provided for @adminTariffWaitingPerMinuteFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Espera por minuto (€)'**
  String get adminTariffWaitingPerMinuteFieldLabel;

  /// No description provided for @adminTariffPenaltyFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Penalização (€)'**
  String get adminTariffPenaltyFieldLabel;

  /// No description provided for @adminTariffMinimumFareFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa mínima (€)'**
  String get adminTariffMinimumFareFieldLabel;

  /// No description provided for @adminTariffCancelBeforeFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento antes da chegada (€)'**
  String get adminTariffCancelBeforeFieldLabel;

  /// No description provided for @adminTariffCancelAfterFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento após a chegada (€)'**
  String get adminTariffCancelAfterFieldLabel;

  /// No description provided for @adminTariffNoShowThresholdFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de não comparência (minutos)'**
  String get adminTariffNoShowThresholdFieldLabel;

  /// No description provided for @adminTariffNoShowFeeFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxa de não comparência (€)'**
  String get adminTariffNoShowFeeFieldLabel;

  /// No description provided for @adminTariffSaveConfigCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar configuração tarifária'**
  String get adminTariffSaveConfigCta;

  /// No description provided for @adminTariffHolidayMultiplierFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicador de feriado'**
  String get adminTariffHolidayMultiplierFieldLabel;

  /// No description provided for @adminTariffTimeBandMultiplierFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicador de faixa horária'**
  String get adminTariffTimeBandMultiplierFieldLabel;

  /// No description provided for @adminTariffWeekdayMultiplierFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicador de dia útil'**
  String get adminTariffWeekdayMultiplierFieldLabel;

  /// No description provided for @adminTariffSaveMultipliersCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar multiplicadores'**
  String get adminTariffSaveMultipliersCta;

  /// No description provided for @tariffConfigTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração tarifária'**
  String get tariffConfigTitle;

  /// No description provided for @tariffBaseFareLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa base {amount} €'**
  String tariffBaseFareLabel(Object amount);

  /// No description provided for @tariffPerKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por km {amount} €'**
  String tariffPerKmLabel(Object amount);

  /// No description provided for @tariffPerMinuteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por minuto {amount} €'**
  String tariffPerMinuteLabel(Object amount);

  /// No description provided for @tariffWaitingPerMinuteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Espera por minuto {amount} €'**
  String tariffWaitingPerMinuteLabel(Object amount);

  /// No description provided for @tariffPenaltyLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Penalização {amount} €'**
  String tariffPenaltyLabel(Object amount);

  /// No description provided for @tariffMinimumFareLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa mínima {amount} €'**
  String tariffMinimumFareLabel(Object amount);

  /// No description provided for @tariffNoShowThresholdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de não comparência {value}'**
  String tariffNoShowThresholdLabel(Object value);

  /// No description provided for @tariffNoShowFeeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxa de não comparência {amount} €'**
  String tariffNoShowFeeLabel(Object amount);

  /// No description provided for @tariffMultipliersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicadores'**
  String get tariffMultipliersTitle;

  /// No description provided for @tariffHolidayMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Feriado {multiplier}×'**
  String tariffHolidayMultiplierLabel(Object multiplier);

  /// No description provided for @tariffTimeBandMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faixa horária {multiplier}×'**
  String tariffTimeBandMultiplierLabel(Object multiplier);

  /// No description provided for @tariffWeekdayMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dia útil {multiplier}×'**
  String tariffWeekdayMultiplierLabel(Object multiplier);

  /// No description provided for @tariffPeakMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pico {multiplier}×'**
  String tariffPeakMultiplierLabel(Object multiplier);

  /// No description provided for @tariffNightMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Noite {multiplier}×'**
  String tariffNightMultiplierLabel(Object multiplier);

  /// No description provided for @loadingReportsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar relatórios'**
  String get loadingReportsTitle;

  /// No description provided for @loadingReportsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter relatórios de viagens.'**
  String get loadingReportsMessage;

  /// No description provided for @errorReportsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Relatórios indisponíveis'**
  String get errorReportsTitle;

  /// No description provided for @errorReportsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar relatórios.'**
  String get errorReportsMessage;

  /// No description provided for @emptyReportsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem relatórios'**
  String get emptyReportsTitle;

  /// No description provided for @emptyReportsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem viagens no período selecionado.'**
  String get emptyReportsMessage;

  /// No description provided for @adminReportsFiltersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtros'**
  String get adminReportsFiltersTitle;

  /// No description provided for @adminReportsDateRangeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Período'**
  String get adminReportsDateRangeLabel;

  /// No description provided for @adminReportsDateRangeValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{start} - {end}'**
  String adminReportsDateRangeValue(Object start, Object end);

  /// No description provided for @adminReportsDateRangeCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alterar'**
  String get adminReportsDateRangeCta;

  /// No description provided for @adminReportsDateRangePickerTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar período'**
  String get adminReportsDateRangePickerTitle;

  /// No description provided for @adminReportsGroupingLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agrupar por'**
  String get adminReportsGroupingLabel;

  /// No description provided for @adminReportsGroupingClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get adminReportsGroupingClient;

  /// No description provided for @adminReportsGroupingDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get adminReportsGroupingDriver;

  /// No description provided for @adminReportsGroupingVehicle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo'**
  String get adminReportsGroupingVehicle;

  /// No description provided for @adminReportsSummaryTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo'**
  String get adminReportsSummaryTitle;

  /// No description provided for @adminReportsMetricTripsLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens'**
  String get adminReportsMetricTripsLabel;

  /// No description provided for @adminReportsMetricDurationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo total'**
  String get adminReportsMetricDurationLabel;

  /// No description provided for @adminReportsMetricDistanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância'**
  String get adminReportsMetricDistanceLabel;

  /// No description provided for @adminReportsMetricCostLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Custos'**
  String get adminReportsMetricCostLabel;

  /// No description provided for @adminReportsMetricDebtLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dívida'**
  String get adminReportsMetricDebtLabel;

  /// No description provided for @adminReportsExportCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exportar CSV'**
  String get adminReportsExportCta;

  /// No description provided for @adminReportsExportCopiedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'CSV copiado para a área de transferência.'**
  String get adminReportsExportCopiedMessage;

  /// No description provided for @adminReportsTableTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhe'**
  String get adminReportsTableTitle;

  /// No description provided for @adminReportsRowMetrics.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens {trips} • Tempo {duration} • Distância {distance} • Custos {cost} • Dívida {debt}'**
  String adminReportsRowMetrics(
    Object trips,
    Object duration,
    Object distance,
    Object cost,
    Object debt,
  );

  /// No description provided for @adminReportsUnassignedDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista não atribuído'**
  String get adminReportsUnassignedDriverLabel;

  /// No description provided for @adminReportsUnassignedVehicleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo não atribuído'**
  String get adminReportsUnassignedVehicleLabel;

  /// No description provided for @adminReportsUnknownClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente desconhecido'**
  String get adminReportsUnknownClientLabel;

  /// No description provided for @adminReportsUnknownDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista desconhecido'**
  String get adminReportsUnknownDriverLabel;

  /// No description provided for @adminReportsUnknownVehicleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo desconhecido'**
  String get adminReportsUnknownVehicleLabel;

  /// No description provided for @adminReportsCsvSummaryLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo'**
  String get adminReportsCsvSummaryLabel;

  /// No description provided for @reportTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem {id}'**
  String reportTripTitle(Object id);

  /// No description provided for @reportTripDate.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido em {date}'**
  String reportTripDate(Object date);

  /// No description provided for @reportTripFare.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa {amount} €'**
  String reportTripFare(Object amount);

  /// No description provided for @loadingAuditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar auditoria'**
  String get loadingAuditTitle;

  /// No description provided for @loadingAuditMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter atividade recente.'**
  String get loadingAuditMessage;

  /// No description provided for @errorAuditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Auditoria indisponível'**
  String get errorAuditTitle;

  /// No description provided for @errorAuditMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a auditoria.'**
  String get errorAuditMessage;

  /// No description provided for @emptyAuditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem registos'**
  String get emptyAuditTitle;

  /// No description provided for @emptyAuditMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem ações registadas.'**
  String get emptyAuditMessage;

  /// No description provided for @adminAuditFiltersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtros'**
  String get adminAuditFiltersTitle;

  /// No description provided for @adminAuditDateRangeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Período'**
  String get adminAuditDateRangeLabel;

  /// No description provided for @adminAuditDateRangeValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{start} - {end}'**
  String adminAuditDateRangeValue(Object start, Object end);

  /// No description provided for @adminAuditDateRangeCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alterar'**
  String get adminAuditDateRangeCta;

  /// No description provided for @adminAuditDateRangePickerTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar período'**
  String get adminAuditDateRangePickerTitle;

  /// No description provided for @adminAuditActionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ação'**
  String get adminAuditActionLabel;

  /// No description provided for @adminAuditActionAll.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todas as ações'**
  String get adminAuditActionAll;

  /// No description provided for @adminAuditActionBalance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajustes de saldo'**
  String get adminAuditActionBalance;

  /// No description provided for @adminAuditActionTariff.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alterações de tarifa'**
  String get adminAuditActionTariff;

  /// No description provided for @adminAuditBalanceAdjustmentTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste de saldo'**
  String get adminAuditBalanceAdjustmentTitle;

  /// No description provided for @adminAuditBalanceAdjustmentDetail.
  ///
  /// In pt_PT, this message translates to:
  /// **'Montante {amount} • Motivo {reason}'**
  String adminAuditBalanceAdjustmentDetail(Object amount, Object reason);

  /// No description provided for @adminAuditTariffUpdateTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualização de tarifa'**
  String get adminAuditTariffUpdateTitle;

  /// No description provided for @adminAuditTariffUpdateDetail.
  ///
  /// In pt_PT, this message translates to:
  /// **'Base {base} • Km {perKm} • Min {perMinute}'**
  String adminAuditTariffUpdateDetail(
    Object base,
    Object perKm,
    Object perMinute,
  );

  /// No description provided for @adminAuditTariffMultiplierUpdateTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicadores de tarifa atualizados'**
  String get adminAuditTariffMultiplierUpdateTitle;

  /// No description provided for @adminAuditTariffMultiplierUpdateDetail.
  ///
  /// In pt_PT, this message translates to:
  /// **'Feriado {holiday}× • Faixa horária {timeBand}× • Dias úteis {weekday}×'**
  String adminAuditTariffMultiplierUpdateDetail(
    Object holiday,
    Object timeBand,
    Object weekday,
  );

  /// No description provided for @auditEntryTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ação {action}'**
  String auditEntryTitle(Object action);

  /// No description provided for @auditEntryMeta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Autor {actor} · Alvo {target}'**
  String auditEntryMeta(Object actor, Object target);

  /// No description provided for @auditEntryTimestamp.
  ///
  /// In pt_PT, this message translates to:
  /// **'{date} às {time}'**
  String auditEntryTimestamp(Object date, Object time);

  /// No description provided for @clientHomeGreeting.
  ///
  /// In pt_PT, this message translates to:
  /// **'Olá, {name}'**
  String clientHomeGreeting(Object name);

  /// No description provided for @clientHomeSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Planeie a sua próxima viagem com conforto.'**
  String get clientHomeSubtitle;

  /// No description provided for @clientHomeServiceArea.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cabo Verde'**
  String get clientHomeServiceArea;

  /// No description provided for @clientHomeSheetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens próximas'**
  String get clientHomeSheetTitle;

  /// No description provided for @clientHomeRequestSheetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir viagem'**
  String get clientHomeRequestSheetTitle;

  /// No description provided for @clientHomeCompactSearchPlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Definir recolha e destino'**
  String get clientHomeCompactSearchPlaceholder;

  /// No description provided for @clientHomeRideOptionsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Opções de viagem'**
  String get clientHomeRideOptionsTitle;

  /// No description provided for @clientHomeRecentDestinationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destinos recentes'**
  String get clientHomeRecentDestinationsTitle;

  /// No description provided for @clientHomeFavoriteLocationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Favoritos'**
  String get clientHomeFavoriteLocationsTitle;

  /// No description provided for @clientHomeFavoriteLocationsEmptyMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem favoritos.'**
  String get clientHomeFavoriteLocationsEmptyMessage;

  /// No description provided for @clientHomeSuggestedDestinationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destinos sugeridos'**
  String get clientHomeSuggestedDestinationsTitle;

  /// No description provided for @clientHomeMatchedLocationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Localizações correspondentes'**
  String get clientHomeMatchedLocationsTitle;

  /// No description provided for @clientHomeMatchedLocationsEmptyMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foram encontradas localizações.'**
  String get clientHomeMatchedLocationsEmptyMessage;

  /// No description provided for @clientHomeMatchedLocationsLoadFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as localizações correspondentes.'**
  String get clientHomeMatchedLocationsLoadFailedMessage;

  /// No description provided for @clientHomeSetDestinationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Defina o seu destino'**
  String get clientHomeSetDestinationTitle;

  /// No description provided for @clientHomeDragMapHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Arraste o mapa para mover o pino'**
  String get clientHomeDragMapHint;

  /// No description provided for @clientHomeRecenterAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Centrar mapa'**
  String get clientHomeRecenterAction;

  /// No description provided for @clientHomeSelectedLocationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local selecionado'**
  String get clientHomeSelectedLocationLabel;

  /// No description provided for @clientHomeSearchDestinationCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar destino'**
  String get clientHomeSearchDestinationCta;

  /// No description provided for @clientHomePlanRideTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Planear a viagem'**
  String get clientHomePlanRideTitle;

  /// No description provided for @dashboardGreeting.
  ///
  /// In pt_PT, this message translates to:
  /// **'Boa tarde, {name}'**
  String dashboardGreeting(Object name);

  /// No description provided for @dashboardGuestName.
  ///
  /// In pt_PT, this message translates to:
  /// **'Convidado'**
  String get dashboardGuestName;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pronto quando estiver.'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardWhereToPlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Para onde?'**
  String get dashboardWhereToPlaceholder;

  /// No description provided for @dashboardQuickActionsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ações rápidas'**
  String get dashboardQuickActionsTitle;

  /// No description provided for @dashboardQuickHomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Casa'**
  String get dashboardQuickHomeTitle;

  /// No description provided for @dashboardQuickHomeSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rua da Liberdade 210'**
  String get dashboardQuickHomeSubtitle;

  /// No description provided for @dashboardQuickWorkTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Trabalho'**
  String get dashboardQuickWorkTitle;

  /// No description provided for @dashboardQuickWorkSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Avenida do Comércio 45'**
  String get dashboardQuickWorkSubtitle;

  /// No description provided for @dashboardQuickSavedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Locais guardados'**
  String get dashboardQuickSavedTitle;

  /// No description provided for @dashboardQuickSavedSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A sua lista de favoritos'**
  String get dashboardQuickSavedSubtitle;

  /// No description provided for @dashboardQuickRecentTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recente'**
  String get dashboardQuickRecentTitle;

  /// No description provided for @dashboardQuickRecentSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Último local visitado'**
  String get dashboardQuickRecentSubtitle;

  /// No description provided for @dashboardRecentDestinationOneTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mercado Central'**
  String get dashboardRecentDestinationOneTitle;

  /// No description provided for @dashboardRecentDestinationOneSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Praça do Município 12'**
  String get dashboardRecentDestinationOneSubtitle;

  /// No description provided for @dashboardRecentDestinationTwoTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estação do Oriente'**
  String get dashboardRecentDestinationTwoTitle;

  /// No description provided for @dashboardRecentDestinationTwoSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Av. Dom João II'**
  String get dashboardRecentDestinationTwoSubtitle;

  /// No description provided for @dashboardRecentDestinationThreeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Parque da Cidade'**
  String get dashboardRecentDestinationThreeTitle;

  /// No description provided for @dashboardRecentDestinationThreeSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rua do Lago 8'**
  String get dashboardRecentDestinationThreeSubtitle;

  /// No description provided for @pickupInputHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Localização atual'**
  String get pickupInputHint;

  /// No description provided for @destinationInputTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Para onde vamos?'**
  String get destinationInputTitle;

  /// No description provided for @destinationInputLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get destinationInputLabel;

  /// No description provided for @destinationInputHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza a morada ou local'**
  String get destinationInputHint;

  /// No description provided for @destinationInputHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pode ajustar o destino no mapa mais tarde.'**
  String get destinationInputHelper;

  /// No description provided for @rideOptionsLoadFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as opções de viagem.'**
  String get rideOptionsLoadFailedMessage;

  /// No description provided for @destinationSuggestionsLoadFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os destinos sugeridos.'**
  String get destinationSuggestionsLoadFailedMessage;

  /// No description provided for @rideOptionBasicLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Básico'**
  String get rideOptionBasicLabel;

  /// No description provided for @rideOptionBasicDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conforto diário'**
  String get rideOptionBasicDescription;

  /// No description provided for @rideOptionPremiumLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Premium'**
  String get rideOptionPremiumLabel;

  /// No description provided for @rideOptionPremiumDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais espaço e silêncio'**
  String get rideOptionPremiumDescription;

  /// No description provided for @rideOptionSharedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Partilhado'**
  String get rideOptionSharedLabel;

  /// No description provided for @rideOptionSharedDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa mais baixa com paragens'**
  String get rideOptionSharedDescription;

  /// No description provided for @rideOptionEtaLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegada em {eta}'**
  String rideOptionEtaLabel(Object eta);

  /// No description provided for @destinationSuggestionHomeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Casa'**
  String get destinationSuggestionHomeLabel;

  /// No description provided for @destinationSuggestionHomeSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Morada guardada'**
  String get destinationSuggestionHomeSubtitle;

  /// No description provided for @destinationSuggestionWorkLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Trabalho'**
  String get destinationSuggestionWorkLabel;

  /// No description provided for @destinationSuggestionWorkSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino frequente'**
  String get destinationSuggestionWorkSubtitle;

  /// No description provided for @destinationSuggestionAirportLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aeroporto'**
  String get destinationSuggestionAirportLabel;

  /// No description provided for @destinationSuggestionAirportSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminal principal'**
  String get destinationSuggestionAirportSubtitle;

  /// No description provided for @destinationSuggestionCityCenterLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Centro da cidade'**
  String get destinationSuggestionCityCenterLabel;

  /// No description provided for @destinationSuggestionCityCenterSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Zona central'**
  String get destinationSuggestionCityCenterSubtitle;

  /// No description provided for @destinationSuggestionTrainStationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estação'**
  String get destinationSuggestionTrainStationLabel;

  /// No description provided for @destinationSuggestionTrainStationSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Plataforma principal'**
  String get destinationSuggestionTrainStationSubtitle;

  /// No description provided for @driverHomeGreeting.
  ///
  /// In pt_PT, this message translates to:
  /// **'Olá, {name}'**
  String driverHomeGreeting(Object name);

  /// No description provided for @driverHomeSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Esteja pronto para aceitar novas viagens.'**
  String get driverHomeSubtitle;

  /// No description provided for @driverAvailabilityTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponibilidade'**
  String get driverAvailabilityTitle;

  /// No description provided for @availableDriversTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motoristas disponíveis'**
  String get availableDriversTitle;

  /// No description provided for @driverAvailabilityLoadFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a disponibilidade dos motoristas.'**
  String get driverAvailabilityLoadFailed;

  /// No description provided for @noDriversAvailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não há motoristas disponíveis de momento.'**
  String get noDriversAvailable;

  /// No description provided for @driverStatusOnline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Online'**
  String get driverStatusOnline;

  /// No description provided for @driverStatusOffline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Offline'**
  String get driverStatusOffline;

  /// No description provided for @mapUnavailableTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mapa indisponível'**
  String get mapUnavailableTitle;

  /// No description provided for @mapDisabledMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O Google Maps está desativado nesta versão.'**
  String get mapDisabledMessage;

  /// No description provided for @mapUnavailableWebMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O Google Maps não está disponível na web.'**
  String get mapUnavailableWebMessage;

  /// No description provided for @mapMissingApiKeyMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A chave da API do Google Maps está em falta.'**
  String get mapMissingApiKeyMessage;

  /// No description provided for @mapPlatformUnavailableMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A integração do Google Maps não está disponível.'**
  String get mapPlatformUnavailableMessage;

  /// No description provided for @mapPlatformErrorMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível verificar a disponibilidade do Google Maps.'**
  String get mapPlatformErrorMessage;

  /// No description provided for @mapUnavailableMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O Google Maps não está disponível.'**
  String get mapUnavailableMessage;

  /// No description provided for @mapDisabledTrackingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O Google Maps está desativado nesta versão. Acompanhe viagens na app móvel.'**
  String get mapDisabledTrackingMessage;

  /// No description provided for @mapDisabledNavigationMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O Google Maps está desativado nesta versão. Use a app móvel para navegação.'**
  String get mapDisabledNavigationMessage;

  /// No description provided for @defaultClientName.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get defaultClientName;

  /// No description provided for @defaultDriverName.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get defaultDriverName;

  /// No description provided for @locationAccessNeededTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acesso à localização necessário'**
  String get locationAccessNeededTitle;

  /// No description provided for @locationAccessNeededMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ative a localização para mostrar a sua posição no mapa.'**
  String get locationAccessNeededMessage;

  /// No description provided for @locationBlockedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Localização bloqueada'**
  String get locationBlockedTitle;

  /// No description provided for @locationBlockedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abra as definições para permitir a localização para o Local Transport.'**
  String get locationBlockedMessage;

  /// No description provided for @locationUnavailableTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Localização indisponível'**
  String get locationUnavailableTitle;

  /// No description provided for @locationPermissionCheckFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível verificar a permissão de localização.'**
  String get locationPermissionCheckFailed;

  /// No description provided for @locationPermissionRequestFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível pedir a permissão de localização.'**
  String get locationPermissionRequestFailed;

  /// No description provided for @locationPermissionOpenSettingsFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível abrir as definições neste momento.'**
  String get locationPermissionOpenSettingsFailed;

  /// No description provided for @allowAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permitir'**
  String get allowAction;

  /// No description provided for @openSettingsAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir definições'**
  String get openSettingsAction;

  /// No description provided for @locationBroadcastNeededMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ative a localização para partilhar a sua posição com os passageiros.'**
  String get locationBroadcastNeededMessage;

  /// No description provided for @locationBlockedSettingsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abra as definições para permitir as permissões de localização.'**
  String get locationBlockedSettingsMessage;

  /// No description provided for @driversUnavailableTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motoristas indisponíveis'**
  String get driversUnavailableTitle;

  /// No description provided for @driversLoadFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar motoristas neste momento.'**
  String get driversLoadFailedMessage;

  /// No description provided for @requestTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir viagem'**
  String get requestTripCta;

  /// No description provided for @selectDriverToContinueHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione um motorista para continuar'**
  String get selectDriverToContinueHelper;

  /// No description provided for @driverSelectedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista selecionado'**
  String get driverSelectedLabel;

  /// No description provided for @continueWithDriverCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Continuar com {driverName}'**
  String continueWithDriverCta(Object driverName);

  /// No description provided for @welcomeDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bem-vindo, {name}'**
  String welcomeDriver(Object name);

  /// No description provided for @driverOnlineStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Está online'**
  String get driverOnlineStatus;

  /// No description provided for @driverOfflineStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Está offline'**
  String get driverOfflineStatus;

  /// No description provided for @driverAvailabilityWatchFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a disponibilidade.'**
  String get driverAvailabilityWatchFailed;

  /// No description provided for @driverAvailabilityUpdateFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a disponibilidade.'**
  String get driverAvailabilityUpdateFailed;

  /// No description provided for @noActiveTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem ativa'**
  String get noActiveTripTitle;

  /// No description provided for @noActiveTripMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Verifique os pedidos pendentes para aceitar a próxima viagem.'**
  String get noActiveTripMessage;

  /// No description provided for @viewIncomingRequestsCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver pedidos pendentes'**
  String get viewIncomingRequestsCta;

  /// No description provided for @currentTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem atual'**
  String get currentTripTitle;

  /// No description provided for @tripClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente: {client}'**
  String tripClientLabel(Object client);

  /// No description provided for @tripPickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha: {location}'**
  String tripPickupLabel(Object location);

  /// No description provided for @tripDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino: {location}'**
  String tripDestinationLabel(Object location);

  /// No description provided for @tripStatusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado'**
  String get tripStatusLabel;

  /// No description provided for @tripFareLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa'**
  String get tripFareLabel;

  /// No description provided for @tripDistanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância'**
  String get tripDistanceLabel;

  /// No description provided for @tripWaitingLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo de espera'**
  String get tripWaitingLabel;

  /// No description provided for @tripDurationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Duração da viagem'**
  String get tripDurationLabel;

  /// No description provided for @tripEtaLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'ETA'**
  String get tripEtaLabel;

  /// No description provided for @paymentSummaryTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo do pagamento'**
  String get paymentSummaryTitle;

  /// No description provided for @paymentSummarySubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Revise o resumo da viagem e confirme o método de pagamento.'**
  String get paymentSummarySubtitle;

  /// No description provided for @paymentSummaryFailedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhes de pagamento indisponíveis'**
  String get paymentSummaryFailedTitle;

  /// No description provided for @paymentDetailsLoadFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os detalhes de pagamento neste momento.'**
  String get paymentDetailsLoadFailedMessage;

  /// No description provided for @paymentMethodUpdateFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar o método de pagamento neste momento.'**
  String get paymentMethodUpdateFailedMessage;

  /// No description provided for @paymentBreakdownTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo da viagem'**
  String get paymentBreakdownTitle;

  /// No description provided for @paymentDistanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância'**
  String get paymentDistanceLabel;

  /// No description provided for @paymentDurationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Duração'**
  String get paymentDurationLabel;

  /// No description provided for @paymentTotalLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa total'**
  String get paymentTotalLabel;

  /// No description provided for @paymentMethodSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Método de pagamento'**
  String get paymentMethodSectionTitle;

  /// No description provided for @paymentMethodCardLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cartão •••• {lastFour}'**
  String paymentMethodCardLabel(Object lastFour);

  /// No description provided for @paymentMethodCashLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dinheiro'**
  String get paymentMethodCashLabel;

  /// No description provided for @paymentMethodWalletLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Carteira'**
  String get paymentMethodWalletLabel;

  /// No description provided for @paymentContinueCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Continuar para avaliação'**
  String get paymentContinueCta;

  /// No description provided for @tripRatingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Avaliar a viagem'**
  String get tripRatingTitle;

  /// No description provided for @tripRatingSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Partilhe feedback para melhorar a experiência.'**
  String get tripRatingSubtitle;

  /// No description provided for @tripRatingPrompt.
  ///
  /// In pt_PT, this message translates to:
  /// **'Como foi a viagem?'**
  String get tripRatingPrompt;

  /// No description provided for @tripRatingFeedbackLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Comentário adicional (opcional)'**
  String get tripRatingFeedbackLabel;

  /// No description provided for @tripRatingFeedbackHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Partilhe o que devemos saber'**
  String get tripRatingFeedbackHint;

  /// No description provided for @tripRatingSubmitCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Enviar avaliação'**
  String get tripRatingSubmitCta;

  /// No description provided for @tripRatingFailedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível enviar a avaliação'**
  String get tripRatingFailedTitle;

  /// No description provided for @tripRatingSubmitFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível enviar a avaliação neste momento.'**
  String get tripRatingSubmitFailedMessage;

  /// No description provided for @priceValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{price}'**
  String priceValue(Object price);

  /// No description provided for @distanceValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{distance} km'**
  String distanceValue(Object distance);

  /// No description provided for @durationMinutesValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{minutes} min'**
  String durationMinutesValue(Object minutes);

  /// No description provided for @openTripDetailsCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir detalhes da viagem'**
  String get openTripDetailsCta;

  /// No description provided for @tripStatusRequested.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido'**
  String get tripStatusRequested;

  /// No description provided for @tripStatusAccepted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceite'**
  String get tripStatusAccepted;

  /// No description provided for @tripStatusArrived.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegado'**
  String get tripStatusArrived;

  /// No description provided for @tripStatusInProgress.
  ///
  /// In pt_PT, this message translates to:
  /// **'Em curso'**
  String get tripStatusInProgress;

  /// No description provided for @tripStatusAtDestination.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegou ao destino'**
  String get tripStatusAtDestination;

  /// No description provided for @tripStatusExtensionWindow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Janela de extensão (1 min)'**
  String get tripStatusExtensionWindow;

  /// No description provided for @tripStatusCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluído'**
  String get tripStatusCompleted;

  /// No description provided for @tripStatusCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelado'**
  String get tripStatusCancelled;

  /// No description provided for @acceptTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceitar viagem'**
  String get acceptTripCta;

  /// No description provided for @markArrivalCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Marcar chegada'**
  String get markArrivalCta;

  /// No description provided for @startTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar viagem'**
  String get startTripCta;

  /// No description provided for @endTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar viagem'**
  String get endTripCta;

  /// No description provided for @tripStatusLabelValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado: {status}'**
  String tripStatusLabelValue(Object status);

  /// No description provided for @tripFareValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa: {price}'**
  String tripFareValue(Object price);

  /// No description provided for @requestTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir viagem'**
  String get requestTripTitle;

  /// No description provided for @pickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha'**
  String get pickupLabel;

  /// No description provided for @destinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get destinationLabel;

  /// No description provided for @locationPending.
  ///
  /// In pt_PT, this message translates to:
  /// **'A aguardar confirmação'**
  String get locationPending;

  /// No description provided for @locationConfirmed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local confirmado'**
  String get locationConfirmed;

  /// No description provided for @tripUpdateFailedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Falha ao atualizar a viagem'**
  String get tripUpdateFailedTitle;

  /// No description provided for @confirmPickupCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar recolha'**
  String get confirmPickupCta;

  /// No description provided for @confirmDestinationCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar destino'**
  String get confirmDestinationCta;

  /// No description provided for @confirmRequestCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar pedido'**
  String get confirmRequestCta;

  /// No description provided for @cancelRequestCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar pedido'**
  String get cancelRequestCta;

  /// No description provided for @cancelRequestConfirmTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar pedido?'**
  String get cancelRequestConfirmTitle;

  /// No description provided for @cancelRequestConfirmMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cancelamento remove o pedido imediatamente.'**
  String get cancelRequestConfirmMessage;

  /// No description provided for @cancelRequestPolicyWindowMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento gratuito durante {duration}.'**
  String cancelRequestPolicyWindowMessage(Object duration);

  /// No description provided for @cancelRequestPolicyUnavailableMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível obter a política de cancelamento de momento.'**
  String get cancelRequestPolicyUnavailableMessage;

  /// No description provided for @cancelRequestKeepCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Manter pedido'**
  String get cancelRequestKeepCta;

  /// No description provided for @cancelRequestConfirmCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar cancelamento'**
  String get cancelRequestConfirmCta;

  /// No description provided for @cancelTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem?'**
  String get cancelTripTitle;

  /// No description provided for @cancelTripMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cancelamento termina a viagem imediatamente.'**
  String get cancelTripMessage;

  /// No description provided for @cancelTripKeepCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Manter viagem'**
  String get cancelTripKeepCta;

  /// No description provided for @cancelTripConfirmCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar cancelamento'**
  String get cancelTripConfirmCta;

  /// No description provided for @cancelTripBeforeArrivalFeeMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxa de cancelamento antes da chegada: {amount}'**
  String cancelTripBeforeArrivalFeeMessage(Object amount);

  /// No description provided for @cancelTripAfterArrivalFeeMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxa de cancelamento após a chegada: {amount}'**
  String cancelTripAfterArrivalFeeMessage(Object amount);

  /// No description provided for @cancelTripNoFeeMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem taxa de cancelamento.'**
  String get cancelTripNoFeeMessage;

  /// No description provided for @cancelTripFeeUnavailableMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível calcular a taxa de cancelamento.'**
  String get cancelTripFeeUnavailableMessage;

  /// No description provided for @contactDriverCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Contactar motorista'**
  String get contactDriverCta;

  /// No description provided for @driverRatingLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Avaliação'**
  String get driverRatingLabel;

  /// No description provided for @driverRatingUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem avaliações'**
  String get driverRatingUnavailable;

  /// No description provided for @reviewConfirmationCardTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista e estimativa'**
  String get reviewConfirmationCardTitle;

  /// No description provided for @valueUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indisponível'**
  String get valueUnavailable;

  /// No description provided for @clearAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limpar'**
  String get clearAction;

  /// No description provided for @estimatedFareTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estimativa da viagem'**
  String get estimatedFareTitle;

  /// No description provided for @selectPickupTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar local de recolha'**
  String get selectPickupTitle;

  /// No description provided for @selectPickupDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Desloque o mapa até ao ponto de recolha e confirme.'**
  String get selectPickupDescription;

  /// No description provided for @selectDestinationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar destino'**
  String get selectDestinationTitle;

  /// No description provided for @selectDestinationDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste o mapa até ao destino e confirme.'**
  String get selectDestinationDescription;

  /// No description provided for @reviewConfirmTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rever e confirmar'**
  String get reviewConfirmTitle;

  /// No description provided for @reviewConfirmDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Verifique a estimativa e confirme o pedido.'**
  String get reviewConfirmDescription;

  /// No description provided for @tripEstimateFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível calcular a estimativa da viagem.'**
  String get tripEstimateFailedMessage;

  /// No description provided for @tripRequestFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível pedir a viagem.'**
  String get tripRequestFailedMessage;

  /// No description provided for @tripWatchFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível acompanhar a viagem.'**
  String get tripWatchFailedMessage;

  /// No description provided for @tripUpdateFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a viagem.'**
  String get tripUpdateFailedMessage;

  /// No description provided for @tripTrackingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhamento da viagem'**
  String get tripTrackingTitle;

  /// No description provided for @tripDataUnavailableMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os dados da viagem ainda não estão disponíveis.'**
  String get tripDataUnavailableMessage;

  /// No description provided for @waitingForTripDetailsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A aguardar detalhes da viagem...'**
  String get waitingForTripDetailsMessage;

  /// No description provided for @etaCountdownLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegada estimada'**
  String get etaCountdownLabel;

  /// No description provided for @etaCountdownValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{minutes}:{seconds}'**
  String etaCountdownValue(Object minutes, Object seconds);

  /// No description provided for @driverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista: {name}'**
  String driverLabel(Object name);

  /// No description provided for @driverNameLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get driverNameLabel;

  /// No description provided for @vehicleInfoLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo'**
  String get vehicleInfoLabel;

  /// No description provided for @vehicleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo: {model} • {plate}'**
  String vehicleLabel(Object model, Object plate);

  /// No description provided for @shareEtaTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'ETA da viagem'**
  String get shareEtaTitle;

  /// No description provided for @shareEtaSubject.
  ///
  /// In pt_PT, this message translates to:
  /// **'ETA da viagem'**
  String get shareEtaSubject;

  /// No description provided for @shareEtaDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista:'**
  String get shareEtaDriverLabel;

  /// No description provided for @shareEtaClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente:'**
  String get shareEtaClientLabel;

  /// No description provided for @shareEtaEtaLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegada estimada:'**
  String get shareEtaEtaLabel;

  /// No description provided for @shareEtaFooterLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Enviado via'**
  String get shareEtaFooterLabel;

  /// No description provided for @chatTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @shareEtaCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Partilhar ETA'**
  String get shareEtaCta;

  /// No description provided for @safetyEmergencyCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Segurança/Emergência'**
  String get safetyEmergencyCta;

  /// No description provided for @openInGoogleMapsCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir no Google Maps'**
  String get openInGoogleMapsCta;

  /// No description provided for @cancelTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get cancelTripCta;

  /// No description provided for @safetySheetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Precisa de ajuda?'**
  String get safetySheetTitle;

  /// No description provided for @safetySheetSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Contacte a emergência ou o apoio para assistência imediata.'**
  String get safetySheetSubtitle;

  /// No description provided for @safetyEmergencyNumber.
  ///
  /// In pt_PT, this message translates to:
  /// **'112'**
  String get safetyEmergencyNumber;

  /// No description provided for @safetySupportNumber.
  ///
  /// In pt_PT, this message translates to:
  /// **'800123456'**
  String get safetySupportNumber;

  /// No description provided for @safetyEmergencyCallCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ligar para a emergência ({number})'**
  String safetyEmergencyCallCta(Object number);

  /// No description provided for @safetySupportCallCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ligar para o apoio ({number})'**
  String safetySupportCallCta(Object number);

  /// No description provided for @activeTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem ativa'**
  String get activeTripTitle;

  /// No description provided for @routeUpdateTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualização de rota'**
  String get routeUpdateTitle;

  /// No description provided for @routeUpdateFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a rota.'**
  String get routeUpdateFailedMessage;

  /// No description provided for @noActiveTripAssignedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não foi atribuída uma viagem ativa.'**
  String get noActiveTripAssignedMessage;

  /// No description provided for @noActiveTripIncomingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Consulte os pedidos pendentes para aceitar uma viagem.'**
  String get noActiveTripIncomingMessage;

  /// No description provided for @driverTripWatchFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a viagem ativa.'**
  String get driverTripWatchFailed;

  /// No description provided for @driverTripUpdateFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a viagem.'**
  String get driverTripUpdateFailed;

  /// No description provided for @incomingRequestsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedidos pendentes'**
  String get incomingRequestsTitle;

  /// No description provided for @incomingRequestsSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Olá {name}, reveja e responda aos pedidos atribuídos.'**
  String incomingRequestsSubtitle(Object name);

  /// No description provided for @requestsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedidos'**
  String get requestsTitle;

  /// No description provided for @requestsUnavailableTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedidos indisponíveis'**
  String get requestsUnavailableTitle;

  /// No description provided for @requestsLoadFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os pedidos de viagem.'**
  String get requestsLoadFailedMessage;

  /// No description provided for @noIncomingRequestsMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não há pedidos pendentes neste momento.'**
  String get noIncomingRequestsMessage;

  /// No description provided for @tripIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem {id}'**
  String tripIdLabel(Object id);

  /// No description provided for @tripIdTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'ID da viagem'**
  String get tripIdTitle;

  /// No description provided for @tripReceiptTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recibo da viagem'**
  String get tripReceiptTitle;

  /// No description provided for @totalFareLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Valor total'**
  String get totalFareLabel;

  /// No description provided for @fareMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicador da tarifa'**
  String get fareMultiplierLabel;

  /// No description provided for @doneCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluir'**
  String get doneCta;

  /// No description provided for @tripRouteSummary.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha {pickup} → {destination}'**
  String tripRouteSummary(Object pickup, Object destination);

  /// No description provided for @tripRouteLabelsSummary.
  ///
  /// In pt_PT, this message translates to:
  /// **'{pickup} → {destination}'**
  String tripRouteLabelsSummary(Object pickup, Object destination);

  /// No description provided for @selectRequestMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione um pedido para ver os detalhes.'**
  String get selectRequestMessage;

  /// No description provided for @tripPreviewTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pré-visualização da viagem'**
  String get tripPreviewTitle;

  /// No description provided for @estimatedFareValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estimativa: {price}'**
  String estimatedFareValue(Object price);

  /// No description provided for @requestUpdateFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar o pedido.'**
  String get requestUpdateFailedMessage;

  /// No description provided for @rejectTripCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rejeitar'**
  String get rejectTripCta;

  /// No description provided for @chatUnavailableTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chat indisponível'**
  String get chatUnavailableTitle;

  /// No description provided for @chatMessageHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escreva uma mensagem ao motorista'**
  String get chatMessageHint;

  /// No description provided for @chatSenderClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get chatSenderClientLabel;

  /// No description provided for @chatSenderDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get chatSenderDriverLabel;

  /// No description provided for @chatSenderAdminLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sistema'**
  String get chatSenderAdminLabel;

  /// No description provided for @sendMessageAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Enviar'**
  String get sendMessageAction;

  /// No description provided for @chatEmptyMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não há mensagens.'**
  String get chatEmptyMessage;

  /// No description provided for @chatWatchFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o chat.'**
  String get chatWatchFailedMessage;

  /// No description provided for @chatSendFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível enviar a mensagem.'**
  String get chatSendFailedMessage;

  /// No description provided for @routePreviewTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pré-visualização do trajeto'**
  String get routePreviewTitle;

  /// No description provided for @routePreviewMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A mostrar um resumo simples do trajeto.'**
  String get routePreviewMessage;

  /// No description provided for @expandAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Expandir'**
  String get expandAction;

  /// No description provided for @collapseAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolher'**
  String get collapseAction;

  /// No description provided for @clientDriversAvailableCount.
  ///
  /// In pt_PT, this message translates to:
  /// **'{count} motoristas próximos'**
  String clientDriversAvailableCount(Object count);

  /// No description provided for @driverIncomingTripsCount.
  ///
  /// In pt_PT, this message translates to:
  /// **'{count} pedidos pendentes'**
  String driverIncomingTripsCount(Object count);

  /// No description provided for @accountDebtLimitLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de dívida {amount} €'**
  String accountDebtLimitLabel(Object amount);

  /// No description provided for @accountSuspendedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta suspensa'**
  String get accountSuspendedLabel;

  /// No description provided for @accountRoleSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Função'**
  String get accountRoleSectionTitle;

  /// No description provided for @accountRoleSectionSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Função atual: {role}'**
  String accountRoleSectionSubtitle(Object role);

  /// No description provided for @accountRoleSwitchCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mudar função'**
  String get accountRoleSwitchCta;

  /// No description provided for @accountRoleSwitchTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mudar função'**
  String get accountRoleSwitchTitle;

  /// No description provided for @accountRoleSwitchMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha a experiência que pretende abrir.'**
  String get accountRoleSwitchMessage;

  /// No description provided for @accountClientSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhes do cliente'**
  String get accountClientSectionTitle;

  /// No description provided for @accountDriverMissingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os detalhes do motorista ainda não estão disponíveis.'**
  String get accountDriverMissingMessage;

  /// No description provided for @accountAdminSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Visão geral de administração'**
  String get accountAdminSectionTitle;

  /// No description provided for @accountAdminSectionMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faça a gestão da frota, utilizadores e relatórios na área de administração.'**
  String get accountAdminSectionMessage;

  /// No description provided for @tripTimelineTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Linha temporal da viagem'**
  String get tripTimelineTitle;

  /// No description provided for @tripTimelineOverviewTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo da viagem'**
  String get tripTimelineOverviewTitle;

  /// No description provided for @tripDateFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data'**
  String get tripDateFieldLabel;

  /// No description provided for @tripTimeFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora'**
  String get tripTimeFieldLabel;

  /// No description provided for @tripRouteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Percurso'**
  String get tripRouteLabel;

  /// No description provided for @tripMapTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mapa do percurso'**
  String get tripMapTitle;

  /// No description provided for @reservationSelectPickupCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar recolha'**
  String get reservationSelectPickupCta;

  /// No description provided for @reservationSelectDestinationCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar destino'**
  String get reservationSelectDestinationCta;

  /// No description provided for @reservationLocationPlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar localização'**
  String get reservationLocationPlaceholder;

  /// No description provided for @editPickupAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar recolha'**
  String get editPickupAction;

  /// No description provided for @editDestinationAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar destino'**
  String get editDestinationAction;

  /// No description provided for @editReservationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar reserva'**
  String get editReservationTitle;

  /// No description provided for @updateReservationSubmitCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar alterações'**
  String get updateReservationSubmitCta;

  /// No description provided for @editReservationCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar reserva'**
  String get editReservationCta;

  /// No description provided for @updateReservationErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a reserva'**
  String get updateReservationErrorTitle;

  /// No description provided for @tripPreviewEstimatedFareLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa estimada'**
  String get tripPreviewEstimatedFareLabel;

  /// No description provided for @tripPreviewEstimatedEtaLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'ETA para recolha'**
  String get tripPreviewEstimatedEtaLabel;

  /// No description provided for @tripPreviewDriversAvailableLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motoristas disponíveis'**
  String get tripPreviewDriversAvailableLabel;

  /// No description provided for @tripPreviewCancellationPolicyLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Política de cancelamento'**
  String get tripPreviewCancellationPolicyLabel;

  /// No description provided for @tripPreviewCancellationPolicySummary.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento gratuito até {minutes} minutos'**
  String tripPreviewCancellationPolicySummary(Object minutes);

  /// No description provided for @tripPreviewCancellationPolicyDetails.
  ///
  /// In pt_PT, this message translates to:
  /// **'Após a janela de cancelamento gratuito, aplicam-se taxas de cancelamento padrão.'**
  String get tripPreviewCancellationPolicyDetails;

  /// No description provided for @tripPreviewMockDataDisclaimer.
  ///
  /// In pt_PT, this message translates to:
  /// **'As estimativas são calculadas com base nos dados atuais e podem variar após a confirmação do pedido.'**
  String get tripPreviewMockDataDisclaimer;

  /// No description provided for @tripPreviewLearnMoreCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saber mais'**
  String get tripPreviewLearnMoreCta;

  /// No description provided for @estimatingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Calculando estimativa...'**
  String get estimatingMessage;

  /// No description provided for @unavailableMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indisponível'**
  String get unavailableMessage;

  /// No description provided for @offlineModeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Modo offline'**
  String get offlineModeTitle;

  /// No description provided for @offlineSearchCachedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mostrando localizações pesquisadas recentemente. Ligue-se para procurar novas localizações.'**
  String get offlineSearchCachedMessage;

  /// No description provided for @offlineEstimatesMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'As estimativas não estão disponíveis offline. Ligue-se para ver preços.'**
  String get offlineEstimatesMessage;

  /// No description provided for @offlineRecoveryTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sincronização em progresso'**
  String get offlineRecoveryTitle;

  /// No description provided for @offlineRecoveryMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sincronizando dados da sua localização...'**
  String get offlineRecoveryMessage;

  /// No description provided for @useCurrentLocationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Usar localização atual'**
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
