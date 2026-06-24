import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('es'),
    Locale('pt'),
    Locale('pt', 'PT'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local Transport'**
  String get appTitle;

  /// No description provided for @appShellTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local Transport'**
  String get appShellTitle;

  /// No description provided for @appShellSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'O seu centro de mobilidade, simples e previsível.'**
  String get appShellSubtitle;

  /// No description provided for @appShellPrimaryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir resumo'**
  String get appShellPrimaryAction;

  /// No description provided for @appShellSecondaryText.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sempre que precisar, use o resumo para seguir a próxima viagem.'**
  String get appShellSecondaryText;

  /// No description provided for @welcomeSheetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bem-vindo à Local Transport'**
  String get welcomeSheetTitle;

  /// No description provided for @welcomeSheetDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Planeie viagens com confiança e acompanhe tudo num só lugar.'**
  String get welcomeSheetDescription;

  /// No description provided for @welcomeSheetPrimaryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Continuar'**
  String get welcomeSheetPrimaryAction;

  /// No description provided for @authLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A preparar a sua área...'**
  String get authLoadingMessage;

  /// No description provided for @authErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível continuar.'**
  String get authErrorTitle;

  /// No description provided for @authErrorDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Verifique a ligação e tente novamente para carregar o perfil.'**
  String get authErrorDescription;

  /// No description provided for @authErrorRetry.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get authErrorRetry;

  /// No description provided for @profileMissingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Perfil em falta'**
  String get profileMissingTitle;

  /// No description provided for @profileMissingDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não encontrámos o seu perfil. Sem ele não é possível continuar.'**
  String get profileMissingDescription;

  /// No description provided for @profileMissingStepOne.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirme com o suporte que o seu perfil foi criado.'**
  String get profileMissingStepOne;

  /// No description provided for @profileMissingStepTwo.
  ///
  /// In pt_PT, this message translates to:
  /// **'Se acabou de criar a conta, aguarde alguns minutos e volte a tentar.'**
  String get profileMissingStepTwo;

  /// No description provided for @profileMissingStepThree.
  ///
  /// In pt_PT, this message translates to:
  /// **'Se o problema persistir, termine sessão e entre novamente.'**
  String get profileMissingStepThree;

  /// No description provided for @profileMissingPrimaryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar sessão'**
  String get profileMissingPrimaryAction;

  /// No description provided for @profileMissingSecondaryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get profileMissingSecondaryAction;

  /// No description provided for @clientHomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Área do cliente'**
  String get clientHomeTitle;

  /// No description provided for @clientHomeHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bem-vindo de volta.'**
  String get clientHomeHeadline;

  /// No description provided for @clientHomeBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aqui encontrará a sua viagem atual, o saldo e os atalhos principais.'**
  String get clientHomeBody;

  /// No description provided for @clientDashboardGreeting.
  ///
  /// In pt_PT, this message translates to:
  /// **'Olá, {clientName}.'**
  String clientDashboardGreeting(Object clientName);

  /// No description provided for @clientDashboardGreetingFallbackName.
  ///
  /// In pt_PT, this message translates to:
  /// **'cliente'**
  String get clientDashboardGreetingFallbackName;

  /// No description provided for @clientDashboardBalanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo atual'**
  String get clientDashboardBalanceLabel;

  /// No description provided for @clientDashboardBalanceLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar saldo...'**
  String get clientDashboardBalanceLoading;

  /// No description provided for @clientDashboardBalanceEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem saldo registado.'**
  String get clientDashboardBalanceEmpty;

  /// No description provided for @clientDashboardBalanceError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o saldo.'**
  String get clientDashboardBalanceError;

  /// No description provided for @clientDashboardBalanceRetry.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get clientDashboardBalanceRetry;

  /// No description provided for @clientDashboardPrimaryCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Para onde?'**
  String get clientDashboardPrimaryCta;

  /// No description provided for @clientDashboardTripsCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Minhas viagens'**
  String get clientDashboardTripsCta;

  /// No description provided for @clientDashboardScheduleTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reservar viagem'**
  String get clientDashboardScheduleTitle;

  /// No description provided for @clientDashboardDebtWarningTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de dívida atingido'**
  String get clientDashboardDebtWarningTitle;

  /// No description provided for @clientDashboardDebtWarningDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Regularize o saldo para pedir uma nova viagem.'**
  String get clientDashboardDebtWarningDescription;

  /// No description provided for @clientDashboardCurrentTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem atual'**
  String get clientDashboardCurrentTripTitle;

  /// No description provided for @clientDashboardCurrentTripEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem em curso.'**
  String get clientDashboardCurrentTripEmpty;

  /// No description provided for @clientDashboardCurrentTripPickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha'**
  String get clientDashboardCurrentTripPickupLabel;

  /// No description provided for @clientDashboardCurrentTripDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get clientDashboardCurrentTripDestinationLabel;

  /// No description provided for @clientDashboardCurrentTripStatusRequested.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido criado'**
  String get clientDashboardCurrentTripStatusRequested;

  /// No description provided for @clientDashboardCurrentTripStatusDriverAssigned.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista atribuído'**
  String get clientDashboardCurrentTripStatusDriverAssigned;

  /// No description provided for @clientDashboardCurrentTripStatusDriverAccepted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista aceitou'**
  String get clientDashboardCurrentTripStatusDriverAccepted;

  /// No description provided for @clientDashboardCurrentTripStatusDriverDeclined.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista recusou'**
  String get clientDashboardCurrentTripStatusDriverDeclined;

  /// No description provided for @clientDashboardCurrentTripStatusDriverEnRoute.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista a caminho'**
  String get clientDashboardCurrentTripStatusDriverEnRoute;

  /// No description provided for @clientDashboardCurrentTripStatusDriverArrived.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista chegou'**
  String get clientDashboardCurrentTripStatusDriverArrived;

  /// No description provided for @clientDashboardCurrentTripStatusInTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem em curso'**
  String get clientDashboardCurrentTripStatusInTrip;

  /// No description provided for @clientDashboardCurrentTripStatusArrivedDestination.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegaste ao destino'**
  String get clientDashboardCurrentTripStatusArrivedDestination;

  /// No description provided for @clientDashboardCurrentTripStatusExtensionWindow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Janela de extensão ativa'**
  String get clientDashboardCurrentTripStatusExtensionWindow;

  /// No description provided for @clientDashboardCurrentTripStatusCancelledByClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelado pelo cliente'**
  String get clientDashboardCurrentTripStatusCancelledByClient;

  /// No description provided for @clientDashboardCurrentTripStatusCancelledByDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelado pelo motorista'**
  String get clientDashboardCurrentTripStatusCancelledByDriver;

  /// No description provided for @clientDashboardCurrentTripStatusNoShow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente não compareceu'**
  String get clientDashboardCurrentTripStatusNoShow;

  /// No description provided for @clientDashboardCurrentTripStatusCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem concluída'**
  String get clientDashboardCurrentTripStatusCompleted;

  /// No description provided for @clientDashboardCurrentTripStatusChargeApplied.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cobrança aplicada'**
  String get clientDashboardCurrentTripStatusChargeApplied;

  /// No description provided for @clientDashboardCurrentTripStatusNoDriversAvailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas disponíveis'**
  String get clientDashboardCurrentTripStatusNoDriversAvailable;

  /// No description provided for @clientTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens'**
  String get clientTripsTitle;

  /// No description provided for @clientTripsFiltersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtros'**
  String get clientTripsFiltersTitle;

  /// No description provided for @clientTripsFilterAll.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todas'**
  String get clientTripsFilterAll;

  /// No description provided for @clientTripsFilterUpcoming.
  ///
  /// In pt_PT, this message translates to:
  /// **'Próximas'**
  String get clientTripsFilterUpcoming;

  /// No description provided for @clientTripsFilterCurrent.
  ///
  /// In pt_PT, this message translates to:
  /// **'Em curso'**
  String get clientTripsFilterCurrent;

  /// No description provided for @clientTripsFilterCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluídas'**
  String get clientTripsFilterCompleted;

  /// No description provided for @clientTripsFilterDateRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar datas'**
  String get clientTripsFilterDateRange;

  /// No description provided for @clientTripsFilterClearDates.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limpar'**
  String get clientTripsFilterClearDates;

  /// No description provided for @clientTripsSectionUpcoming.
  ///
  /// In pt_PT, this message translates to:
  /// **'Próximas'**
  String get clientTripsSectionUpcoming;

  /// No description provided for @clientTripsSectionCurrent.
  ///
  /// In pt_PT, this message translates to:
  /// **'Em curso'**
  String get clientTripsSectionCurrent;

  /// No description provided for @clientTripsSectionCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluídas'**
  String get clientTripsSectionCompleted;

  /// No description provided for @clientTripsFinalCostLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Custo final'**
  String get clientTripsFinalCostLabel;

  /// No description provided for @clientTripsDateUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data indisponível'**
  String get clientTripsDateUnknown;

  /// No description provided for @clientTripsEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem viagens'**
  String get clientTripsEmptyTitle;

  /// No description provided for @clientTripsEmptyBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Assim que existirem viagens, verá aqui o histórico.'**
  String get clientTripsEmptyBody;

  /// No description provided for @clientTripsPickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha'**
  String get clientTripsPickupLabel;

  /// No description provided for @clientTripsDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get clientTripsDestinationLabel;

  /// No description provided for @clientTripPickupTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local de recolha'**
  String get clientTripPickupTitle;

  /// No description provided for @clientTripPickupBackToMapTooltip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Voltar ao mapa'**
  String get clientTripPickupBackToMapTooltip;

  /// No description provided for @clientTripPickupEditManuallyTooltip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar recolha manualmente'**
  String get clientTripPickupEditManuallyTooltip;

  /// No description provided for @clientTripPickupPreparingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A preparar a recolha'**
  String get clientTripPickupPreparingTitle;

  /// No description provided for @clientTripPickupPreparingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter a sua localização atual para sugerir um ponto.'**
  String get clientTripPickupPreparingMessage;

  /// No description provided for @clientTripPickupRetry.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get clientTripPickupRetry;

  /// No description provided for @clientTripPickupSearchLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Onde é a recolha?'**
  String get clientTripPickupSearchLabel;

  /// No description provided for @clientTripLocationSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escreve a morada ou local'**
  String get clientTripLocationSearchHint;

  /// No description provided for @clientTripPickupEmptyMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduz a recolha para começar.'**
  String get clientTripPickupEmptyMessage;

  /// No description provided for @clientTripLocationPermissionDenied.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permissão de localização negada.'**
  String get clientTripLocationPermissionDenied;

  /// No description provided for @clientTripPickupConfirmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar recolha'**
  String get clientTripPickupConfirmLabel;

  /// No description provided for @clientTripPickupCurrentLocationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'A sua posição atual'**
  String get clientTripPickupCurrentLocationLabel;

  /// No description provided for @clientTripDestinationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get clientTripDestinationTitle;

  /// No description provided for @clientTripDestinationSearchLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Para onde vamos?'**
  String get clientTripDestinationSearchLabel;

  /// No description provided for @clientTripRecentDestinationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sugestões de destino'**
  String get clientTripRecentDestinationsTitle;

  /// No description provided for @clientTripDestinationEmptyMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduz um destino para começar.'**
  String get clientTripDestinationEmptyMessage;

  /// No description provided for @clientTripDestinationConfirmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar destino'**
  String get clientTripDestinationConfirmLabel;

  /// No description provided for @clientTripTransportTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo de transporte'**
  String get clientTripTransportTitle;

  /// No description provided for @clientTripTransportSelectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolhe o tipo de transporte'**
  String get clientTripTransportSelectionTitle;

  /// No description provided for @clientTripTransportSelectionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'O preço será ajustado com base no tipo selecionado.'**
  String get clientTripTransportSelectionDescription;

  /// No description provided for @clientTripTransportContinue.
  ///
  /// In pt_PT, this message translates to:
  /// **'Continuar'**
  String get clientTripTransportContinue;

  /// No description provided for @clientTripPreviewTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pré-visualização da viagem'**
  String get clientTripPreviewTitle;

  /// No description provided for @clientTripPreviewSummaryTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo da viagem'**
  String get clientTripPreviewSummaryTitle;

  /// No description provided for @clientTripPreviewCalculating.
  ///
  /// In pt_PT, this message translates to:
  /// **'A calcular'**
  String get clientTripPreviewCalculating;

  /// No description provided for @clientTripPreviewPriceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço estimado total'**
  String get clientTripPreviewPriceLabel;

  /// No description provided for @clientTripPreviewTransportTypeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo de transporte'**
  String get clientTripPreviewTransportTypeLabel;

  /// No description provided for @clientTripPreviewDistanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância estimada'**
  String get clientTripPreviewDistanceLabel;

  /// No description provided for @clientTripPreviewEtaLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Duração estimada'**
  String get clientTripPreviewEtaLabel;

  /// No description provided for @clientTripPreviewTransportTypeUnset.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo por definir'**
  String get clientTripPreviewTransportTypeUnset;

  /// No description provided for @clientTripPreviewPickupUnset.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha por definir'**
  String get clientTripPreviewPickupUnset;

  /// No description provided for @clientTripPreviewDestinationUnset.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino por definir'**
  String get clientTripPreviewDestinationUnset;

  /// No description provided for @clientTripPreviewEstimationContext.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estimativa baseada na rota sugerida.'**
  String get clientTripPreviewEstimationContext;

  /// No description provided for @clientTripPreviewRequestTimeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Horário do pedido'**
  String get clientTripPreviewRequestTimeLabel;

  /// No description provided for @clientTripPreviewRecalculate.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recalcular'**
  String get clientTripPreviewRecalculate;

  /// No description provided for @clientTripPreviewConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar pedido de viagem'**
  String get clientTripPreviewConfirm;

  /// No description provided for @clientTripPreviewMapLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar rota…'**
  String get clientTripPreviewMapLoading;

  /// No description provided for @clientTripPreviewMapMissingData.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirma a recolha e o destino para ver o mapa.'**
  String get clientTripPreviewMapMissingData;

  /// No description provided for @clientTripPreviewMapNoKey.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mapa indisponível sem chave Google Maps.'**
  String get clientTripPreviewMapNoKey;

  /// No description provided for @clientTripPreviewMultiplierFallback.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste dinâmico'**
  String get clientTripPreviewMultiplierFallback;

  /// No description provided for @clientTripPreviewMultiplierHoliday.
  ///
  /// In pt_PT, this message translates to:
  /// **'Feriado'**
  String get clientTripPreviewMultiplierHoliday;

  /// No description provided for @clientTripPreviewMultiplierTimeRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faixa horária'**
  String get clientTripPreviewMultiplierTimeRange;

  /// No description provided for @clientTripPreviewMultiplierBadge.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço ajustado por {reason} (×{multiplier})'**
  String clientTripPreviewMultiplierBadge(Object reason, Object multiplier);

  /// No description provided for @clientTripPreviewPriceDetailsToggle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver detalhe do preço'**
  String get clientTripPreviewPriceDetailsToggle;

  /// No description provided for @clientTripPreviewPriceBase.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa base do tipo selecionado'**
  String get clientTripPreviewPriceBase;

  /// No description provided for @clientTripPreviewPriceSubtotal.
  ///
  /// In pt_PT, this message translates to:
  /// **'Subtotal'**
  String get clientTripPreviewPriceSubtotal;

  /// No description provided for @clientTripPreviewPriceMultiplierAdjustment.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste ao preço por {reason} (×{multiplier})'**
  String clientTripPreviewPriceMultiplierAdjustment(
    Object reason,
    Object multiplier,
  );

  /// No description provided for @clientTripPreviewPriceTotal.
  ///
  /// In pt_PT, this message translates to:
  /// **'Total estimado'**
  String get clientTripPreviewPriceTotal;

  /// No description provided for @clientTripPreviewPriceWaitingHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Espera: 0 min (não incluído na estimativa).'**
  String get clientTripPreviewPriceWaitingHint;

  /// No description provided for @clientTripPreviewPricePenaltiesHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Penalizações: 0 (aplicadas só em casos específicos).'**
  String get clientTripPreviewPricePenaltiesHint;

  /// No description provided for @clientTripPreviewPriceFooterDisclaimer.
  ///
  /// In pt_PT, this message translates to:
  /// **'O preço final pode variar consoante trânsito, percurso e tempo de espera.'**
  String get clientTripPreviewPriceFooterDisclaimer;

  /// No description provided for @clientTripPreviewDistanceValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{distanceKm} km'**
  String clientTripPreviewDistanceValue(Object distanceKm);

  /// No description provided for @clientTripPreviewEtaValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{minutes} min'**
  String clientTripPreviewEtaValue(Object minutes);

  /// No description provided for @clientTripPreviewRequestTimeToday.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hoje, {time}'**
  String clientTripPreviewRequestTimeToday(Object time);

  /// No description provided for @clientTripPreviewRequestTimeDate.
  ///
  /// In pt_PT, this message translates to:
  /// **'{time}'**
  String clientTripPreviewRequestTimeDate(Object time);

  /// No description provided for @clientTripPreviewUpdatedAgo.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualizado há {minutes} min'**
  String clientTripPreviewUpdatedAgo(int minutes);

  /// No description provided for @clientTripPreviewPriceDistanceWithKm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância ({distanceKm} km)'**
  String clientTripPreviewPriceDistanceWithKm(Object distanceKm);

  /// No description provided for @clientTripPreviewPriceDistanceFormula.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância ({distanceKm} km × {perKm}/km)'**
  String clientTripPreviewPriceDistanceFormula(Object distanceKm, Object perKm);

  /// No description provided for @clientTripDetailTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhe da viagem'**
  String get clientTripDetailTitle;

  /// No description provided for @clientTripDetailMissingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem indisponível'**
  String get clientTripDetailMissingTitle;

  /// No description provided for @clientTripDetailMissingBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível encontrar esta viagem.'**
  String get clientTripDetailMissingBody;

  /// No description provided for @clientTripDetailError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a viagem.'**
  String get clientTripDetailError;

  /// No description provided for @clientTripDetailMapTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mapa da viagem'**
  String get clientTripDetailMapTitle;

  /// No description provided for @clientTripDetailMapUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mapa indisponível sem chave Google Maps.'**
  String get clientTripDetailMapUnavailable;

  /// No description provided for @clientTripDetailMapLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar rota…'**
  String get clientTripDetailMapLoading;

  /// No description provided for @clientTripDetailMapEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rota indisponível para esta viagem.'**
  String get clientTripDetailMapEmpty;

  /// No description provided for @clientTripDetailMapError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o mapa.'**
  String get clientTripDetailMapError;

  /// No description provided for @clientTripDetailTimelineTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Linha temporal'**
  String get clientTripDetailTimelineTitle;

  /// No description provided for @clientTripDetailTimelineLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar eventos…'**
  String get clientTripDetailTimelineLoading;

  /// No description provided for @clientTripDetailTimelineEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem eventos registados.'**
  String get clientTripDetailTimelineEmpty;

  /// No description provided for @clientTripDetailTimelineError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a linha temporal.'**
  String get clientTripDetailTimelineError;

  /// No description provided for @clientTripDetailReceiptTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recibo'**
  String get clientTripDetailReceiptTitle;

  /// No description provided for @clientTripDetailReceiptNoMetering.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhes de medição indisponíveis.'**
  String get clientTripDetailReceiptNoMetering;

  /// No description provided for @clientTripDetailReceiptBase.
  ///
  /// In pt_PT, this message translates to:
  /// **'Base'**
  String get clientTripDetailReceiptBase;

  /// No description provided for @clientTripDetailReceiptDistance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância'**
  String get clientTripDetailReceiptDistance;

  /// No description provided for @clientTripDetailReceiptTime.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo'**
  String get clientTripDetailReceiptTime;

  /// No description provided for @clientTripDetailReceiptWaiting.
  ///
  /// In pt_PT, this message translates to:
  /// **'Espera'**
  String get clientTripDetailReceiptWaiting;

  /// No description provided for @clientTripDetailReceiptPenalties.
  ///
  /// In pt_PT, this message translates to:
  /// **'Penalizações'**
  String get clientTripDetailReceiptPenalties;

  /// No description provided for @clientTripDetailReceiptSurcharge.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sobretaxa manual'**
  String get clientTripDetailReceiptSurcharge;

  /// No description provided for @clientTripDetailReceiptMultiplier.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste dinâmico'**
  String get clientTripDetailReceiptMultiplier;

  /// No description provided for @clientTripDetailReceiptSubtotal.
  ///
  /// In pt_PT, this message translates to:
  /// **'Subtotal'**
  String get clientTripDetailReceiptSubtotal;

  /// No description provided for @clientTripDetailReceiptDiscount.
  ///
  /// In pt_PT, this message translates to:
  /// **'Desconto'**
  String get clientTripDetailReceiptDiscount;

  /// No description provided for @clientTripDetailReceiptTotal.
  ///
  /// In pt_PT, this message translates to:
  /// **'Total'**
  String get clientTripDetailReceiptTotal;

  /// No description provided for @clientTripDetailReceiptExportAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exportar PDF'**
  String get clientTripDetailReceiptExportAction;

  /// No description provided for @clientTripDetailReceiptExportError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível exportar o recibo.'**
  String get clientTripDetailReceiptExportError;

  /// No description provided for @clientTripDetailReceiptReferenceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Referência da viagem'**
  String get clientTripDetailReceiptReferenceLabel;

  /// No description provided for @clientTripDetailChargedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cobrança'**
  String get clientTripDetailChargedTitle;

  /// No description provided for @clientTripDetailChargedAmountLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Total cobrado'**
  String get clientTripDetailChargedAmountLabel;

  /// No description provided for @clientTripDetailBalanceUpdatedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo após cobrança'**
  String get clientTripDetailBalanceUpdatedLabel;

  /// No description provided for @clientTripDetailBalanceLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A calcular saldo…'**
  String get clientTripDetailBalanceLoading;

  /// No description provided for @clientTripDetailBalanceUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo indisponível'**
  String get clientTripDetailBalanceUnavailable;

  /// No description provided for @clientTripDriverInfoTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Informações do motorista'**
  String get clientTripDriverInfoTitle;

  /// No description provided for @clientTripDriverInfoUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indisponível'**
  String get clientTripDriverInfoUnavailable;

  /// No description provided for @clientTripDriverName.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista: {name}'**
  String clientTripDriverName(Object name);

  /// No description provided for @clientTripDriverVehicle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura: {vehicle}'**
  String clientTripDriverVehicle(Object vehicle);

  /// No description provided for @clientTripDriverPlate.
  ///
  /// In pt_PT, this message translates to:
  /// **'Matrícula: {plate}'**
  String clientTripDriverPlate(Object plate);

  /// No description provided for @clientTripDriverPhone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Contacto: {phone}'**
  String clientTripDriverPhone(Object phone);

  /// No description provided for @clientTripCurrentDriverInfoAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver detalhes do motorista'**
  String get clientTripCurrentDriverInfoAction;

  /// No description provided for @clientTripRatingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Avaliar viagem'**
  String get clientTripRatingTitle;

  /// No description provided for @clientTripRatingDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Como foi a tua experiência com o motorista?'**
  String get clientTripRatingDescription;

  /// No description provided for @clientTripRatingFeedbackLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Comentário (opcional)'**
  String get clientTripRatingFeedbackLabel;

  /// No description provided for @clientTripRatingFeedbackHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Partilha o que correu bem ou o que podemos melhorar.'**
  String get clientTripRatingFeedbackHint;

  /// No description provided for @clientTripRatingSubmit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Enviar avaliação'**
  String get clientTripRatingSubmit;

  /// No description provided for @clientTripRatingSubmitting.
  ///
  /// In pt_PT, this message translates to:
  /// **'A enviar avaliação...'**
  String get clientTripRatingSubmitting;

  /// No description provided for @clientTripRatingSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Avaliação enviada. Obrigado!'**
  String get clientTripRatingSuccess;

  /// No description provided for @clientTripRatingMissing.
  ///
  /// In pt_PT, this message translates to:
  /// **'Seleciona uma classificação antes de enviar.'**
  String get clientTripRatingMissing;

  /// No description provided for @clientTripRatingInvalid.
  ///
  /// In pt_PT, this message translates to:
  /// **'A avaliação deve ter entre 1 e 5 estrelas.'**
  String get clientTripRatingInvalid;

  /// No description provided for @clientTripRatingClientMissing.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível associar o cliente à avaliação.'**
  String get clientTripRatingClientMissing;

  /// No description provided for @clientTripRatingError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível enviar a avaliação. Tenta novamente.'**
  String get clientTripRatingError;

  /// No description provided for @clientTripRatingSummaryTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Avaliação enviada'**
  String get clientTripRatingSummaryTitle;

  /// No description provided for @adminDriverRatingsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Avaliações do motorista'**
  String get adminDriverRatingsTitle;

  /// No description provided for @adminDriverRatingsSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo para {driverName}'**
  String adminDriverRatingsSubtitle(Object driverName);

  /// No description provided for @adminDriverRatingsLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar avaliações...'**
  String get adminDriverRatingsLoading;

  /// No description provided for @adminDriverRatingsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as avaliações.'**
  String get adminDriverRatingsError;

  /// No description provided for @adminDriverRatingsEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem avaliações registadas.'**
  String get adminDriverRatingsEmpty;

  /// No description provided for @adminDriverRatingsAverage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Média: {average} ★'**
  String adminDriverRatingsAverage(Object average);

  /// No description provided for @adminDriverRatingsCount.
  ///
  /// In pt_PT, this message translates to:
  /// **'{count} avaliações'**
  String adminDriverRatingsCount(Object count);

  /// No description provided for @adminDriverRatingsDateUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data indisponível'**
  String get adminDriverRatingsDateUnavailable;

  /// No description provided for @adminDriverRatingsClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente: {clientName}'**
  String adminDriverRatingsClient(Object clientName);

  /// No description provided for @adminDriverRatingsClientUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente indisponível'**
  String get adminDriverRatingsClientUnknown;

  /// No description provided for @adminDriverRatingsTripDetailUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhe indisponível para esta avaliação.'**
  String get adminDriverRatingsTripDetailUnavailable;

  /// No description provided for @adminDriverRatingsAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver avaliações'**
  String get adminDriverRatingsAction;

  /// No description provided for @tripPaymentPendingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pagamento pendente'**
  String get tripPaymentPendingTitle;

  /// No description provided for @tripPaymentPendingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estamos a processar o pagamento. Assim que estiver concluído, o recibo estará disponível.'**
  String get tripPaymentPendingMessage;

  /// No description provided for @tripPaymentFailedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pagamento falhou'**
  String get tripPaymentFailedTitle;

  /// No description provided for @tripPaymentFailedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível concluir o pagamento desta viagem. Tente novamente ou contacte o apoio.'**
  String get tripPaymentFailedMessage;

  /// No description provided for @tripPaymentRetryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get tripPaymentRetryAction;

  /// No description provided for @tripPaymentRetryFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível reenviar o pagamento. Tente novamente.'**
  String get tripPaymentRetryFailed;

  /// No description provided for @tripRequestTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de viagem'**
  String get tripRequestTitle;

  /// No description provided for @tripRequestLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A criar pedido de viagem...'**
  String get tripRequestLoading;

  /// No description provided for @tripRequestPendingDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'A procurar o seu motorista...'**
  String get tripRequestPendingDriver;

  /// No description provided for @tripRequestWaitingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuição do motorista'**
  String get tripRequestWaitingTitle;

  /// No description provided for @tripRequestDriverAssigned.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista atribuído. A aguardar confirmação.'**
  String get tripRequestDriverAssigned;

  /// No description provided for @tripRequestDriverDeclined.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista recusou o pedido. A procurar outro motorista...'**
  String get tripRequestDriverDeclined;

  /// No description provided for @tripRequestNoDriversAvailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido recusado — sem motoristas disponíveis.'**
  String get tripRequestNoDriversAvailable;

  /// No description provided for @tripRequestWaitingUpdate.
  ///
  /// In pt_PT, this message translates to:
  /// **'A atualizar estado do pedido...'**
  String get tripRequestWaitingUpdate;

  /// No description provided for @tripRequestWaitingDriverInfoTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista atribuído (pendente)'**
  String get tripRequestWaitingDriverInfoTitle;

  /// No description provided for @tripRequestWaitingDriverNameLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista:'**
  String get tripRequestWaitingDriverNameLabel;

  /// No description provided for @tripRequestWaitingVehicleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura:'**
  String get tripRequestWaitingVehicleLabel;

  /// No description provided for @tripRequestWaitingDriverPhoneLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Contacto:'**
  String get tripRequestWaitingDriverPhoneLabel;

  /// No description provided for @tripRequestCancelSearch.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar pedido'**
  String get tripRequestCancelSearch;

  /// No description provided for @tripRequestCancelHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pode cancelar sem custos enquanto o pedido não for aceite.'**
  String get tripRequestCancelHint;

  /// No description provided for @tripRequestCancelTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar pedido de viagem?'**
  String get tripRequestCancelTitle;

  /// No description provided for @tripRequestCancelDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Vamos parar a procura de motorista e regressar à pré-visualização.'**
  String get tripRequestCancelDescription;

  /// No description provided for @tripRequestCancelKeep.
  ///
  /// In pt_PT, this message translates to:
  /// **'Manter pedido'**
  String get tripRequestCancelKeep;

  /// No description provided for @tripRequestCancelConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get tripRequestCancelConfirm;

  /// No description provided for @tripRequestCancelError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível cancelar o pedido. Tenta novamente.'**
  String get tripRequestCancelError;

  /// No description provided for @tripRequestSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'A ligar ao condutor. Já podes acompanhar a viagem.'**
  String get tripRequestSuccess;

  /// No description provided for @tripRequestError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível criar o pedido. Tenta novamente.'**
  String get tripRequestError;

  /// No description provided for @tripRequestMissingData.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirma os detalhes da viagem para continuar.'**
  String get tripRequestMissingData;

  /// No description provided for @tripRequestInsufficientFunds.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo insuficiente para pedir esta viagem.'**
  String get tripRequestInsufficientFunds;

  /// No description provided for @tripRequestLimitExceededDetailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo insuficiente para concluir o pedido. Saldo atual: {balanceBefore}. Estimativa: {debitAmount}. Limite de crédito: {creditLimit}. Saldo após débito: {balanceAfter}.'**
  String tripRequestLimitExceededDetailed(
    Object balanceBefore,
    Object debitAmount,
    Object creditLimit,
    Object balanceAfter,
  );

  /// No description provided for @tripRequestFailureDialogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível pedir a viagem'**
  String get tripRequestFailureDialogTitle;

  /// No description provided for @tripRequestFailureDialogBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'{reason}\n\nSe precisar de ajuda, contacte o suporte.'**
  String tripRequestFailureDialogBody(Object reason);

  /// No description provided for @tripRequestFailureDialogBodyWithPhone.
  ///
  /// In pt_PT, this message translates to:
  /// **'{reason}\n\nSe precisar de ajuda, contacte o suporte em {phone}.'**
  String tripRequestFailureDialogBodyWithPhone(Object reason, Object phone);

  /// No description provided for @tripRequestNoDrivers.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não há motoristas disponíveis neste momento.'**
  String get tripRequestNoDrivers;

  /// No description provided for @tripRequestRetry.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get tripRequestRetry;

  /// No description provided for @tripRequestTrackTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhar viagem'**
  String get tripRequestTrackTrip;

  /// No description provided for @driverHomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Área do motorista'**
  String get driverHomeTitle;

  /// No description provided for @driverHomeHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pronto para começar?'**
  String get driverHomeHeadline;

  /// No description provided for @driverHomeBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Consulte as próximas rotas e o estado das recolhas.'**
  String get driverHomeBody;

  /// No description provided for @driverHomeGoToDashboard.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ir para o painel'**
  String get driverHomeGoToDashboard;

  /// No description provided for @driverHomeGoToActiveTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Voltar à viagem ativa'**
  String get driverHomeGoToActiveTrip;

  /// No description provided for @driverAvailabilityTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponibilidade'**
  String get driverAvailabilityTitle;

  /// No description provided for @driverAvailabilityAvailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponível'**
  String get driverAvailabilityAvailable;

  /// No description provided for @driverAvailabilityOffline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Offline'**
  String get driverAvailabilityOffline;

  /// No description provided for @driverAvailabilityActiveHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'A localização será partilhada com a central.'**
  String get driverAvailabilityActiveHint;

  /// No description provided for @driverAvailabilityInactiveHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ative para receber novas viagens.'**
  String get driverAvailabilityInactiveHint;

  /// No description provided for @driverAvailabilityUpdating.
  ///
  /// In pt_PT, this message translates to:
  /// **'A atualizar disponibilidade...'**
  String get driverAvailabilityUpdating;

  /// No description provided for @driverAvailabilityMissingDriverId.
  ///
  /// In pt_PT, this message translates to:
  /// **'Inicie sessão para ativar a disponibilidade.'**
  String get driverAvailabilityMissingDriverId;

  /// No description provided for @driverAvailabilityLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o estado do motorista.'**
  String get driverAvailabilityLoadError;

  /// No description provided for @driverAvailabilityUpdateError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a disponibilidade.'**
  String get driverAvailabilityUpdateError;

  /// No description provided for @driverAvailabilityLocationError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível iniciar a partilha de localização.'**
  String get driverAvailabilityLocationError;

  /// No description provided for @driverNoActiveTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem ativa'**
  String get driverNoActiveTripTitle;

  /// No description provided for @driverNoActiveTripBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Assim que existir uma viagem atribuída, aparecerá aqui.'**
  String get driverNoActiveTripBody;

  /// No description provided for @driverIncomingRequestTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de recolha'**
  String get driverIncomingRequestTitle;

  /// No description provided for @driverIncomingRequestPickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local de recolha'**
  String get driverIncomingRequestPickupLabel;

  /// No description provided for @driverIncomingRequestDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get driverIncomingRequestDestinationLabel;

  /// No description provided for @driverIncomingRequestRouteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estimativa de rota'**
  String get driverIncomingRequestRouteLabel;

  /// No description provided for @driverIncomingRequestRouteLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A calcular estimativa...'**
  String get driverIncomingRequestRouteLoading;

  /// No description provided for @driverIncomingRequestRouteEstimate.
  ///
  /// In pt_PT, this message translates to:
  /// **'{distance} km · {duration} min'**
  String driverIncomingRequestRouteEstimate(Object distance, Object duration);

  /// No description provided for @driverIncomingRequestAccept.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceitar'**
  String get driverIncomingRequestAccept;

  /// No description provided for @driverIncomingRequestDecline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusar'**
  String get driverIncomingRequestDecline;

  /// No description provided for @driverIncomingRequestUpdating.
  ///
  /// In pt_PT, this message translates to:
  /// **'A atualizar pedido...'**
  String get driverIncomingRequestUpdating;

  /// No description provided for @driverIncomingRequestMissingDriverId.
  ///
  /// In pt_PT, this message translates to:
  /// **'Inicie sessão para ver pedidos.'**
  String get driverIncomingRequestMissingDriverId;

  /// No description provided for @driverIncomingRequestLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar pedidos atribuídos.'**
  String get driverIncomingRequestLoadError;

  /// No description provided for @driverIncomingRequestRouteError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível calcular a estimativa.'**
  String get driverIncomingRequestRouteError;

  /// No description provided for @driverIncomingRequestActionError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar o pedido.'**
  String get driverIncomingRequestActionError;

  /// No description provided for @driverIncomingRequestExpired.
  ///
  /// In pt_PT, this message translates to:
  /// **'Este pedido já expirou.'**
  String get driverIncomingRequestExpired;

  /// No description provided for @driverActiveTripPickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local de recolha'**
  String get driverActiveTripPickupLabel;

  /// No description provided for @driverActiveTripRouteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rota até à recolha'**
  String get driverActiveTripRouteLabel;

  /// No description provided for @driverActiveTripRouteToDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rota até ao destino'**
  String get driverActiveTripRouteToDestinationLabel;

  /// No description provided for @driverActiveTripRouteLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A calcular rota...'**
  String get driverActiveTripRouteLoading;

  /// No description provided for @driverActiveTripRouteEstimate.
  ///
  /// In pt_PT, this message translates to:
  /// **'{distance} km · {duration} min'**
  String driverActiveTripRouteEstimate(Object distance, Object duration);

  /// No description provided for @driverActiveTripMarkArrived.
  ///
  /// In pt_PT, this message translates to:
  /// **'Marcar chegada'**
  String get driverActiveTripMarkArrived;

  /// No description provided for @driverActiveTripActions.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ações'**
  String get driverActiveTripActions;

  /// No description provided for @driverActiveTripOpenNavigation.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir navegação'**
  String get driverActiveTripOpenNavigation;

  /// No description provided for @driverActiveTripOpeningNavigation.
  ///
  /// In pt_PT, this message translates to:
  /// **'A abrir navegação...'**
  String get driverActiveTripOpeningNavigation;

  /// No description provided for @driverActiveTripStartTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar viagem'**
  String get driverActiveTripStartTrip;

  /// No description provided for @driverActiveTripCancelButton.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get driverActiveTripCancelButton;

  /// No description provided for @driverActiveTripCancelTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get driverActiveTripCancelTitle;

  /// No description provided for @driverActiveTripCancelHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indica o motivo do cancelamento para registo.'**
  String get driverActiveTripCancelHint;

  /// No description provided for @driverActiveTripCancelReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get driverActiveTripCancelReasonLabel;

  /// No description provided for @driverActiveTripCancelReasonError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indica o motivo para continuar.'**
  String get driverActiveTripCancelReasonError;

  /// No description provided for @driverActiveTripCancelConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar cancelamento'**
  String get driverActiveTripCancelConfirm;

  /// No description provided for @driverActiveTripCancelDismiss.
  ///
  /// In pt_PT, this message translates to:
  /// **'Manter viagem'**
  String get driverActiveTripCancelDismiss;

  /// No description provided for @driverActiveTripSurchargeAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar sobretaxa'**
  String get driverActiveTripSurchargeAction;

  /// No description provided for @driverActiveTripSurchargeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar sobretaxa'**
  String get driverActiveTripSurchargeTitle;

  /// No description provided for @driverActiveTripSurchargeHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indica o valor e o motivo para pedir aprovação ao cliente.'**
  String get driverActiveTripSurchargeHint;

  /// No description provided for @driverActiveTripSurchargeAmountLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Valor ({currencySymbol})'**
  String driverActiveTripSurchargeAmountLabel(Object currencySymbol);

  /// No description provided for @driverActiveTripSurchargeReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get driverActiveTripSurchargeReasonLabel;

  /// No description provided for @driverActiveTripSurchargeAmountError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduz um valor válido.'**
  String get driverActiveTripSurchargeAmountError;

  /// No description provided for @driverActiveTripSurchargeReasonError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indica o motivo da sobretaxa.'**
  String get driverActiveTripSurchargeReasonError;

  /// No description provided for @driverActiveTripSurchargeSubmit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Enviar para aprovação'**
  String get driverActiveTripSurchargeSubmit;

  /// No description provided for @driverActiveTripSurchargeDismiss.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get driverActiveTripSurchargeDismiss;

  /// No description provided for @driverActiveTripSurchargeSubmitting.
  ///
  /// In pt_PT, this message translates to:
  /// **'A enviar sobretaxa...'**
  String get driverActiveTripSurchargeSubmitting;

  /// No description provided for @driverActiveTripArrivedDestination.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cheguei ao destino'**
  String get driverActiveTripArrivedDestination;

  /// No description provided for @driverActiveTripStepCancel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Voltar'**
  String get driverActiveTripStepCancel;

  /// No description provided for @driverActiveTripMarkArrivedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar chegada à recolha'**
  String get driverActiveTripMarkArrivedTitle;

  /// No description provided for @driverActiveTripMarkArrivedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirme apenas quando estiver no local de recolha e pronto para receber o cliente.'**
  String get driverActiveTripMarkArrivedMessage;

  /// No description provided for @driverActiveTripMarkArrivedConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar chegada'**
  String get driverActiveTripMarkArrivedConfirm;

  /// No description provided for @driverActiveTripStartTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar viagem'**
  String get driverActiveTripStartTripTitle;

  /// No description provided for @driverActiveTripStartTripMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirme apenas quando o cliente estiver na viatura.'**
  String get driverActiveTripStartTripMessage;

  /// No description provided for @driverActiveTripStartTripConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar viagem'**
  String get driverActiveTripStartTripConfirm;

  /// No description provided for @driverActiveTripArrivedDestinationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar chegada ao destino'**
  String get driverActiveTripArrivedDestinationTitle;

  /// No description provided for @driverActiveTripArrivedDestinationMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Esta ação termina a viagem e inicia a cobrança ao cliente.'**
  String get driverActiveTripArrivedDestinationMessage;

  /// No description provided for @driverActiveTripArrivedDestinationConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar viagem'**
  String get driverActiveTripArrivedDestinationConfirm;

  /// No description provided for @driverActiveTripUpdating.
  ///
  /// In pt_PT, this message translates to:
  /// **'A atualizar viagem...'**
  String get driverActiveTripUpdating;

  /// No description provided for @driverActiveTripMapLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar rota...'**
  String get driverActiveTripMapLoading;

  /// No description provided for @driverActiveTripMapMissingKey.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ative o mapa para ver a rota.'**
  String get driverActiveTripMapMissingKey;

  /// No description provided for @driverActiveTripCenterMap.
  ///
  /// In pt_PT, this message translates to:
  /// **'Centrar mapa'**
  String get driverActiveTripCenterMap;

  /// No description provided for @driverActiveTripPickupMarker.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha'**
  String get driverActiveTripPickupMarker;

  /// No description provided for @driverActiveTripDriverMarker.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get driverActiveTripDriverMarker;

  /// No description provided for @driverActiveTripStatusEnRoute.
  ///
  /// In pt_PT, this message translates to:
  /// **'A caminho da recolha'**
  String get driverActiveTripStatusEnRoute;

  /// No description provided for @driverActiveTripStatusArrived.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegou ao local de recolha'**
  String get driverActiveTripStatusArrived;

  /// No description provided for @driverActiveTripStatusInTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem iniciada'**
  String get driverActiveTripStatusInTrip;

  /// No description provided for @driverActiveTripStatusArrivedDestination.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegada ao destino'**
  String get driverActiveTripStatusArrivedDestination;

  /// No description provided for @driverActiveTripStatusExtensionWindow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Janela de extensão'**
  String get driverActiveTripStatusExtensionWindow;

  /// No description provided for @driverActiveTripStatusCancelledByClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelada pelo cliente'**
  String get driverActiveTripStatusCancelledByClient;

  /// No description provided for @driverActiveTripStatusCancelledByDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelada pelo motorista'**
  String get driverActiveTripStatusCancelledByDriver;

  /// No description provided for @driverActiveTripStatusNoShow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente não compareceu'**
  String get driverActiveTripStatusNoShow;

  /// No description provided for @driverActiveTripMissingDriverId.
  ///
  /// In pt_PT, this message translates to:
  /// **'Inicie sessão para ver a viagem ativa.'**
  String get driverActiveTripMissingDriverId;

  /// No description provided for @driverActiveTripLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a viagem ativa.'**
  String get driverActiveTripLoadError;

  /// No description provided for @driverActiveTripRouteError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível calcular a rota.'**
  String get driverActiveTripRouteError;

  /// No description provided for @driverActiveTripActionError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a viagem.'**
  String get driverActiveTripActionError;

  /// No description provided for @driverActiveTripLocationError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a localização.'**
  String get driverActiveTripLocationError;

  /// No description provided for @driverExtensionRequestTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo extra'**
  String get driverExtensionRequestTitle;

  /// No description provided for @driverExtensionRequestWaiting.
  ///
  /// In pt_PT, this message translates to:
  /// **'A aguardar pedido do cliente.'**
  String get driverExtensionRequestWaiting;

  /// No description provided for @driverExtensionRequestPending.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cliente pediu mais tempo. Pode aceitar ou recusar.'**
  String get driverExtensionRequestPending;

  /// No description provided for @driverExtensionRequestAccepted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo extra aceite. A contagem de espera continua.'**
  String get driverExtensionRequestAccepted;

  /// No description provided for @driverExtensionRequestDeclined.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de tempo extra recusado.'**
  String get driverExtensionRequestDeclined;

  /// No description provided for @driverExtensionRequestAccept.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceitar'**
  String get driverExtensionRequestAccept;

  /// No description provided for @driverExtensionRequestDecline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusar'**
  String get driverExtensionRequestDecline;

  /// No description provided for @adminHomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Área de administração'**
  String get adminHomeTitle;

  /// No description provided for @adminHomeHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Visão geral da operação.'**
  String get adminHomeHeadline;

  /// No description provided for @adminHomeBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhe indicadores, equipas e alertas críticos.'**
  String get adminHomeBody;

  /// No description provided for @adminHomeModulesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Módulos de gestão'**
  String get adminHomeModulesTitle;

  /// No description provided for @adminStatusMissingConfigTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configurações críticas em falta'**
  String get adminStatusMissingConfigTitle;

  /// No description provided for @adminStatusMissingConfigBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Antes de continuar, conclua as configurações essenciais para garantir a operação.'**
  String get adminStatusMissingConfigBody;

  /// No description provided for @adminStatusMissingConfigCtaTariffs.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir tarifários'**
  String get adminStatusMissingConfigCtaTariffs;

  /// No description provided for @adminStatusMissingConfigCancellationPolicy.
  ///
  /// In pt_PT, this message translates to:
  /// **'Política de cancelamento'**
  String get adminStatusMissingConfigCancellationPolicy;

  /// No description provided for @adminStatusMissingConfigDefaultTariff.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifário base'**
  String get adminStatusMissingConfigDefaultTariff;

  /// No description provided for @adminStatusMissingConfigCurrency.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração cambial (FX)'**
  String get adminStatusMissingConfigCurrency;

  /// No description provided for @adminStatusMissingConfigUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração por definir'**
  String get adminStatusMissingConfigUnknown;

  /// No description provided for @adminStatusMissingConfigCtaCurrency.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir câmbio'**
  String get adminStatusMissingConfigCtaCurrency;

  /// No description provided for @adminStatusMissingConfigOperationalMonitoring.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração de monitorização operacional'**
  String get adminStatusMissingConfigOperationalMonitoring;

  /// No description provided for @adminStatusMissingConfigCtaOperationalMonitoring.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configurar monitorização operacional'**
  String get adminStatusMissingConfigCtaOperationalMonitoring;

  /// No description provided for @adminUsersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Utilizadores'**
  String get adminUsersTitle;

  /// No description provided for @adminUsersDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gira perfis, funções e acessos da equipa.'**
  String get adminUsersDescription;

  /// No description provided for @adminUsersHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gestão de contas e permissões.'**
  String get adminUsersHeadline;

  /// No description provided for @adminUsersPrimaryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar utilizador'**
  String get adminUsersPrimaryAction;

  /// No description provided for @adminUsersListTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Equipa'**
  String get adminUsersListTitle;

  /// No description provided for @adminUsersEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem utilizadores ainda.'**
  String get adminUsersEmptyTitle;

  /// No description provided for @adminUsersEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Crie o primeiro utilizador para começar.'**
  String get adminUsersEmptyDescription;

  /// No description provided for @adminUsersLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar utilizadores...'**
  String get adminUsersLoadingMessage;

  /// No description provided for @adminUsersLoadErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os utilizadores.'**
  String get adminUsersLoadErrorTitle;

  /// No description provided for @adminUsersLoadErrorAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get adminUsersLoadErrorAction;

  /// No description provided for @adminUsersCreateTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Novo utilizador'**
  String get adminUsersCreateTitle;

  /// No description provided for @adminUsersEditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar utilizador'**
  String get adminUsersEditTitle;

  /// No description provided for @adminUsersNameLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nome'**
  String get adminUsersNameLabel;

  /// No description provided for @adminUsersEmailLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Email'**
  String get adminUsersEmailLabel;

  /// No description provided for @adminUsersPhoneLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Telefone'**
  String get adminUsersPhoneLabel;

  /// No description provided for @adminUsersPasswordLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Palavra-passe temporária'**
  String get adminUsersPasswordLabel;

  /// No description provided for @adminUsersRoleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Função'**
  String get adminUsersRoleLabel;

  /// No description provided for @adminUsersActiveToggle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta ativa'**
  String get adminUsersActiveToggle;

  /// No description provided for @adminUsersDriverAvailabilityToggle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponibilidade do motorista'**
  String get adminUsersDriverAvailabilityToggle;

  /// No description provided for @adminUsersPhotoLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fotografia do utilizador'**
  String get adminUsersPhotoLabel;

  /// No description provided for @adminUsersPhotoHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicione uma fotografia para identificar rapidamente o utilizador.'**
  String get adminUsersPhotoHelper;

  /// No description provided for @adminUsersPhotoAddAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar fotografia'**
  String get adminUsersPhotoAddAction;

  /// No description provided for @adminUsersPhotoChangeAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alterar fotografia'**
  String get adminUsersPhotoChangeAction;

  /// No description provided for @adminUsersCreateAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Criar utilizador'**
  String get adminUsersCreateAction;

  /// No description provided for @adminUsersSaveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar alterações'**
  String get adminUsersSaveAction;

  /// No description provided for @adminUsersMissingFieldsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha os campos obrigatórios.'**
  String get adminUsersMissingFieldsError;

  /// No description provided for @adminUsersEmailInUseError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Este email já está associado a uma conta.'**
  String get adminUsersEmailInUseError;

  /// No description provided for @adminUsersWeakPasswordError.
  ///
  /// In pt_PT, this message translates to:
  /// **'A palavra-passe deve ter pelo menos 6 caracteres.'**
  String get adminUsersWeakPasswordError;

  /// No description provided for @adminUsersInvalidEmailError.
  ///
  /// In pt_PT, this message translates to:
  /// **'O email introduzido não é válido.'**
  String get adminUsersInvalidEmailError;

  /// No description provided for @adminUsersOperationNotAllowedError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não é possível criar contas neste momento. Contacte o suporte.'**
  String get adminUsersOperationNotAllowedError;

  /// No description provided for @adminUsersRequestFailedError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar. Tente novamente.'**
  String get adminUsersRequestFailedError;

  /// No description provided for @adminUsersCreateSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Utilizador criado.'**
  String get adminUsersCreateSuccess;

  /// No description provided for @adminUsersUpdateSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Utilizador atualizado.'**
  String get adminUsersUpdateSuccess;

  /// No description provided for @adminUsersRoleClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get adminUsersRoleClient;

  /// No description provided for @adminUsersRoleDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get adminUsersRoleDriver;

  /// No description provided for @adminUsersRoleManager.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gestor'**
  String get adminUsersRoleManager;

  /// No description provided for @adminUsersRoleAdmin.
  ///
  /// In pt_PT, this message translates to:
  /// **'Administrador'**
  String get adminUsersRoleAdmin;

  /// No description provided for @adminUsersActiveLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ativo'**
  String get adminUsersActiveLabel;

  /// No description provided for @adminUsersInactiveLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Inativo'**
  String get adminUsersInactiveLabel;

  /// No description provided for @adminUsersDriverAvailableLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponível'**
  String get adminUsersDriverAvailableLabel;

  /// No description provided for @adminUsersDriverUnavailableLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indisponível'**
  String get adminUsersDriverUnavailableLabel;

  /// No description provided for @adminFleetTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Frota'**
  String get adminFleetTitle;

  /// No description provided for @adminFleetDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhe veículos, estado e disponibilidade.'**
  String get adminFleetDescription;

  /// No description provided for @adminFleetHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gestão de viaturas e capacidade.'**
  String get adminFleetHeadline;

  /// No description provided for @adminFleetPrimaryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar viatura'**
  String get adminFleetPrimaryAction;

  /// No description provided for @adminFleetListTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viaturas registadas'**
  String get adminFleetListTitle;

  /// No description provided for @adminFleetEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viaturas registadas.'**
  String get adminFleetEmptyTitle;

  /// No description provided for @adminFleetEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicione a primeira viatura para começar.'**
  String get adminFleetEmptyDescription;

  /// No description provided for @adminFleetLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar viaturas...'**
  String get adminFleetLoadingMessage;

  /// No description provided for @adminFleetLoadErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as viaturas.'**
  String get adminFleetLoadErrorTitle;

  /// No description provided for @adminFleetLoadErrorAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get adminFleetLoadErrorAction;

  /// No description provided for @adminFleetCreateTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nova viatura'**
  String get adminFleetCreateTitle;

  /// No description provided for @adminFleetEditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar viatura'**
  String get adminFleetEditTitle;

  /// No description provided for @adminFleetPlateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Matrícula'**
  String get adminFleetPlateLabel;

  /// No description provided for @adminFleetModelLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Modelo'**
  String get adminFleetModelLabel;

  /// No description provided for @adminFleetCapacityLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Capacidade'**
  String get adminFleetCapacityLabel;

  /// No description provided for @adminFleetDefaultTransportLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo de transporte predefinido'**
  String get adminFleetDefaultTransportLabel;

  /// No description provided for @adminFleetDefaultTransportPlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem preferência'**
  String get adminFleetDefaultTransportPlaceholder;

  /// No description provided for @adminFleetNotesLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Notas'**
  String get adminFleetNotesLabel;

  /// No description provided for @adminFleetActiveToggle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura ativa'**
  String get adminFleetActiveToggle;

  /// No description provided for @adminFleetPhotoLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fotografia da viatura'**
  String get adminFleetPhotoLabel;

  /// No description provided for @adminFleetPhotoHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Carregue uma imagem para facilitar a identificação.'**
  String get adminFleetPhotoHelper;

  /// No description provided for @adminFleetPhotoAddAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar fotografia'**
  String get adminFleetPhotoAddAction;

  /// No description provided for @adminFleetPhotoChangeAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alterar fotografia'**
  String get adminFleetPhotoChangeAction;

  /// No description provided for @adminFleetCreateAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Criar viatura'**
  String get adminFleetCreateAction;

  /// No description provided for @adminFleetSaveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar alterações'**
  String get adminFleetSaveAction;

  /// No description provided for @adminFleetMissingFieldsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha matrícula, modelo e capacidade.'**
  String get adminFleetMissingFieldsError;

  /// No description provided for @adminFleetRequestFailedError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar. Tente novamente.'**
  String get adminFleetRequestFailedError;

  /// No description provided for @adminFleetCreateSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura criada.'**
  String get adminFleetCreateSuccess;

  /// No description provided for @adminFleetUpdateSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura atualizada.'**
  String get adminFleetUpdateSuccess;

  /// No description provided for @adminFleetDeleteSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura removida.'**
  String get adminFleetDeleteSuccess;

  /// No description provided for @adminFleetDeleteAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Apagar viatura'**
  String get adminFleetDeleteAction;

  /// No description provided for @adminFleetDeleteTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Remover viatura'**
  String get adminFleetDeleteTitle;

  /// No description provided for @adminFleetDeleteDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tem a certeza de que pretende remover esta viatura?'**
  String get adminFleetDeleteDescription;

  /// No description provided for @adminFleetDeleteCancel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get adminFleetDeleteCancel;

  /// No description provided for @adminFleetDeleteConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Remover'**
  String get adminFleetDeleteConfirm;

  /// No description provided for @adminFleetActiveLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ativa'**
  String get adminFleetActiveLabel;

  /// No description provided for @adminFleetInactiveLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Inativa'**
  String get adminFleetInactiveLabel;

  /// No description provided for @adminTariffsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifários'**
  String get adminTariffsTitle;

  /// No description provided for @adminTariffsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Defina preços, regras e ajustes sazonais.'**
  String get adminTariffsDescription;

  /// No description provided for @adminTariffsBaseSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifas base'**
  String get adminTariffsBaseSectionTitle;

  /// No description provided for @adminTariffsBaseSectionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Defina os valores base cobrados na viagem.'**
  String get adminTariffsBaseSectionDescription;

  /// No description provided for @adminTariffsBaseFeeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço mínimo da viagem'**
  String get adminTariffsBaseFeeLabel;

  /// No description provided for @adminTariffsDistanceTiersSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faixas de preço por km'**
  String get adminTariffsDistanceTiersSectionTitle;

  /// No description provided for @adminTariffsDistanceTiersSectionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configure entre 1 e 5 faixas contínuas. O fim da última faixa é aberto.'**
  String get adminTariffsDistanceTiersSectionDescription;

  /// No description provided for @adminTariffsDistanceTierCountLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Número de faixas'**
  String get adminTariffsDistanceTierCountLabel;

  /// No description provided for @adminTariffsDistanceTierEndKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fim da faixa (km)'**
  String get adminTariffsDistanceTierEndKmLabel;

  /// No description provided for @adminTariffsDistanceTierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faixa {index}'**
  String adminTariffsDistanceTierLabel(Object index);

  /// No description provided for @adminTariffsDistanceTierStartHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Início da faixa: {startKm} km'**
  String adminTariffsDistanceTierStartHint(Object startKm);

  /// No description provided for @adminTariffsDistanceTierOpenRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faixa aberta a partir de {startKm} km'**
  String adminTariffsDistanceTierOpenRange(Object startKm);

  /// No description provided for @adminTariffsDistanceTierLockedNote.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha primeiro a faixa anterior.'**
  String get adminTariffsDistanceTierLockedNote;

  /// No description provided for @adminTariffsDistanceTierLockedSemantics.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faixa bloqueada. Preencha primeiro a faixa anterior.'**
  String get adminTariffsDistanceTierLockedSemantics;

  /// No description provided for @adminTariffsDistanceTierBlockedMissingSingle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Falta: {fields}'**
  String adminTariffsDistanceTierBlockedMissingSingle(Object fields);

  /// No description provided for @adminTariffsDistanceTierBlockedMissingMultiple.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faltam: {fields}'**
  String adminTariffsDistanceTierBlockedMissingMultiple(Object fields);

  /// No description provided for @adminTariffsDistanceTierBlockedInvalid.
  ///
  /// In pt_PT, this message translates to:
  /// **'Corrija: {fields}'**
  String adminTariffsDistanceTierBlockedInvalid(Object fields);

  /// No description provided for @adminTariffsDistanceTierBlockedMixed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Complete/corrija: {fields}'**
  String adminTariffsDistanceTierBlockedMixed(Object fields);

  /// No description provided for @adminTariffsDistanceTierBlockedTapError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Complete a faixa anterior para continuar.'**
  String get adminTariffsDistanceTierBlockedTapError;

  /// No description provided for @adminTariffsPerKmFeeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço por km'**
  String get adminTariffsPerKmFeeLabel;

  /// No description provided for @adminTariffsPerWaitMinFeeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço por minuto de espera'**
  String get adminTariffsPerWaitMinFeeLabel;

  /// No description provided for @adminTariffsPenaltySectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxas de penalização'**
  String get adminTariffsPenaltySectionTitle;

  /// No description provided for @adminTariffsPenaltySectionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configure taxas para cancelamentos e faltas.'**
  String get adminTariffsPenaltySectionDescription;

  /// No description provided for @adminTariffsPenaltyLateCancellationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento tardio'**
  String get adminTariffsPenaltyLateCancellationLabel;

  /// No description provided for @adminTariffsPenaltyNoShowLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não comparência'**
  String get adminTariffsPenaltyNoShowLabel;

  /// No description provided for @adminTariffsCurrencyMismatchError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifário com moedas inconsistentes. Sem conversão cambial, a edição requer moeda única.'**
  String get adminTariffsCurrencyMismatchError;

  /// No description provided for @adminTariffsMultiplierSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicadores dinâmicos'**
  String get adminTariffsMultiplierSectionTitle;

  /// No description provided for @adminTariffsMultiplierSectionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'No início da viagem, o multiplicador do transporte acumula com a faixa horária e com o feriado quando ambos coincidirem. Na faixa horária pode definir até 5 períodos sem sobreposição.'**
  String get adminTariffsMultiplierSectionDescription;

  /// No description provided for @adminTariffsTimeRangeMultiplierTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por faixa horária'**
  String get adminTariffsTimeRangeMultiplierTitle;

  /// No description provided for @adminTariffsTimeRangeStartLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora de início'**
  String get adminTariffsTimeRangeStartLabel;

  /// No description provided for @adminTariffsTimeRangeEndLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora de fim'**
  String get adminTariffsTimeRangeEndLabel;

  /// No description provided for @adminTariffsTimeRangeMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicador'**
  String get adminTariffsTimeRangeMultiplierLabel;

  /// No description provided for @adminTariffsTimeRangeEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem períodos horários definidos.'**
  String get adminTariffsTimeRangeEmpty;

  /// No description provided for @adminTariffsTimeRangeAddPeriod.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar período'**
  String get adminTariffsTimeRangeAddPeriod;

  /// No description provided for @adminTariffsTimeRangeRemovePeriod.
  ///
  /// In pt_PT, this message translates to:
  /// **'Remover'**
  String get adminTariffsTimeRangeRemovePeriod;

  /// No description provided for @adminTariffsTimeRangePeriodLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Período {index}'**
  String adminTariffsTimeRangePeriodLabel(Object index);

  /// No description provided for @adminTariffsTimeRangeMaxPeriodsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Só pode definir até 5 períodos horários.'**
  String get adminTariffsTimeRangeMaxPeriodsError;

  /// No description provided for @adminTariffsTimeRangeLegacyOverflowError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Existem mais de {maxPeriods} períodos guardados. Remova períodos para guardar.'**
  String adminTariffsTimeRangeLegacyOverflowError(Object maxPeriods);

  /// No description provided for @adminTariffsTimeRangeMissingPeriodsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicione pelo menos um período horário.'**
  String get adminTariffsTimeRangeMissingPeriodsError;

  /// No description provided for @adminTariffsTimeRangeInvalidPeriodError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Defina horas válidas (início e fim diferentes).'**
  String get adminTariffsTimeRangeInvalidPeriodError;

  /// No description provided for @adminTariffsTimeRangeInvalidMultiplierError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicador inválido. Use um valor entre 0,50 e 3,00.'**
  String get adminTariffsTimeRangeInvalidMultiplierError;

  /// No description provided for @adminTariffsTimeRangeOverlapError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os períodos horários não podem sobrepor-se.'**
  String get adminTariffsTimeRangeOverlapError;

  /// No description provided for @adminTariffsHolidayMultiplierTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Feriados'**
  String get adminTariffsHolidayMultiplierTitle;

  /// No description provided for @adminTariffsHolidayMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Multiplicador'**
  String get adminTariffsHolidayMultiplierLabel;

  /// No description provided for @adminTariffsHolidayEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem feriados definidos.'**
  String get adminTariffsHolidayEmpty;

  /// No description provided for @adminTariffsHolidayAddDate.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar data'**
  String get adminTariffsHolidayAddDate;

  /// No description provided for @adminTariffsSaveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar tarifário'**
  String get adminTariffsSaveAction;

  /// No description provided for @adminTariffsSaveSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifário atualizado.'**
  String get adminTariffsSaveSuccess;

  /// No description provided for @adminTariffsSaveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar. Tente novamente.'**
  String get adminTariffsSaveError;

  /// No description provided for @adminTariffsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o tarifário.'**
  String get adminTariffsLoadError;

  /// No description provided for @adminTariffsInvalidSchemaError.
  ///
  /// In pt_PT, this message translates to:
  /// **'O tarifário guardado tem um formato antigo. Atualize o documento Firestore de tarifas para continuar.'**
  String get adminTariffsInvalidSchemaError;

  /// No description provided for @adminTariffsMissingFieldsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha todos os valores numéricos.'**
  String get adminTariffsMissingFieldsError;

  /// No description provided for @adminBalancesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldos'**
  String get adminBalancesTitle;

  /// No description provided for @adminBalancesHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldos de clientes'**
  String get adminBalancesHeadline;

  /// No description provided for @adminBalancesDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Controle saldos, limites e operações pendentes.'**
  String get adminBalancesDescription;

  /// No description provided for @adminBalancesListTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Clientes'**
  String get adminBalancesListTitle;

  /// No description provided for @adminBalancesLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar saldos...'**
  String get adminBalancesLoadingMessage;

  /// No description provided for @adminBalancesEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem saldos disponíveis'**
  String get adminBalancesEmptyTitle;

  /// No description provided for @adminBalancesEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem clientes com saldo registado.'**
  String get adminBalancesEmptyDescription;

  /// No description provided for @adminBalancesLoadErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os saldos.'**
  String get adminBalancesLoadErrorTitle;

  /// No description provided for @adminBalancesLoadErrorAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get adminBalancesLoadErrorAction;

  /// No description provided for @adminBalancesCurrentBalance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo atual'**
  String get adminBalancesCurrentBalance;

  /// No description provided for @adminBalancesDebtLimit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de dívida'**
  String get adminBalancesDebtLimit;

  /// No description provided for @adminBalancesAdjustAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajustar saldo'**
  String get adminBalancesAdjustAction;

  /// No description provided for @adminBalancesAdjustTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste manual de saldo'**
  String get adminBalancesAdjustTitle;

  /// No description provided for @adminBalancesAdjustAmountLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Valor'**
  String get adminBalancesAdjustAmountLabel;

  /// No description provided for @adminBalancesAdjustAmountHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ex.: 25,00'**
  String get adminBalancesAdjustAmountHint;

  /// No description provided for @adminBalancesAdjustReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get adminBalancesAdjustReasonLabel;

  /// No description provided for @adminBalancesAdjustReasonHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indique o motivo do ajuste'**
  String get adminBalancesAdjustReasonHint;

  /// No description provided for @adminBalancesAdjustSubmitting.
  ///
  /// In pt_PT, this message translates to:
  /// **'A registar...'**
  String get adminBalancesAdjustSubmitting;

  /// No description provided for @adminBalancesAdjustConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar ajuste'**
  String get adminBalancesAdjustConfirm;

  /// No description provided for @adminBalancesAdjustCredit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Crédito'**
  String get adminBalancesAdjustCredit;

  /// No description provided for @adminBalancesAdjustDebit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Débito'**
  String get adminBalancesAdjustDebit;

  /// No description provided for @adminBalancesAnonymousClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente sem nome'**
  String get adminBalancesAnonymousClient;

  /// No description provided for @adminBalancesAdjustSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste registado.'**
  String get adminBalancesAdjustSuccess;

  /// No description provided for @adminBalancesAdjustMissingFields.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indique o valor e o motivo do ajuste.'**
  String get adminBalancesAdjustMissingFields;

  /// No description provided for @adminBalancesAdjustInvalidAmount.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza um valor válido.'**
  String get adminBalancesAdjustInvalidAmount;

  /// No description provided for @adminBalancesAdjustMissingFx.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração cambial indisponível para converter para EUR.'**
  String get adminBalancesAdjustMissingFx;

  /// No description provided for @adminBalancesAdjustMissingAdmin.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sessão de administrador indisponível.'**
  String get adminBalancesAdjustMissingAdmin;

  /// No description provided for @adminBalancesAdjustRequestFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível registar o ajuste.'**
  String get adminBalancesAdjustRequestFailed;

  /// No description provided for @adminBalancesAdjustEurEquivalentUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'≈ EUR indisponível'**
  String get adminBalancesAdjustEurEquivalentUnknown;

  /// No description provided for @adminBalancesAdjustEurEquivalentValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'≈ {equivalent}'**
  String adminBalancesAdjustEurEquivalentValue(Object equivalent);

  /// No description provided for @adminCurrencySettingsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração cambial'**
  String get adminCurrencySettingsTitle;

  /// No description provided for @adminCurrencySettingsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Defina as taxas FX usadas pela visualização em CVE e USD.'**
  String get adminCurrencySettingsDescription;

  /// No description provided for @adminCurrencySettingsHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxas de conversão'**
  String get adminCurrencySettingsHeadline;

  /// No description provided for @adminCurrencySettingsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a configuração cambial.'**
  String get adminCurrencySettingsLoadError;

  /// No description provided for @adminCurrencySettingsMissingConfigWarning.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração cambial em falta. A app usa EUR como fallback até guardar taxas válidas.'**
  String get adminCurrencySettingsMissingConfigWarning;

  /// No description provided for @adminCurrencySettingsInvalidConfigWarning.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração cambial inválida. A app usa EUR como fallback até corrigir as taxas.'**
  String get adminCurrencySettingsInvalidConfigWarning;

  /// No description provided for @adminCurrencySettingsCveToEurLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'1 CVE = X EUR'**
  String get adminCurrencySettingsCveToEurLabel;

  /// No description provided for @adminCurrencySettingsCveToUsdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'1 CVE = Y USD'**
  String get adminCurrencySettingsCveToUsdLabel;

  /// No description provided for @adminCurrencySettingsEurToCveHelperPrefix.
  ///
  /// In pt_PT, this message translates to:
  /// **'1 EUR ≈'**
  String get adminCurrencySettingsEurToCveHelperPrefix;

  /// No description provided for @adminCurrencySettingsUsdToCveHelperPrefix.
  ///
  /// In pt_PT, this message translates to:
  /// **'1 USD ≈'**
  String get adminCurrencySettingsUsdToCveHelperPrefix;

  /// No description provided for @adminCurrencySettingsLastUpdatedUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última atualização indisponível.'**
  String get adminCurrencySettingsLastUpdatedUnknown;

  /// No description provided for @adminCurrencySettingsLastUpdated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última atualização: {dateLabel} por {updatedBy}'**
  String adminCurrencySettingsLastUpdated(Object dateLabel, Object updatedBy);

  /// No description provided for @adminCurrencySettingsValidationInvalid.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha valores numéricos válidos para as taxas.'**
  String get adminCurrencySettingsValidationInvalid;

  /// No description provided for @adminCurrencySettingsValidationRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'As taxas devem ser positivas e menores que 1.'**
  String get adminCurrencySettingsValidationRange;

  /// No description provided for @adminCurrencySettingsValidationMissingAdmin.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível identificar o administrador autenticado.'**
  String get adminCurrencySettingsValidationMissingAdmin;

  /// No description provided for @adminCurrencySettingsSaveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar taxas'**
  String get adminCurrencySettingsSaveAction;

  /// No description provided for @adminCurrencySettingsSaving.
  ///
  /// In pt_PT, this message translates to:
  /// **'A guardar...'**
  String get adminCurrencySettingsSaving;

  /// No description provided for @adminCurrencySettingsSaveSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxas cambiais guardadas com sucesso.'**
  String get adminCurrencySettingsSaveSuccess;

  /// No description provided for @adminCurrencySettingsSaveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar as taxas cambiais.'**
  String get adminCurrencySettingsSaveError;

  /// No description provided for @adminReportsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Relatórios'**
  String get adminReportsTitle;

  /// No description provided for @adminReportsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Analise métricas de operação e desempenho.'**
  String get adminReportsDescription;

  /// No description provided for @adminReportsTabSummary.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo'**
  String get adminReportsTabSummary;

  /// No description provided for @adminReportsTabTripExplorer.
  ///
  /// In pt_PT, this message translates to:
  /// **'Explorador de viagens'**
  String get adminReportsTabTripExplorer;

  /// No description provided for @adminReportsTabClientStatement.
  ///
  /// In pt_PT, this message translates to:
  /// **'Extrato do cliente'**
  String get adminReportsTabClientStatement;

  /// No description provided for @adminAuditLogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Registo de auditoria'**
  String get adminAuditLogTitle;

  /// No description provided for @adminAuditLogHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Histórico de ajustes'**
  String get adminAuditLogHeadline;

  /// No description provided for @adminAuditLogDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Consulte eventos críticos e histórico de ações.'**
  String get adminAuditLogDescription;

  /// No description provided for @adminAuditLogLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar registos...'**
  String get adminAuditLogLoadingMessage;

  /// No description provided for @adminAuditLogEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem registos'**
  String get adminAuditLogEmptyTitle;

  /// No description provided for @adminAuditLogEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem ajustes registados.'**
  String get adminAuditLogEmptyDescription;

  /// No description provided for @adminAuditLogLoadErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a auditoria.'**
  String get adminAuditLogLoadErrorTitle;

  /// No description provided for @adminAuditLogLoadErrorAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get adminAuditLogLoadErrorAction;

  /// No description provided for @adminAuditLogCreditLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Crédito'**
  String get adminAuditLogCreditLabel;

  /// No description provided for @adminAuditLogDebitLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Débito'**
  String get adminAuditLogDebitLabel;

  /// No description provided for @adminAuditLogAdminLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Administrador'**
  String get adminAuditLogAdminLabel;

  /// No description provided for @adminAuditLogTimestampUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora indisponível'**
  String get adminAuditLogTimestampUnavailable;

  /// No description provided for @adminAuditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Auditoria'**
  String get adminAuditTitle;

  /// No description provided for @adminAuditHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Auditoria de ações'**
  String get adminAuditHeadline;

  /// No description provided for @adminAuditDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veja quem ajustou saldos e tarifas, com detalhe antes e depois.'**
  String get adminAuditDescription;

  /// No description provided for @adminAuditFiltersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtros'**
  String get adminAuditFiltersTitle;

  /// No description provided for @adminAuditFiltersActionTypeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo de ação'**
  String get adminAuditFiltersActionTypeLabel;

  /// No description provided for @adminAuditFiltersActionTypeAll.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todas as ações'**
  String get adminAuditFiltersActionTypeAll;

  /// No description provided for @adminAuditFiltersActionTypeBalance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajustes de saldo'**
  String get adminAuditFiltersActionTypeBalance;

  /// No description provided for @adminAuditFiltersActionTypeTariff.
  ///
  /// In pt_PT, this message translates to:
  /// **'Edições de tarifa'**
  String get adminAuditFiltersActionTypeTariff;

  /// No description provided for @adminAuditFiltersActionTypeSurcharge.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sobretaxas de viagem'**
  String get adminAuditFiltersActionTypeSurcharge;

  /// No description provided for @adminAuditFiltersDateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Intervalo de datas'**
  String get adminAuditFiltersDateLabel;

  /// No description provided for @adminAuditFiltersDateConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplicar'**
  String get adminAuditFiltersDateConfirm;

  /// No description provided for @adminAuditFiltersDateCancel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get adminAuditFiltersDateCancel;

  /// No description provided for @adminAuditFiltersAdminLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Email do administrador'**
  String get adminAuditFiltersAdminLabel;

  /// No description provided for @adminAuditFiltersAdminHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Email do administrador'**
  String get adminAuditFiltersAdminHint;

  /// No description provided for @adminAuditResultsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Registos'**
  String get adminAuditResultsTitle;

  /// No description provided for @adminAuditLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar auditoria...'**
  String get adminAuditLoadingMessage;

  /// No description provided for @adminAuditEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem registos'**
  String get adminAuditEmptyTitle;

  /// No description provided for @adminAuditEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem ações no período selecionado.'**
  String get adminAuditEmptyDescription;

  /// No description provided for @adminAuditErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a auditoria.'**
  String get adminAuditErrorTitle;

  /// No description provided for @adminAuditErrorAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get adminAuditErrorAction;

  /// No description provided for @adminAuditActionBalanceAdjustment.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste de saldo'**
  String get adminAuditActionBalanceAdjustment;

  /// No description provided for @adminAuditActionTariffEdit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Edição de tarifa'**
  String get adminAuditActionTariffEdit;

  /// No description provided for @adminAuditActionTripSurcharge.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sobretaxa de viagem'**
  String get adminAuditActionTripSurcharge;

  /// No description provided for @adminAuditDetailTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhe de auditoria'**
  String get adminAuditDetailTitle;

  /// No description provided for @adminAuditDetailSectionAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo da ação'**
  String get adminAuditDetailSectionAction;

  /// No description provided for @adminAuditDetailSectionReason.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get adminAuditDetailSectionReason;

  /// No description provided for @adminAuditDetailSectionValues.
  ///
  /// In pt_PT, this message translates to:
  /// **'Antes e depois'**
  String get adminAuditDetailSectionValues;

  /// No description provided for @adminAuditDetailFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Campo'**
  String get adminAuditDetailFieldLabel;

  /// No description provided for @adminAuditDetailBeforeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Antes'**
  String get adminAuditDetailBeforeLabel;

  /// No description provided for @adminAuditDetailAfterLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Depois'**
  String get adminAuditDetailAfterLabel;

  /// No description provided for @adminAuditDetailNoValues.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem valores para apresentar.'**
  String get adminAuditDetailNoValues;

  /// No description provided for @adminAuditDetailAdminLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Administrador'**
  String get adminAuditDetailAdminLabel;

  /// No description provided for @adminAuditDetailDateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data'**
  String get adminAuditDetailDateLabel;

  /// No description provided for @adminAuditDetailSubjectLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alvo'**
  String get adminAuditDetailSubjectLabel;

  /// No description provided for @adminAuditDetailReasonUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo não indicado.'**
  String get adminAuditDetailReasonUnavailable;

  /// No description provided for @adminAuditAdminLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Administrador'**
  String get adminAuditAdminLabel;

  /// No description provided for @adminAuditSubjectLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alvo'**
  String get adminAuditSubjectLabel;

  /// No description provided for @adminAuditTimestampUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora indisponível'**
  String get adminAuditTimestampUnavailable;

  /// No description provided for @adminAuditFieldBalance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo'**
  String get adminAuditFieldBalance;

  /// No description provided for @adminAuditFieldDebtLimit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de dívida'**
  String get adminAuditFieldDebtLimit;

  /// No description provided for @adminAuditFieldBaseFare.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa base'**
  String get adminAuditFieldBaseFare;

  /// No description provided for @adminAuditFieldPerKm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço por km'**
  String get adminAuditFieldPerKm;

  /// No description provided for @adminAuditFieldPerWaitMinute.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço por minuto de espera'**
  String get adminAuditFieldPerWaitMinute;

  /// No description provided for @adminAuditFieldDistanceTiers.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faixas de preço por km'**
  String get adminAuditFieldDistanceTiers;

  /// No description provided for @adminAuditFieldLateCancellation.
  ///
  /// In pt_PT, this message translates to:
  /// **'Penalização por cancelamento tardio'**
  String get adminAuditFieldLateCancellation;

  /// No description provided for @adminAuditFieldNoShow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Penalização por não comparência'**
  String get adminAuditFieldNoShow;

  /// No description provided for @adminAuditFieldMultiplierRules.
  ///
  /// In pt_PT, this message translates to:
  /// **'Regras de multiplicador'**
  String get adminAuditFieldMultiplierRules;

  /// No description provided for @adminAuditFieldTripSurchargeStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado da sobretaxa'**
  String get adminAuditFieldTripSurchargeStatus;

  /// No description provided for @adminAuditFieldTripSurchargeAmount.
  ///
  /// In pt_PT, this message translates to:
  /// **'Valor da sobretaxa'**
  String get adminAuditFieldTripSurchargeAmount;

  /// No description provided for @adminAuditTripSurchargeStatusRequested.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pendente'**
  String get adminAuditTripSurchargeStatusRequested;

  /// No description provided for @adminAuditTripSurchargeStatusApproved.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aprovada'**
  String get adminAuditTripSurchargeStatusApproved;

  /// No description provided for @adminAuditTripSurchargeStatusRejected.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rejeitada'**
  String get adminAuditTripSurchargeStatusRejected;

  /// No description provided for @adminAuditTripSurchargeStatusNone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem sobretaxa'**
  String get adminAuditTripSurchargeStatusNone;

  /// No description provided for @welcomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bem-vindo.'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Faça login para continuar a planear as suas viagens.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeLoginCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Entrar'**
  String get welcomeLoginCta;

  /// No description provided for @onboardingRequestTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Peça viagens em segundos.'**
  String get onboardingRequestTripsTitle;

  /// No description provided for @onboardingRequestTripsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Solicite deslocações com detalhes claros e veja o estado de cada pedido.'**
  String get onboardingRequestTripsDescription;

  /// No description provided for @onboardingTrackDriverTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhe o motorista.'**
  String get onboardingTrackDriverTitle;

  /// No description provided for @onboardingTrackDriverDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Siga o percurso em tempo real para saber quando o motorista chega.'**
  String get onboardingTrackDriverDescription;

  /// No description provided for @onboardingBalanceTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo interno sempre visível.'**
  String get onboardingBalanceTitle;

  /// No description provided for @onboardingBalanceDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Controle o saldo disponível e prepare-se para as próximas viagens.'**
  String get onboardingBalanceDescription;

  /// No description provided for @onboardingBackCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Voltar'**
  String get onboardingBackCta;

  /// No description provided for @onboardingNextCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Seguinte'**
  String get onboardingNextCta;

  /// No description provided for @onboardingFinishCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Começar'**
  String get onboardingFinishCta;

  /// No description provided for @onboardingLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A preparar o onboarding...'**
  String get onboardingLoadingMessage;

  /// No description provided for @onboardingErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível abrir o onboarding.'**
  String get onboardingErrorTitle;

  /// No description provided for @onboardingErrorDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Verifique a ligação e tente novamente.'**
  String get onboardingErrorDescription;

  /// No description provided for @onboardingErrorRetry.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get onboardingErrorRetry;

  /// No description provided for @settingsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Definições'**
  String get settingsTitle;

  /// No description provided for @settingsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste preferências e mantenha a app pronta para si.'**
  String get settingsDescription;

  /// No description provided for @settingsCurrencySectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Moeda de visualização'**
  String get settingsCurrencySectionTitle;

  /// No description provided for @settingsCurrencySectionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha em que moeda pretende ver os valores na app.'**
  String get settingsCurrencySectionDescription;

  /// No description provided for @settingsCurrencyCve.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escudo cabo-verdiano (CVE)'**
  String get settingsCurrencyCve;

  /// No description provided for @settingsCurrencyEur.
  ///
  /// In pt_PT, this message translates to:
  /// **'Euro (€)'**
  String get settingsCurrencyEur;

  /// No description provided for @settingsCurrencyUsd.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dólar dos EUA (US\$)'**
  String get settingsCurrencyUsd;

  /// No description provided for @settingsLanguageSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Idioma'**
  String get settingsLanguageSectionTitle;

  /// No description provided for @settingsLanguageSectionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha o idioma da aplicação. Pode repor para o idioma do dispositivo a qualquer momento.'**
  String get settingsLanguageSectionDescription;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In pt_PT, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguagePortuguesePortugal.
  ///
  /// In pt_PT, this message translates to:
  /// **'Português (Portugal)'**
  String get settingsLanguagePortuguesePortugal;

  /// No description provided for @settingsLanguageSpanish.
  ///
  /// In pt_PT, this message translates to:
  /// **'Español'**
  String get settingsLanguageSpanish;

  /// No description provided for @settingsLanguageFollowingDevice.
  ///
  /// In pt_PT, this message translates to:
  /// **'A seguir o idioma do dispositivo: {language}.'**
  String settingsLanguageFollowingDevice(Object language);

  /// No description provided for @settingsLanguageManualOverride.
  ///
  /// In pt_PT, this message translates to:
  /// **'Idioma definido manualmente: {language}.'**
  String settingsLanguageManualOverride(Object language);

  /// No description provided for @settingsLanguageResetToDeviceAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Repor para idioma do dispositivo'**
  String get settingsLanguageResetToDeviceAction;

  /// No description provided for @settingsLanguageResetToDeviceDone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Idioma reposto para o do dispositivo.'**
  String get settingsLanguageResetToDeviceDone;

  /// No description provided for @settingsAccountSection.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conta'**
  String get settingsAccountSection;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar sessão'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tem a certeza de que pretende terminar sessão?'**
  String get settingsSignOutDescription;

  /// No description provided for @settingsSignOutCancel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get settingsSignOutCancel;

  /// No description provided for @settingsSignOutAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar sessão'**
  String get settingsSignOutAction;

  /// No description provided for @settingsSignOutLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A terminar sessão...'**
  String get settingsSignOutLoading;

  /// No description provided for @settingsSignOutError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível terminar sessão. Tente novamente.'**
  String get settingsSignOutError;

  /// No description provided for @settingsDeveloperSection.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ferramentas de desenvolvimento'**
  String get settingsDeveloperSection;

  /// No description provided for @settingsDriverLocationSimulationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Simulação de localização (demo)'**
  String get settingsDriverLocationSimulationTitle;

  /// No description provided for @settingsDriverLocationSimulationDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Disponível apenas em ambiente de desenvolvimento. No dispositivo do motorista, publica movimento simulado em direção à recolha na viagem ativa, sem marcar chegada automaticamente.'**
  String get settingsDriverLocationSimulationDescription;

  /// No description provided for @settingsDriverLocationSimulationSwitchLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Simular movimento do motorista'**
  String get settingsDriverLocationSimulationSwitchLabel;

  /// No description provided for @settingsResetOnboarding.
  ///
  /// In pt_PT, this message translates to:
  /// **'Repor onboarding'**
  String get settingsResetOnboarding;

  /// No description provided for @settingsResetDone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Onboarding reposto.'**
  String get settingsResetDone;

  /// No description provided for @loginTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Iniciar sessão'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceda à sua conta para continuar.'**
  String get loginSubtitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Palavra-passe'**
  String get loginPasswordLabel;

  /// No description provided for @loginSubmit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Entrar'**
  String get loginSubmit;

  /// No description provided for @loginLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A iniciar sessão...'**
  String get loginLoading;

  /// No description provided for @loginForgotPassword.
  ///
  /// In pt_PT, this message translates to:
  /// **'Esqueceu-se da palavra-passe?'**
  String get loginForgotPassword;

  /// No description provided for @loginErrorMissingFields.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha o email e a palavra-passe para continuar.'**
  String get loginErrorMissingFields;

  /// No description provided for @loginErrorGeneric.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível iniciar sessão. Tente novamente.'**
  String get loginErrorGeneric;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recuperar palavra-passe'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza o seu email para receber o link de reposição.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordEmailLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Email'**
  String get forgotPasswordEmailLabel;

  /// No description provided for @forgotPasswordSubmit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Enviar link de reposição'**
  String get forgotPasswordSubmit;

  /// No description provided for @forgotPasswordLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A enviar pedido de reposição...'**
  String get forgotPasswordLoading;

  /// No description provided for @forgotPasswordErrorMissingEmail.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indique o seu email para continuar.'**
  String get forgotPasswordErrorMissingEmail;

  /// No description provided for @forgotPasswordErrorGeneric.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível enviar o pedido. Tente novamente.'**
  String get forgotPasswordErrorGeneric;

  /// No description provided for @chatSendMessageFailedError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível enviar a mensagem.'**
  String get chatSendMessageFailedError;

  /// No description provided for @forgotPasswordRequestSentNotice.
  ///
  /// In pt_PT, this message translates to:
  /// **'Se o email existir, enviámos um link para repor a palavra-passe.'**
  String get forgotPasswordRequestSentNotice;

  /// No description provided for @clientTripCurrentTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem em curso'**
  String get clientTripCurrentTitle;

  /// No description provided for @clientTripCurrentEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem ativa'**
  String get clientTripCurrentEmptyTitle;

  /// No description provided for @clientTripCurrentEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Assim que iniciares uma viagem, vais poder acompanhá-la aqui.'**
  String get clientTripCurrentEmptyDescription;

  /// No description provided for @clientTripCurrentContactDriverButton.
  ///
  /// In pt_PT, this message translates to:
  /// **'Contactar motorista'**
  String get clientTripCurrentContactDriverButton;

  /// No description provided for @clientTripCurrentDetailsAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhes da viagem'**
  String get clientTripCurrentDetailsAction;

  /// No description provided for @clientTripCurrentContactDriverTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Contacto do motorista'**
  String get clientTripCurrentContactDriverTitle;

  /// No description provided for @clientTripCurrentContactDriverPhone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Podes ligar para {phone}.'**
  String clientTripCurrentContactDriverPhone(Object phone);

  /// No description provided for @clientTripCurrentContactDriverUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Telefone não disponível.'**
  String get clientTripCurrentContactDriverUnavailable;

  /// No description provided for @clientTripCurrentContactDriverClose.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fechar'**
  String get clientTripCurrentContactDriverClose;

  /// No description provided for @clientTripCurrentPickupRouteTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rota até à recolha'**
  String get clientTripCurrentPickupRouteTitle;

  /// No description provided for @clientTripCurrentDestinationRouteTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rota até ao destino'**
  String get clientTripCurrentDestinationRouteTitle;

  /// No description provided for @clientTripCurrentPickupEtaLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'ETA'**
  String get clientTripCurrentPickupEtaLabel;

  /// No description provided for @clientTripCurrentPickupDistanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância restante'**
  String get clientTripCurrentPickupDistanceLabel;

  /// No description provided for @clientTripCurrentRouteLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A calcular'**
  String get clientTripCurrentRouteLoading;

  /// No description provided for @clientTripCurrentRouteUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indisponível'**
  String get clientTripCurrentRouteUnavailable;

  /// No description provided for @clientTripEtaPickupReady.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chega em {minutes} min'**
  String clientTripEtaPickupReady(Object minutes);

  /// No description provided for @clientTripEtaPickupLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A calcular chegada…'**
  String get clientTripEtaPickupLoading;

  /// No description provided for @clientTripEtaPickupUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegada indisponível'**
  String get clientTripEtaPickupUnavailable;

  /// No description provided for @clientTripEtaDestinationReady.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino em {minutes} min'**
  String clientTripEtaDestinationReady(Object minutes);

  /// No description provided for @clientTripEtaDestinationLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A calcular chegada ao destino…'**
  String get clientTripEtaDestinationLoading;

  /// No description provided for @clientTripEtaDestinationUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegada ao destino indisponível'**
  String get clientTripEtaDestinationUnavailable;

  /// No description provided for @clientTripCurrentDriverInfoTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista e viatura'**
  String get clientTripCurrentDriverInfoTitle;

  /// No description provided for @clientTripCurrentDriverInfoUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por confirmar'**
  String get clientTripCurrentDriverInfoUnavailable;

  /// No description provided for @clientTripCurrentDriverName.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista: {name}'**
  String clientTripCurrentDriverName(Object name);

  /// No description provided for @clientTripCurrentVehicleName.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo: {vehicle}'**
  String clientTripCurrentVehicleName(Object vehicle);

  /// No description provided for @clientTripCurrentVehiclePlate.
  ///
  /// In pt_PT, this message translates to:
  /// **'Matrícula: {plate}'**
  String clientTripCurrentVehiclePlate(Object plate);

  /// No description provided for @clientTripCurrentCancelButton.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get clientTripCurrentCancelButton;

  /// No description provided for @clientTripCurrentCancelUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cancelamento só é possível antes do início da viagem. Podem aplicar-se taxas.'**
  String get clientTripCurrentCancelUnavailable;

  /// No description provided for @clientTripCurrentCancelConfirmTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get clientTripCurrentCancelConfirmTitle;

  /// No description provided for @clientTripCurrentCancelConfirmDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Queres mesmo cancelar esta viagem? Pode aplicar-se uma taxa.'**
  String get clientTripCurrentCancelConfirmDescription;

  /// No description provided for @clientTripCurrentCancelFeeLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A calcular taxa de cancelamento...'**
  String get clientTripCurrentCancelFeeLoading;

  /// No description provided for @clientTripCurrentCancelFeeFree.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem taxa de cancelamento.'**
  String get clientTripCurrentCancelFeeFree;

  /// No description provided for @clientTripCurrentCancelFeeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxa de cancelamento: {fee}'**
  String clientTripCurrentCancelFeeLabel(Object fee);

  /// No description provided for @clientTripCurrentCancelNoShowFeeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Taxa de não comparência: {fee}'**
  String clientTripCurrentCancelNoShowFeeLabel(Object fee);

  /// No description provided for @clientTripCurrentCancelConfirmDismiss.
  ///
  /// In pt_PT, this message translates to:
  /// **'Manter viagem'**
  String get clientTripCurrentCancelConfirmDismiss;

  /// No description provided for @clientTripCurrentCancelConfirmAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get clientTripCurrentCancelConfirmAction;

  /// No description provided for @clientTripCurrentCancelSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem cancelada.'**
  String get clientTripCurrentCancelSuccess;

  /// No description provided for @clientTripCurrentMapMissingKey.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mapa indisponível sem chave Google Maps.'**
  String get clientTripCurrentMapMissingKey;

  /// No description provided for @clientTripCurrentMapLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar rota…'**
  String get clientTripCurrentMapLoadingMessage;

  /// No description provided for @clientTripCurrentMapError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o mapa.'**
  String get clientTripCurrentMapError;

  /// No description provided for @clientTripCurrentDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get clientTripCurrentDriverLabel;

  /// No description provided for @clientTripExtensionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo extra no destino'**
  String get clientTripExtensionTitle;

  /// No description provided for @clientTripExtensionAvailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Podes pedir mais tempo durante a janela ativa.'**
  String get clientTripExtensionAvailable;

  /// No description provided for @clientTripExtensionRequested.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido enviado ao motorista.'**
  String get clientTripExtensionRequested;

  /// No description provided for @clientTripExtensionAccepted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido aceite. O motorista vai aguardar.'**
  String get clientTripExtensionAccepted;

  /// No description provided for @clientTripExtensionDeclined.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido recusado. A viagem será concluída.'**
  String get clientTripExtensionDeclined;

  /// No description provided for @clientTripExtensionExpired.
  ///
  /// In pt_PT, this message translates to:
  /// **'A janela terminou. A viagem será concluída.'**
  String get clientTripExtensionExpired;

  /// No description provided for @clientTripExtensionCountdown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo restante: {time}'**
  String clientTripExtensionCountdown(Object time);

  /// No description provided for @clientTripExtensionRequestButton.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir mais tempo'**
  String get clientTripExtensionRequestButton;

  /// No description provided for @clientTripExtensionRequesting.
  ///
  /// In pt_PT, this message translates to:
  /// **'A enviar pedido...'**
  String get clientTripExtensionRequesting;

  /// No description provided for @clientTripExtensionRequestSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de tempo extra enviado.'**
  String get clientTripExtensionRequestSuccess;

  /// No description provided for @clientTripExtensionRequestError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível pedir tempo extra.'**
  String get clientTripExtensionRequestError;

  /// No description provided for @clientTripSurchargeApprovalTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sobretaxa proposta'**
  String get clientTripSurchargeApprovalTitle;

  /// No description provided for @clientTripSurchargeApprovalDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista propôs uma sobretaxa de {amount} por: {reason}.'**
  String clientTripSurchargeApprovalDescription(Object amount, Object reason);

  /// No description provided for @clientTripSurchargeApprove.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aprovar'**
  String get clientTripSurchargeApprove;

  /// No description provided for @clientTripSurchargeReject.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rejeitar'**
  String get clientTripSurchargeReject;

  /// No description provided for @clientTripSurchargeApprovedSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sobretaxa aprovada.'**
  String get clientTripSurchargeApprovedSuccess;

  /// No description provided for @clientTripSurchargeRejectedSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sobretaxa rejeitada.'**
  String get clientTripSurchargeRejectedSuccess;

  /// No description provided for @clientTripSurchargeResponseError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível responder à sobretaxa.'**
  String get clientTripSurchargeResponseError;

  /// No description provided for @clientTripSurchargeReasonUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo não indicado.'**
  String get clientTripSurchargeReasonUnavailable;

  /// No description provided for @clientTripSurchargeSubmitting.
  ///
  /// In pt_PT, this message translates to:
  /// **'A enviar resposta...'**
  String get clientTripSurchargeSubmitting;

  /// No description provided for @settingsAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configurações'**
  String get settingsAction;

  /// No description provided for @adminReportsHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Relatórios operacionais'**
  String get adminReportsHeadline;

  /// No description provided for @adminReportsFiltersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtros'**
  String get adminReportsFiltersTitle;

  /// No description provided for @adminReportsSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar nos resultados carregados'**
  String get adminReportsSearchHint;

  /// No description provided for @adminReportsTypeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo de relatório'**
  String get adminReportsTypeLabel;

  /// No description provided for @adminReportsTypeClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por cliente'**
  String get adminReportsTypeClient;

  /// No description provided for @adminReportsTypeDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por motorista'**
  String get adminReportsTypeDriver;

  /// No description provided for @adminReportsTypeVehicle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por veículo'**
  String get adminReportsTypeVehicle;

  /// No description provided for @adminReportsTypePeriod.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por período'**
  String get adminReportsTypePeriod;

  /// No description provided for @adminReportsDebtFilterLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado de dívida'**
  String get adminReportsDebtFilterLabel;

  /// No description provided for @adminReportsDebtFilterAll.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todos'**
  String get adminReportsDebtFilterAll;

  /// No description provided for @adminReportsDebtFilterWithDebt.
  ///
  /// In pt_PT, this message translates to:
  /// **'Com dívida'**
  String get adminReportsDebtFilterWithDebt;

  /// No description provided for @adminReportsDebtFilterWithoutDebt.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem dívida'**
  String get adminReportsDebtFilterWithoutDebt;

  /// No description provided for @adminReportsDateRangeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Intervalo de datas'**
  String get adminReportsDateRangeLabel;

  /// No description provided for @adminReportsDateRangeConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplicar'**
  String get adminReportsDateRangeConfirm;

  /// No description provided for @adminReportsDateRangeCancel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get adminReportsDateRangeCancel;

  /// No description provided for @adminReportsClientSearchLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtrar por cliente'**
  String get adminReportsClientSearchLabel;

  /// No description provided for @adminReportsClientSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nome ou identificador do cliente'**
  String get adminReportsClientSearchHint;

  /// No description provided for @adminReportsDriverSearchLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtrar por motorista'**
  String get adminReportsDriverSearchLabel;

  /// No description provided for @adminReportsDriverSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nome do motorista'**
  String get adminReportsDriverSearchHint;

  /// No description provided for @adminReportsVehicleSearchLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtrar por viatura'**
  String get adminReportsVehicleSearchLabel;

  /// No description provided for @adminReportsVehicleSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Modelo ou matrícula'**
  String get adminReportsVehicleSearchHint;

  /// No description provided for @adminReportsContextualFiltersHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alguns filtros são ocultados consoante o tipo de relatório selecionado.'**
  String get adminReportsContextualFiltersHint;

  /// No description provided for @adminReportsResultsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resultados'**
  String get adminReportsResultsTitle;

  /// No description provided for @adminReportsExportAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exportar CSV'**
  String get adminReportsExportAction;

  /// No description provided for @adminReportsExportLoadedAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exportar resultados carregados'**
  String get adminReportsExportLoadedAction;

  /// No description provided for @adminReportsLoadedResultsExportNote.
  ///
  /// In pt_PT, this message translates to:
  /// **'Na fase atual, a exportação inclui apenas os resultados já carregados neste ecrã.'**
  String get adminReportsLoadedResultsExportNote;

  /// No description provided for @adminReportsExportDialogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exportação CSV'**
  String get adminReportsExportDialogTitle;

  /// No description provided for @adminReportsExportDismissAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fechar'**
  String get adminReportsExportDismissAction;

  /// No description provided for @adminReportsExportCopyAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Copiar'**
  String get adminReportsExportCopyAction;

  /// No description provided for @adminReportsExportCopiedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'CSV copiado.'**
  String get adminReportsExportCopiedMessage;

  /// No description provided for @adminReportsExportError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível exportar o relatório.'**
  String get adminReportsExportError;

  /// No description provided for @adminReportsLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar relatório...'**
  String get adminReportsLoadingMessage;

  /// No description provided for @adminReportsEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem dados'**
  String get adminReportsEmptyTitle;

  /// No description provided for @adminReportsEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem viagens no período selecionado.'**
  String get adminReportsEmptyDescription;

  /// No description provided for @adminReportsErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o relatório.'**
  String get adminReportsErrorTitle;

  /// No description provided for @adminReportsErrorAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get adminReportsErrorAction;

  /// No description provided for @adminReportsColumnTrips.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens'**
  String get adminReportsColumnTrips;

  /// No description provided for @adminReportsColumnDuration.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo total'**
  String get adminReportsColumnDuration;

  /// No description provided for @adminReportsColumnDistance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km'**
  String get adminReportsColumnDistance;

  /// No description provided for @adminReportsColumnCost.
  ///
  /// In pt_PT, this message translates to:
  /// **'Custos'**
  String get adminReportsColumnCost;

  /// No description provided for @adminReportsColumnDebt.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dívida'**
  String get adminReportsColumnDebt;

  /// No description provided for @adminReportsColumnClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get adminReportsColumnClient;

  /// No description provided for @adminReportsColumnDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get adminReportsColumnDriver;

  /// No description provided for @adminReportsColumnVehicle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veículo'**
  String get adminReportsColumnVehicle;

  /// No description provided for @adminReportsColumnPeriod.
  ///
  /// In pt_PT, this message translates to:
  /// **'Período'**
  String get adminReportsColumnPeriod;

  /// No description provided for @adminReportsTripExplorerTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Explorador de viagens'**
  String get adminReportsTripExplorerTitle;

  /// No description provided for @adminReportsTripExplorerResultsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens carregadas'**
  String get adminReportsTripExplorerResultsTitle;

  /// No description provided for @adminReportsTripExplorerErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o explorador.'**
  String get adminReportsTripExplorerErrorTitle;

  /// No description provided for @adminReportsTripExplorerEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagens carregadas'**
  String get adminReportsTripExplorerEmptyTitle;

  /// No description provided for @adminReportsTripExplorerEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem viagens nos resultados carregados para estes filtros.'**
  String get adminReportsTripExplorerEmptyDescription;

  /// No description provided for @adminReportsTripExplorerSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar por viagem, cliente, motorista, carro ou morada'**
  String get adminReportsTripExplorerSearchHint;

  /// No description provided for @adminReportsTripExplorerStatusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado da viagem'**
  String get adminReportsTripExplorerStatusLabel;

  /// No description provided for @adminReportsTripExplorerClientHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nome ou ID do cliente'**
  String get adminReportsTripExplorerClientHint;

  /// No description provided for @adminReportsTripExplorerDriverHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nome ou ID do motorista'**
  String get adminReportsTripExplorerDriverHint;

  /// No description provided for @adminReportsTripExplorerVehicleHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Modelo, matrícula ou ID do veículo'**
  String get adminReportsTripExplorerVehicleHint;

  /// No description provided for @adminReportsTripExplorerNoTimestamp.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem data'**
  String get adminReportsTripExplorerNoTimestamp;

  /// No description provided for @adminReportsTripExplorerNoDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motorista'**
  String get adminReportsTripExplorerNoDriver;

  /// No description provided for @adminReportsTripExplorerNoVehicle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem veículo'**
  String get adminReportsTripExplorerNoVehicle;

  /// No description provided for @adminReportsTripExplorerWaitLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Espera'**
  String get adminReportsTripExplorerWaitLabel;

  /// No description provided for @adminReportsLoadedRelationshipsScope.
  ///
  /// In pt_PT, this message translates to:
  /// **'Relações nos resultados carregados'**
  String get adminReportsLoadedRelationshipsScope;

  /// No description provided for @adminReportsGlobalRelationshipsScope.
  ///
  /// In pt_PT, this message translates to:
  /// **'Relações globais'**
  String get adminReportsGlobalRelationshipsScope;

  /// No description provided for @adminReportsRelatedClientsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Clientes relacionados'**
  String get adminReportsRelatedClientsTitle;

  /// No description provided for @adminReportsRelatedDriversTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motoristas relacionados'**
  String get adminReportsRelatedDriversTitle;

  /// No description provided for @adminReportsRelatedVehiclesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Carros relacionados'**
  String get adminReportsRelatedVehiclesTitle;

  /// No description provided for @adminReportsRelatedRoutesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Origens e destinos frequentes'**
  String get adminReportsRelatedRoutesTitle;

  /// No description provided for @adminReportsClientStatementTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Extrato do cliente'**
  String get adminReportsClientStatementTitle;

  /// No description provided for @adminReportsClientStatementResultsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Movimentos carregados'**
  String get adminReportsClientStatementResultsTitle;

  /// No description provided for @adminReportsClientStatementSelectClientTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione um cliente'**
  String get adminReportsClientStatementSelectClientTitle;

  /// No description provided for @adminReportsClientStatementSelectClientDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha um cliente para carregar o extrato e a reconciliação do período.'**
  String get adminReportsClientStatementSelectClientDescription;

  /// No description provided for @adminReportsClientStatementErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o extrato.'**
  String get adminReportsClientStatementErrorTitle;

  /// No description provided for @adminReportsClientStatementEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem movimentos carregados'**
  String get adminReportsClientStatementEmptyTitle;

  /// No description provided for @adminReportsClientStatementEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem movimentos nos resultados carregados para estes filtros.'**
  String get adminReportsClientStatementEmptyDescription;

  /// No description provided for @adminReportsClientStatementMovementLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo de movimento'**
  String get adminReportsClientStatementMovementLabel;

  /// No description provided for @adminReportsClientStatementFilterCredit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Crédito'**
  String get adminReportsClientStatementFilterCredit;

  /// No description provided for @adminReportsClientStatementFilterDebit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Débito'**
  String get adminReportsClientStatementFilterDebit;

  /// No description provided for @adminReportsClientStatementFilterTripCharge.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cobrança de viagem'**
  String get adminReportsClientStatementFilterTripCharge;

  /// No description provided for @adminReportsClientStatementFilterExtension.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cobrança de extensão'**
  String get adminReportsClientStatementFilterExtension;

  /// No description provided for @adminReportsClientStatementFilterManual.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste manual'**
  String get adminReportsClientStatementFilterManual;

  /// No description provided for @adminReportsClientStatementClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente selecionado'**
  String get adminReportsClientStatementClientLabel;

  /// No description provided for @adminReportsClientStatementNoClientSelected.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nenhum cliente selecionado'**
  String get adminReportsClientStatementNoClientSelected;

  /// No description provided for @adminReportsClientStatementChooseClientAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolher cliente'**
  String get adminReportsClientStatementChooseClientAction;

  /// No description provided for @adminReportsClientStatementSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar nos movimentos carregados'**
  String get adminReportsClientStatementSearchHint;

  /// No description provided for @adminReportsClientStatementOpeningBalance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo inicial'**
  String get adminReportsClientStatementOpeningBalance;

  /// No description provided for @adminReportsClientStatementCreditsTotal.
  ///
  /// In pt_PT, this message translates to:
  /// **'Créditos'**
  String get adminReportsClientStatementCreditsTotal;

  /// No description provided for @adminReportsClientStatementDebitsTotal.
  ///
  /// In pt_PT, this message translates to:
  /// **'Débitos'**
  String get adminReportsClientStatementDebitsTotal;

  /// No description provided for @adminReportsClientStatementClosingBalance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo final'**
  String get adminReportsClientStatementClosingBalance;

  /// No description provided for @adminReportsClientStatementDebtAtEnd.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dívida no fim do período'**
  String get adminReportsClientStatementDebtAtEnd;

  /// No description provided for @adminReportsClientStatementNoContext.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem contexto relacional'**
  String get adminReportsClientStatementNoContext;

  /// No description provided for @adminReportsClientStatementClientSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar cliente'**
  String get adminReportsClientStatementClientSearchHint;

  /// No description provided for @adminReportsClientStatementNoClientResults.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nenhum cliente encontrado'**
  String get adminReportsClientStatementNoClientResults;

  /// No description provided for @notificationDriverNewTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nova viagem atribuída'**
  String get notificationDriverNewTripTitle;

  /// No description provided for @notificationDriverNewTripBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Foi-lhe atribuída uma nova viagem.'**
  String get notificationDriverNewTripBody;

  /// No description provided for @notificationDriverExtensionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de extensão recebido'**
  String get notificationDriverExtensionTitle;

  /// No description provided for @notificationDriverExtensionBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cliente pediu mais tempo para a viagem.'**
  String get notificationDriverExtensionBody;

  /// No description provided for @notificationClientDriverAssignedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista atribuído'**
  String get notificationClientDriverAssignedTitle;

  /// No description provided for @notificationClientDriverAssignedBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Um motorista aceitou a sua viagem.'**
  String get notificationClientDriverAssignedBody;

  /// No description provided for @notificationClientDriverArrivedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista chegou'**
  String get notificationClientDriverArrivedTitle;

  /// No description provided for @notificationClientDriverArrivedBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista chegou ao ponto de recolha.'**
  String get notificationClientDriverArrivedBody;

  /// No description provided for @notificationClientTripUnfulfilledTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem não concluída'**
  String get notificationClientTripUnfulfilledTitle;

  /// No description provided for @notificationClientTripUnfulfilledBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível concluir a viagem.'**
  String get notificationClientTripUnfulfilledBody;

  /// No description provided for @notificationClientTripUnfulfilledNoDriversTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas disponíveis'**
  String get notificationClientTripUnfulfilledNoDriversTitle;

  /// No description provided for @notificationClientTripUnfulfilledNoDriversBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não havia motoristas disponíveis para aceitar a sua viagem. Tenta novamente mais tarde.'**
  String get notificationClientTripUnfulfilledNoDriversBody;

  /// No description provided for @notificationClientTripCompletedTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem concluída'**
  String get notificationClientTripCompletedTitle;

  /// No description provided for @notificationClientTripCompletedBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'A viagem foi concluída e o pagamento foi efetuado.'**
  String get notificationClientTripCompletedBody;

  /// No description provided for @notificationGenericTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualização da viagem'**
  String get notificationGenericTitle;

  /// No description provided for @notificationGenericBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Existe uma atualização na sua viagem.'**
  String get notificationGenericBody;

  /// No description provided for @connectivityOfflineTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem ligação à internet.'**
  String get connectivityOfflineTitle;

  /// No description provided for @connectivityOfflineMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Vamos retomar automaticamente quando a ligação voltar.'**
  String get connectivityOfflineMessage;

  /// No description provided for @driverTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens do motorista'**
  String get driverTripsTitle;

  /// No description provided for @driverTripsAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver viagens'**
  String get driverTripsAction;

  /// No description provided for @driverTripsFiltersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtros'**
  String get driverTripsFiltersTitle;

  /// No description provided for @driverTripsFilterToday.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hoje'**
  String get driverTripsFilterToday;

  /// No description provided for @driverTripsFilterResetToday.
  ///
  /// In pt_PT, this message translates to:
  /// **'Voltar a hoje'**
  String get driverTripsFilterResetToday;

  /// No description provided for @driverTripsEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagens atribuídas'**
  String get driverTripsEmptyTitle;

  /// No description provided for @driverTripsEmptyBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'As viagens atribuídas aparecerão aqui assim que estiverem disponíveis.'**
  String get driverTripsEmptyBody;

  /// No description provided for @driverTripsRetry.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get driverTripsRetry;

  /// No description provided for @driverTripsDateUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data indisponível'**
  String get driverTripsDateUnavailable;

  /// No description provided for @driverTripsStatusRequested.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido recebido'**
  String get driverTripsStatusRequested;

  /// No description provided for @driverTripsStatusAssigned.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuída'**
  String get driverTripsStatusAssigned;

  /// No description provided for @driverTripsStatusAccepted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceite'**
  String get driverTripsStatusAccepted;

  /// No description provided for @driverTripsStatusDeclined.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusada'**
  String get driverTripsStatusDeclined;

  /// No description provided for @driverTripsStatusEnRoute.
  ///
  /// In pt_PT, this message translates to:
  /// **'A caminho'**
  String get driverTripsStatusEnRoute;

  /// No description provided for @driverTripsStatusArrived.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegada ao local'**
  String get driverTripsStatusArrived;

  /// No description provided for @driverTripsStatusInTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Em viagem'**
  String get driverTripsStatusInTrip;

  /// No description provided for @driverTripsStatusArrivedDestination.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chegada ao destino'**
  String get driverTripsStatusArrivedDestination;

  /// No description provided for @driverTripsStatusExtensionWindow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Janela de extensão'**
  String get driverTripsStatusExtensionWindow;

  /// No description provided for @driverTripsStatusCancelledByClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelada pelo cliente'**
  String get driverTripsStatusCancelledByClient;

  /// No description provided for @driverTripsStatusCancelledByDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelada pelo motorista'**
  String get driverTripsStatusCancelledByDriver;

  /// No description provided for @driverTripsStatusNoShow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente não compareceu'**
  String get driverTripsStatusNoShow;

  /// No description provided for @driverTripsStatusCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluída'**
  String get driverTripsStatusCompleted;

  /// No description provided for @driverTripsStatusChargeApplied.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pagamento concluído'**
  String get driverTripsStatusChargeApplied;

  /// No description provided for @driverTripsStatusCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelada'**
  String get driverTripsStatusCancelled;

  /// No description provided for @driverTripsLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A reunir as viagens do período selecionado.'**
  String get driverTripsLoadingMessage;

  /// No description provided for @driverTripsViewAvailableRequestsAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver pedidos disponíveis'**
  String get driverTripsViewAvailableRequestsAction;

  /// No description provided for @driverTripsLoadingMore.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar mais viagens...'**
  String get driverTripsLoadingMore;

  /// No description provided for @driverTripsFilterAll.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todas'**
  String get driverTripsFilterAll;

  /// No description provided for @driverTripsFilterCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Finalizadas'**
  String get driverTripsFilterCompleted;

  /// No description provided for @driverTripsFilterCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Canceladas'**
  String get driverTripsFilterCancelled;

  /// No description provided for @driverTripDetailTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhe da viagem'**
  String get driverTripDetailTitle;

  /// No description provided for @driverTripDetailLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar o detalhe da viagem.'**
  String get driverTripDetailLoadError;

  /// No description provided for @driverTripDetailMissingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem indisponível'**
  String get driverTripDetailMissingTitle;

  /// No description provided for @driverTripDetailMissingBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível obter os dados desta viagem.'**
  String get driverTripDetailMissingBody;

  /// No description provided for @driverTripDetailRouteTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Percurso'**
  String get driverTripDetailRouteTitle;

  /// No description provided for @driverTripDetailTotalsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Totais'**
  String get driverTripDetailTotalsTitle;

  /// No description provided for @driverTripDetailTotalsTime.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo total'**
  String get driverTripDetailTotalsTime;

  /// No description provided for @driverTripDetailTotalsDistance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância'**
  String get driverTripDetailTotalsDistance;

  /// No description provided for @driverTripDetailTotalsDistanceValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{distance} km'**
  String driverTripDetailTotalsDistanceValue(Object distance);

  /// No description provided for @driverTripDetailTotalsWaiting.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo de espera'**
  String get driverTripDetailTotalsWaiting;

  /// No description provided for @driverTripDetailTotalsDurationValue.
  ///
  /// In pt_PT, this message translates to:
  /// **'{minutes} min'**
  String driverTripDetailTotalsDurationValue(Object minutes);

  /// No description provided for @driverTripDetailTotalsDurationWithHours.
  ///
  /// In pt_PT, this message translates to:
  /// **'{hours} h {minutes} min'**
  String driverTripDetailTotalsDurationWithHours(Object hours, Object minutes);

  /// No description provided for @driverTripDetailTotalsDurationHours.
  ///
  /// In pt_PT, this message translates to:
  /// **'{hours} h'**
  String driverTripDetailTotalsDurationHours(Object hours);

  /// No description provided for @driverTripDetailTimelineTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Linha do tempo'**
  String get driverTripDetailTimelineTitle;

  /// No description provided for @driverTripDetailTimelineEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem eventos registados.'**
  String get driverTripDetailTimelineEmpty;

  /// No description provided for @driverDailyEventsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Eventos do dia'**
  String get driverDailyEventsTitle;

  /// No description provided for @driverDailyEventsHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agenda de hoje'**
  String get driverDailyEventsHeadline;

  /// No description provided for @driverDailyEventsSortLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ordenar por'**
  String get driverDailyEventsSortLabel;

  /// No description provided for @driverDailyEventsSortNewest.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais recentes primeiro'**
  String get driverDailyEventsSortNewest;

  /// No description provided for @driverDailyEventsSortOldest.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais antigos primeiro'**
  String get driverDailyEventsSortOldest;

  /// No description provided for @driverDailyEventsEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem eventos para hoje'**
  String get driverDailyEventsEmptyTitle;

  /// No description provided for @driverDailyEventsEmptyBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Assim que existirem eventos ou reservas atribuídas, aparecem aqui.'**
  String get driverDailyEventsEmptyBody;

  /// No description provided for @driverDailyEventsSectionEvents.
  ///
  /// In pt_PT, this message translates to:
  /// **'Eventos'**
  String get driverDailyEventsSectionEvents;

  /// No description provided for @driverDailyEventsSectionReservations.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reservas'**
  String get driverDailyEventsSectionReservations;

  /// No description provided for @driverDailyEventsAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver eventos do dia'**
  String get driverDailyEventsAction;

  /// No description provided for @driverDailyEventsActionPendingSemantics.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver eventos do dia, com pendentes'**
  String get driverDailyEventsActionPendingSemantics;

  /// No description provided for @adminEventsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Eventos e alertas'**
  String get adminEventsTitle;

  /// No description provided for @adminEventsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Envie lembretes e avisos para motoristas.'**
  String get adminEventsDescription;

  /// No description provided for @adminEventsHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Criar evento'**
  String get adminEventsHeadline;

  /// No description provided for @adminEventsTargetLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino do alerta'**
  String get adminEventsTargetLabel;

  /// No description provided for @adminEventsTargetBroadcast.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todos os motoristas'**
  String get adminEventsTargetBroadcast;

  /// No description provided for @adminEventsTargetDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motoristas específicos'**
  String get adminEventsTargetDriver;

  /// No description provided for @adminEventsDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar motoristas'**
  String get adminEventsDriverLabel;

  /// No description provided for @adminEventsDriverPickerOpenAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolher motoristas'**
  String get adminEventsDriverPickerOpenAction;

  /// No description provided for @adminEventsDriverPickerTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar motoristas'**
  String get adminEventsDriverPickerTitle;

  /// No description provided for @adminEventsDriverPickerSearchLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar motorista'**
  String get adminEventsDriverPickerSearchLabel;

  /// No description provided for @adminEventsDriverPickerSelectedCount.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionados: {selected}/{max}'**
  String adminEventsDriverPickerSelectedCount(Object selected, Object max);

  /// No description provided for @adminEventsDriverPickerNoResults.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas encontrados.'**
  String get adminEventsDriverPickerNoResults;

  /// No description provided for @adminEventsDriverPickerEmptyDrivers.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas disponíveis.'**
  String get adminEventsDriverPickerEmptyDrivers;

  /// No description provided for @adminEventsDriverPickerClearAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limpar'**
  String get adminEventsDriverPickerClearAction;

  /// No description provided for @adminEventsDriverPickerApplyAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplicar'**
  String get adminEventsDriverPickerApplyAction;

  /// No description provided for @adminEventsDriverPickerLimitExceeded.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pode selecionar no máximo {count} motoristas.'**
  String adminEventsDriverPickerLimitExceeded(Object count);

  /// No description provided for @adminEventsTitleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Título'**
  String get adminEventsTitleLabel;

  /// No description provided for @adminEventsMessageLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mensagem'**
  String get adminEventsMessageLabel;

  /// No description provided for @adminEventsScheduleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agendar envio'**
  String get adminEventsScheduleLabel;

  /// No description provided for @adminEventsRemindersLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Lembretes antes do evento'**
  String get adminEventsRemindersLabel;

  /// No description provided for @adminEventsRemindersHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicione entre 1 e 5 tempos (minutos) antes da hora agendada.'**
  String get adminEventsRemindersHint;

  /// No description provided for @adminEventsReminderInputLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Minutos antes'**
  String get adminEventsReminderInputLabel;

  /// No description provided for @adminEventsReminderAddAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar'**
  String get adminEventsReminderAddAction;

  /// No description provided for @adminEventsReminderDuplicateOffset.
  ///
  /// In pt_PT, this message translates to:
  /// **'Este tempo já foi adicionado.'**
  String get adminEventsReminderDuplicateOffset;

  /// No description provided for @adminEventsReminderMaxOffsets.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pode definir no máximo {count} lembretes por evento.'**
  String adminEventsReminderMaxOffsets(Object count);

  /// No description provided for @adminEventsReminderInvalidRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza um valor entre {min} e {max} minutos.'**
  String adminEventsReminderInvalidRange(Object min, Object max);

  /// No description provided for @adminEventsReminderOffsetChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'{minutes} min'**
  String adminEventsReminderOffsetChip(Object minutes);

  /// No description provided for @adminEventsSubmitLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Enviar alerta'**
  String get adminEventsSubmitLabel;

  /// No description provided for @adminEventsLoadingDrivers.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar motoristas...'**
  String get adminEventsLoadingDrivers;

  /// No description provided for @adminEventsDriversLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os motoristas.'**
  String get adminEventsDriversLoadError;

  /// No description provided for @adminEventsSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Evento agendado com sucesso.'**
  String get adminEventsSuccess;

  /// No description provided for @adminDriverVehicleAssignAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuir viatura'**
  String get adminDriverVehicleAssignAction;

  /// No description provided for @adminDriverVehicleAssignTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuir viatura'**
  String get adminDriverVehicleAssignTitle;

  /// No description provided for @adminDriverVehicleAssignDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha uma viatura ativa para este motorista.'**
  String get adminDriverVehicleAssignDescription;

  /// No description provided for @adminDriverVehicleAssignDriverAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuir motorista'**
  String get adminDriverVehicleAssignDriverAction;

  /// No description provided for @adminDriverVehicleAssignDriverTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuir motorista'**
  String get adminDriverVehicleAssignDriverTitle;

  /// No description provided for @adminDriverVehicleAssignDriverDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha um motorista para esta viatura.'**
  String get adminDriverVehicleAssignDriverDescription;

  /// No description provided for @adminDriverVehicleSelectVehicleEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viaturas ativas.'**
  String get adminDriverVehicleSelectVehicleEmpty;

  /// No description provided for @adminDriverVehicleSelectDriverEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas disponíveis.'**
  String get adminDriverVehicleSelectDriverEmpty;

  /// No description provided for @adminDriverVehicleAssignedVehicle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura atribuída'**
  String adminDriverVehicleAssignedVehicle(Object vehicleId);

  /// No description provided for @adminDriverVehicleAssignedVehicleEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viatura atribuída'**
  String get adminDriverVehicleAssignedVehicleEmpty;

  /// No description provided for @adminDriverVehicleAssignedDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista: {driverName}'**
  String adminDriverVehicleAssignedDriver(Object driverName);

  /// No description provided for @adminDriverVehicleAssignedDriverEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motorista atribuído'**
  String get adminDriverVehicleAssignedDriverEmpty;

  /// No description provided for @adminDriverVehicleAssignSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuição guardada.'**
  String get adminDriverVehicleAssignSuccess;

  /// No description provided for @adminDriverVehicleAssignError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar a atribuição.'**
  String get adminDriverVehicleAssignError;

  /// No description provided for @closeActionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fechar'**
  String get closeActionLabel;

  /// No description provided for @adminUsersDeleteAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Apagar utilizador'**
  String get adminUsersDeleteAction;

  /// No description provided for @adminUsersDeleteTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Apagar utilizador'**
  String get adminUsersDeleteTitle;

  /// No description provided for @adminUsersDeleteDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Este utilizador será removido da autenticação e do Firestore. Esta ação não pode ser revertida.'**
  String get adminUsersDeleteDescription;

  /// No description provided for @adminUsersDeleteCancel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get adminUsersDeleteCancel;

  /// No description provided for @adminUsersDeleteConfirm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Apagar'**
  String get adminUsersDeleteConfirm;

  /// No description provided for @adminUsersDeleteSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Utilizador apagado.'**
  String get adminUsersDeleteSuccess;

  /// No description provided for @adminTransportTypesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipos de transporte'**
  String get adminTransportTypesTitle;

  /// No description provided for @adminTransportTypesDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Crie e faça gestão dos tipos disponíveis.'**
  String get adminTransportTypesDescription;

  /// No description provided for @adminTransportTypesHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipos de transporte'**
  String get adminTransportTypesHeadline;

  /// No description provided for @adminTransportTypesPrimaryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar tipo'**
  String get adminTransportTypesPrimaryAction;

  /// No description provided for @adminTransportTypesListTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipos registados'**
  String get adminTransportTypesListTitle;

  /// No description provided for @adminTransportTypesEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem tipos registados.'**
  String get adminTransportTypesEmptyTitle;

  /// No description provided for @adminTransportTypesEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicione o primeiro tipo de transporte.'**
  String get adminTransportTypesEmptyDescription;

  /// No description provided for @adminTransportTypesLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar tipos...'**
  String get adminTransportTypesLoadingMessage;

  /// No description provided for @adminTransportTypesLoadErrorTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os tipos.'**
  String get adminTransportTypesLoadErrorTitle;

  /// No description provided for @adminTransportTypesLoadErrorAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get adminTransportTypesLoadErrorAction;

  /// No description provided for @adminTransportTypesCreateTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Novo tipo de transporte'**
  String get adminTransportTypesCreateTitle;

  /// No description provided for @adminTransportTypesEditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar tipo de transporte'**
  String get adminTransportTypesEditTitle;

  /// No description provided for @adminTransportTypesIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Identificador'**
  String get adminTransportTypesIdLabel;

  /// No description provided for @adminTransportTypesNameLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nome'**
  String get adminTransportTypesNameLabel;

  /// No description provided for @adminTransportTypesDescriptionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Descrição'**
  String get adminTransportTypesDescriptionLabel;

  /// No description provided for @adminTransportTypesMultiplierLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa base inicial'**
  String get adminTransportTypesMultiplierLabel;

  /// No description provided for @adminTransportTypesBaseFareLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifa base'**
  String get adminTransportTypesBaseFareLabel;

  /// No description provided for @adminTransportTypesCreateAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Criar tipo'**
  String get adminTransportTypesCreateAction;

  /// No description provided for @adminTransportTypesEditAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar alterações'**
  String get adminTransportTypesEditAction;

  /// No description provided for @adminTransportTypesEditCardAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar'**
  String get adminTransportTypesEditCardAction;

  /// No description provided for @adminTransportTypesRetryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get adminTransportTypesRetryAction;

  /// No description provided for @adminTransportTypesMissingFieldsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha os campos obrigatórios.'**
  String get adminTransportTypesMissingFieldsError;

  /// No description provided for @adminTransportTypesRequestFailedError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar. Tente novamente.'**
  String get adminTransportTypesRequestFailedError;

  /// No description provided for @adminTransportTypesCreateSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo criado com sucesso.'**
  String get adminTransportTypesCreateSuccess;

  /// No description provided for @adminTransportTypesUpdateSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo atualizado com sucesso.'**
  String get adminTransportTypesUpdateSuccess;

  /// No description provided for @adminTransportTypesUpdateBackfillPartial.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo atualizado. Viaturas atualizadas: {updatedVehicles}/{matchedVehicles}.'**
  String adminTransportTypesUpdateBackfillPartial(
    Object updatedVehicles,
    Object matchedVehicles,
  );

  /// No description provided for @clientPostChargeExtensionActionErrorSnack.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar o prolongamento. Tenta novamente.'**
  String get clientPostChargeExtensionActionErrorSnack;

  /// No description provided for @clientPostChargeExtensionRequestSubmittedSnack.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de prolongamento enviado ao motorista.'**
  String get clientPostChargeExtensionRequestSubmittedSnack;

  /// No description provided for @clientPostChargeExtensionClosedSnack.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento encerrado.'**
  String get clientPostChargeExtensionClosedSnack;

  /// No description provided for @clientPostChargeExtensionEndEarlySubmittedSnack.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de término enviado. A aplicar cobrança.'**
  String get clientPostChargeExtensionEndEarlySubmittedSnack;

  /// No description provided for @clientPostChargeExtensionCardTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento após cobrança'**
  String get clientPostChargeExtensionCardTitle;

  /// No description provided for @clientPostChargeExtensionSyncErrorDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível sincronizar o estado do prolongamento.'**
  String get clientPostChargeExtensionSyncErrorDescription;

  /// No description provided for @clientPostChargeExtensionUpdating.
  ///
  /// In pt_PT, this message translates to:
  /// **'A atualizar prolongamento…'**
  String get clientPostChargeExtensionUpdating;

  /// No description provided for @clientPostChargeExtensionClientPromptDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'A viagem já foi cobrada. Queres prolongar por mais tempo?'**
  String get clientPostChargeExtensionClientPromptDescription;

  /// No description provided for @clientPostChargeExtensionPresetMinutes.
  ///
  /// In pt_PT, this message translates to:
  /// **'{minutes} min'**
  String clientPostChargeExtensionPresetMinutes(Object minutes);

  /// No description provided for @clientPostChargeExtensionOneHourLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'1 h'**
  String get clientPostChargeExtensionOneHourLabel;

  /// No description provided for @clientPostChargeExtensionEstimateForDuration.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estimativa para {durationLabel}: {amountLabel}'**
  String clientPostChargeExtensionEstimateForDuration(
    Object durationLabel,
    Object amountLabel,
  );

  /// No description provided for @clientPostChargeExtensionEstimateDisclaimer.
  ///
  /// In pt_PT, this message translates to:
  /// **'A cobrança final depende do tempo efetivamente utilizado.'**
  String get clientPostChargeExtensionEstimateDisclaimer;

  /// No description provided for @clientPostChargeExtensionCustomDurationAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Outro tempo'**
  String get clientPostChargeExtensionCustomDurationAction;

  /// No description provided for @clientPostChargeExtensionCloseAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não prolongar'**
  String get clientPostChargeExtensionCloseAction;

  /// No description provided for @clientPostChargeExtensionDriverPendingRequested.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido enviado ao motorista.'**
  String get clientPostChargeExtensionDriverPendingRequested;

  /// No description provided for @clientPostChargeExtensionDriverPendingRequestedWithMinutes.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido enviado ao motorista para {minutes} minutos.'**
  String clientPostChargeExtensionDriverPendingRequestedWithMinutes(
    Object minutes,
  );

  /// No description provided for @clientPostChargeExtensionDriverPendingCountdownPrefix.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resposta em'**
  String get clientPostChargeExtensionDriverPendingCountdownPrefix;

  /// No description provided for @clientPostChargeExtensionCountdownExpiring.
  ///
  /// In pt_PT, this message translates to:
  /// **'A expirar…'**
  String get clientPostChargeExtensionCountdownExpiring;

  /// No description provided for @clientPostChargeExtensionCancelRequestAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar pedido'**
  String get clientPostChargeExtensionCancelRequestAction;

  /// No description provided for @clientPostChargeExtensionActiveDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento ativo.'**
  String get clientPostChargeExtensionActiveDescription;

  /// No description provided for @clientPostChargeExtensionActiveDescriptionWithMinutes.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento ativo ({minutes} min).'**
  String clientPostChargeExtensionActiveDescriptionWithMinutes(Object minutes);

  /// No description provided for @clientPostChargeExtensionDriverBusyHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista fica indisponível para novas viagens durante este ciclo.'**
  String get clientPostChargeExtensionDriverBusyHint;

  /// No description provided for @clientPostChargeExtensionActiveCountdownPrefix.
  ///
  /// In pt_PT, this message translates to:
  /// **'Termina em'**
  String get clientPostChargeExtensionActiveCountdownPrefix;

  /// No description provided for @clientPostChargeExtensionCountdownClosingCycle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A fechar ciclo…'**
  String get clientPostChargeExtensionCountdownClosingCycle;

  /// No description provided for @clientPostChargeExtensionEndNowAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terminar agora'**
  String get clientPostChargeExtensionEndNowAction;

  /// No description provided for @clientPostChargeExtensionChargeApplyingDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'A aplicar cobrança do prolongamento. Aguarda um momento.'**
  String get clientPostChargeExtensionChargeApplyingDescription;

  /// No description provided for @clientPostChargeExtensionClosedDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento foi encerrado.'**
  String get clientPostChargeExtensionClosedDescription;

  /// No description provided for @clientPostChargeExtensionStatusClientPrompt.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha do cliente'**
  String get clientPostChargeExtensionStatusClientPrompt;

  /// No description provided for @clientPostChargeExtensionStatusDriverPending.
  ///
  /// In pt_PT, this message translates to:
  /// **'À espera do motorista'**
  String get clientPostChargeExtensionStatusDriverPending;

  /// No description provided for @clientPostChargeExtensionStatusActive.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ativo'**
  String get clientPostChargeExtensionStatusActive;

  /// No description provided for @clientPostChargeExtensionStatusChargeApplying.
  ///
  /// In pt_PT, this message translates to:
  /// **'A cobrar'**
  String get clientPostChargeExtensionStatusChargeApplying;

  /// No description provided for @clientPostChargeExtensionStatusClosed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Encerrado'**
  String get clientPostChargeExtensionStatusClosed;

  /// No description provided for @clientPostChargeExtensionCustomDialogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Outro tempo'**
  String get clientPostChargeExtensionCustomDialogTitle;

  /// No description provided for @clientPostChargeExtensionCustomDialogFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Minutos'**
  String get clientPostChargeExtensionCustomDialogFieldLabel;

  /// No description provided for @clientPostChargeExtensionCustomDialogFieldHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Entre 15 e 60'**
  String get clientPostChargeExtensionCustomDialogFieldHint;

  /// No description provided for @clientPostChargeExtensionCustomDialogCancel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get clientPostChargeExtensionCustomDialogCancel;

  /// No description provided for @clientPostChargeExtensionCustomDialogSubmit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir'**
  String get clientPostChargeExtensionCustomDialogSubmit;

  /// No description provided for @clientPostChargeExtensionInvalidDurationRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indica um valor entre 15 e 60 minutos.'**
  String get clientPostChargeExtensionInvalidDurationRange;

  /// No description provided for @clientPostChargeExtensionLastChargeSummary.
  ///
  /// In pt_PT, this message translates to:
  /// **'Último ciclo cobrado: {amountLabel} · {billedMinutes} min faturados.'**
  String clientPostChargeExtensionLastChargeSummary(
    Object amountLabel,
    Object billedMinutes,
  );

  /// No description provided for @driverPostChargeExtensionActionErrorSnack.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível responder ao prolongamento. Tenta novamente.'**
  String get driverPostChargeExtensionActionErrorSnack;

  /// No description provided for @driverPostChargeExtensionAcceptedSnack.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento aceite.'**
  String get driverPostChargeExtensionAcceptedSnack;

  /// No description provided for @driverPostChargeExtensionDeclinedSnack.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento recusado.'**
  String get driverPostChargeExtensionDeclinedSnack;

  /// No description provided for @driverPostChargeExtensionSyncError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível sincronizar o prolongamento pós-cobrança.'**
  String get driverPostChargeExtensionSyncError;

  /// No description provided for @driverPostChargeExtensionCardTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento pós-cobrança'**
  String get driverPostChargeExtensionCardTitle;

  /// No description provided for @driverPostChargeExtensionUpdating.
  ///
  /// In pt_PT, this message translates to:
  /// **'A atualizar resposta…'**
  String get driverPostChargeExtensionUpdating;

  /// No description provided for @driverPostChargeExtensionPendingDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cliente pediu prolongamento.'**
  String get driverPostChargeExtensionPendingDescription;

  /// No description provided for @driverPostChargeExtensionPendingDescriptionWithMinutes.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cliente pediu prolongamento por {minutes} minutos.'**
  String driverPostChargeExtensionPendingDescriptionWithMinutes(Object minutes);

  /// No description provided for @driverPostChargeExtensionPendingCountdownPrefix.
  ///
  /// In pt_PT, this message translates to:
  /// **'Responder em'**
  String get driverPostChargeExtensionPendingCountdownPrefix;

  /// No description provided for @driverPostChargeExtensionCountdownExpiring.
  ///
  /// In pt_PT, this message translates to:
  /// **'A expirar…'**
  String get driverPostChargeExtensionCountdownExpiring;

  /// No description provided for @driverPostChargeExtensionDeclineAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusar'**
  String get driverPostChargeExtensionDeclineAction;

  /// No description provided for @driverPostChargeExtensionAcceptAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aceitar'**
  String get driverPostChargeExtensionAcceptAction;

  /// No description provided for @driverPostChargeExtensionActiveDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento ativo. Continuas indisponível para novas viagens.'**
  String get driverPostChargeExtensionActiveDescription;

  /// No description provided for @driverPostChargeExtensionActiveDescriptionWithMinutes.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento ativo por {minutes} minutos. Continuas indisponível para novas viagens.'**
  String driverPostChargeExtensionActiveDescriptionWithMinutes(Object minutes);

  /// No description provided for @driverPostChargeExtensionActiveCountdownPrefix.
  ///
  /// In pt_PT, this message translates to:
  /// **'Termina em'**
  String get driverPostChargeExtensionActiveCountdownPrefix;

  /// No description provided for @driverPostChargeExtensionCountdownClosingCycle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A fechar ciclo…'**
  String get driverPostChargeExtensionCountdownClosingCycle;

  /// No description provided for @driverPostChargeExtensionChargeApplyingDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'A finalizar o ciclo e a aplicar cobrança ao cliente.'**
  String get driverPostChargeExtensionChargeApplyingDescription;

  /// No description provided for @driverPostChargeExtensionClientPromptDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'À espera da decisão do cliente para novo prolongamento.'**
  String get driverPostChargeExtensionClientPromptDescription;

  /// No description provided for @driverPostChargeExtensionClosedDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento encerrado.'**
  String get driverPostChargeExtensionClosedDescription;

  /// No description provided for @driverPostChargeExtensionStatusClientPrompt.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get driverPostChargeExtensionStatusClientPrompt;

  /// No description provided for @driverPostChargeExtensionStatusDriverPending.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido pendente'**
  String get driverPostChargeExtensionStatusDriverPending;

  /// No description provided for @driverPostChargeExtensionStatusActive.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ativo'**
  String get driverPostChargeExtensionStatusActive;

  /// No description provided for @driverPostChargeExtensionStatusChargeApplying.
  ///
  /// In pt_PT, this message translates to:
  /// **'A cobrar'**
  String get driverPostChargeExtensionStatusChargeApplying;

  /// No description provided for @driverPostChargeExtensionStatusClosed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Encerrado'**
  String get driverPostChargeExtensionStatusClosed;

  /// No description provided for @clientPostChargeExtensionClosedFallback.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento foi atualizado.'**
  String get clientPostChargeExtensionClosedFallback;

  /// No description provided for @driverPostChargeExtensionClosedFallback.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento pós-cobrança foi atualizado.'**
  String get driverPostChargeExtensionClosedFallback;

  /// No description provided for @clientPostChargeExtensionTerminalSyncFallback.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento foi encerrado ou atualizado. Verifica o estado mais recente.'**
  String get clientPostChargeExtensionTerminalSyncFallback;

  /// No description provided for @driverPostChargeExtensionTerminalSyncFallback.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento pós-cobrança foi encerrado ou atualizado. Verifica o estado mais recente.'**
  String get driverPostChargeExtensionTerminalSyncFallback;

  /// No description provided for @clientPostChargeExtensionClosedReasonClientClosed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Prolongamento encerrado a teu pedido.'**
  String get clientPostChargeExtensionClosedReasonClientClosed;

  /// No description provided for @clientPostChargeExtensionClosedReasonDeclinedByDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista recusou o prolongamento.'**
  String get clientPostChargeExtensionClosedReasonDeclinedByDriver;

  /// No description provided for @clientPostChargeExtensionClosedReasonDriverUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista ficou indisponível para prolongar a viagem.'**
  String get clientPostChargeExtensionClosedReasonDriverUnavailable;

  /// No description provided for @clientPostChargeExtensionClosedReasonDriverNoResponseTimeout.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista não respondeu a tempo ao pedido de prolongamento.'**
  String get clientPostChargeExtensionClosedReasonDriverNoResponseTimeout;

  /// No description provided for @clientPostChargeExtensionClosedReasonChargeFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível cobrar o prolongamento.'**
  String get clientPostChargeExtensionClosedReasonChargeFailed;

  /// No description provided for @clientPostChargeExtensionClosedReasonMaxCycles.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atingiste o número máximo de prolongamentos para esta viagem.'**
  String get clientPostChargeExtensionClosedReasonMaxCycles;

  /// No description provided for @driverPostChargeExtensionClosedReasonClientClosed.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cliente decidiu não continuar com o prolongamento.'**
  String get driverPostChargeExtensionClosedReasonClientClosed;

  /// No description provided for @driverPostChargeExtensionClosedReasonDeclinedByDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusaste o pedido de prolongamento.'**
  String get driverPostChargeExtensionClosedReasonDeclinedByDriver;

  /// No description provided for @driverPostChargeExtensionClosedReasonDriverUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento foi encerrado porque o motorista estava indisponível.'**
  String get driverPostChargeExtensionClosedReasonDriverUnavailable;

  /// No description provided for @driverPostChargeExtensionClosedReasonDriverNoResponseTimeout.
  ///
  /// In pt_PT, this message translates to:
  /// **'O pedido de prolongamento expirou por falta de resposta do motorista.'**
  String get driverPostChargeExtensionClosedReasonDriverNoResponseTimeout;

  /// No description provided for @driverPostChargeExtensionClosedReasonChargeFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento foi encerrado porque a cobrança falhou.'**
  String get driverPostChargeExtensionClosedReasonChargeFailed;

  /// No description provided for @driverPostChargeExtensionClosedReasonMaxCycles.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento foi encerrado por atingir o limite de ciclos.'**
  String get driverPostChargeExtensionClosedReasonMaxCycles;

  /// No description provided for @postChargeExtensionErrorCodeCreditLimit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de crédito excedido para cobrar o prolongamento.'**
  String get postChargeExtensionErrorCodeCreditLimit;

  /// No description provided for @postChargeExtensionErrorCodeInvalidState.
  ///
  /// In pt_PT, this message translates to:
  /// **'O prolongamento já não estava num estado válido.'**
  String get postChargeExtensionErrorCodeInvalidState;

  /// No description provided for @postChargeExtensionErrorCodeNotOwner.
  ///
  /// In pt_PT, this message translates to:
  /// **'A ação não pertence ao utilizador autenticado.'**
  String get postChargeExtensionErrorCodeNotOwner;

  /// No description provided for @postChargeExtensionErrorCodeRoleMismatch.
  ///
  /// In pt_PT, this message translates to:
  /// **'O perfil autenticado não tem permissão para esta ação.'**
  String get postChargeExtensionErrorCodeRoleMismatch;

  /// No description provided for @postChargeExtensionErrorCodeAlreadyProcessed.
  ///
  /// In pt_PT, this message translates to:
  /// **'A ação já tinha sido processada.'**
  String get postChargeExtensionErrorCodeAlreadyProcessed;

  /// No description provided for @postChargeExtensionErrorCodeDurationOutOfRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'A duração pedida está fora do intervalo permitido.'**
  String get postChargeExtensionErrorCodeDurationOutOfRange;

  /// No description provided for @postChargeExtensionErrorCodeDriverUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista ficou indisponível.'**
  String get postChargeExtensionErrorCodeDriverUnavailable;

  /// No description provided for @postChargeExtensionErrorCodeDriverNoResponseTimeout.
  ///
  /// In pt_PT, this message translates to:
  /// **'O tempo para resposta do motorista expirou.'**
  String get postChargeExtensionErrorCodeDriverNoResponseTimeout;

  /// No description provided for @postChargeExtensionErrorCodePaymentInternal.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ocorreu um erro interno ao aplicar a cobrança.'**
  String get postChargeExtensionErrorCodePaymentInternal;

  /// No description provided for @postChargeExtensionErrorCodeValidationFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os dados do prolongamento falharam validação.'**
  String get postChargeExtensionErrorCodeValidationFailed;

  /// No description provided for @driverPostChargeExtensionDriverStatusLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A sincronizar estado do motorista…'**
  String get driverPostChargeExtensionDriverStatusLoading;

  /// No description provided for @driverPostChargeExtensionDriverStatusError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado do motorista indisponível.'**
  String get driverPostChargeExtensionDriverStatusError;

  /// No description provided for @driverPostChargeExtensionDriverStatusAvailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado do motorista: disponível.'**
  String get driverPostChargeExtensionDriverStatusAvailable;

  /// No description provided for @driverPostChargeExtensionDriverStatusBusyThisTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado do motorista: ocupado neste prolongamento.'**
  String get driverPostChargeExtensionDriverStatusBusyThisTrip;

  /// No description provided for @driverPostChargeExtensionDriverStatusBusyOtherTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado do motorista: ocupado noutro serviço.'**
  String get driverPostChargeExtensionDriverStatusBusyOtherTrip;

  /// No description provided for @driverPostChargeExtensionAcceptBlockedBusyOtherTripHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualiza o estado antes de aceitar. Se continuar ocupado noutro serviço, o pedido será recusado.'**
  String get driverPostChargeExtensionAcceptBlockedBusyOtherTripHint;

  /// No description provided for @driverPostChargeExtensionRefreshDriverStatusAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualizar estado'**
  String get driverPostChargeExtensionRefreshDriverStatusAction;

  /// No description provided for @placeSelectionRecentFilter.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recentes'**
  String get placeSelectionRecentFilter;

  /// No description provided for @placeSelectionFavoritesFilter.
  ///
  /// In pt_PT, this message translates to:
  /// **'Favoritos'**
  String get placeSelectionFavoritesFilter;

  /// No description provided for @placeSelectionFavoritesEmptyMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem favoritos. Toque na estrela para guardar destinos.'**
  String get placeSelectionFavoritesEmptyMessage;

  /// No description provided for @placeSelectionFavoriteAddAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicionar aos favoritos'**
  String get placeSelectionFavoriteAddAction;

  /// No description provided for @placeSelectionFavoriteRemoveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Remover dos favoritos'**
  String get placeSelectionFavoriteRemoveAction;

  /// No description provided for @listFiltersMoreAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais filtros'**
  String get listFiltersMoreAction;

  /// No description provided for @listFiltersClearAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limpar'**
  String get listFiltersClearAction;

  /// No description provided for @listFiltersResetAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Repor filtros'**
  String get listFiltersResetAction;

  /// No description provided for @listFiltersAdjustAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajustar filtros'**
  String get listFiltersAdjustAction;

  /// No description provided for @listFiltersApplyAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplicar'**
  String get listFiltersApplyAction;

  /// No description provided for @listFiltersSortNewest.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais recentes'**
  String get listFiltersSortNewest;

  /// No description provided for @listFiltersSortOldest.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais antigas'**
  String get listFiltersSortOldest;

  /// No description provided for @listFiltersSortNearest.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais próximas'**
  String get listFiltersSortNearest;

  /// No description provided for @listFiltersSortAlphabetical.
  ///
  /// In pt_PT, this message translates to:
  /// **'A-Z'**
  String get listFiltersSortAlphabetical;

  /// No description provided for @listFiltersSortReverseAlphabetical.
  ///
  /// In pt_PT, this message translates to:
  /// **'Z-A'**
  String get listFiltersSortReverseAlphabetical;

  /// No description provided for @listFiltersSortHighestBalance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Maior saldo'**
  String get listFiltersSortHighestBalance;

  /// No description provided for @listFiltersSortLowestBalance.
  ///
  /// In pt_PT, this message translates to:
  /// **'Menor saldo'**
  String get listFiltersSortLowestBalance;

  /// No description provided for @listFiltersDateRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'Intervalo de datas'**
  String get listFiltersDateRange;

  /// No description provided for @listFiltersNoResultsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem resultados'**
  String get listFiltersNoResultsTitle;

  /// No description provided for @listFiltersNoResultsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste os filtros para encontrar resultados.'**
  String get listFiltersNoResultsDescription;

  /// No description provided for @listFiltersNoAdvancedFilters.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem filtros avançados ativos.'**
  String get listFiltersNoAdvancedFilters;

  /// No description provided for @listFiltersLoadMoreAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Carregar mais'**
  String get listFiltersLoadMoreAction;

  /// No description provided for @listFiltersSearchClientTripsHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar por viagem, destino ou motorista'**
  String get listFiltersSearchClientTripsHint;

  /// No description provided for @listFiltersSearchDriverTripsHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar por viagem, cliente ou percurso'**
  String get listFiltersSearchDriverTripsHint;

  /// No description provided for @listFiltersSearchManagerTripsHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar por viagem, cliente, motorista ou percurso'**
  String get listFiltersSearchManagerTripsHint;

  /// No description provided for @listFiltersSearchReservationsHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar por reserva, destino ou série'**
  String get listFiltersSearchReservationsHint;

  /// No description provided for @listFiltersSearchAdminUsersHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar por nome, email, telefone ou ID'**
  String get listFiltersSearchAdminUsersHint;

  /// No description provided for @listFiltersSearchAdminFleetHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar por matrícula, modelo ou motorista'**
  String get listFiltersSearchAdminFleetHint;

  /// No description provided for @listFiltersSearchAdminBalancesHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar por cliente, telefone, email ou ID'**
  String get listFiltersSearchAdminBalancesHint;

  /// No description provided for @listFiltersScopeAll.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todas'**
  String get listFiltersScopeAll;

  /// No description provided for @listFiltersScopeUpcoming.
  ///
  /// In pt_PT, this message translates to:
  /// **'Próximas'**
  String get listFiltersScopeUpcoming;

  /// No description provided for @listFiltersScopePast.
  ///
  /// In pt_PT, this message translates to:
  /// **'Passadas'**
  String get listFiltersScopePast;

  /// No description provided for @listFiltersClearDateRangeAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limpar intervalo'**
  String get listFiltersClearDateRangeAction;

  /// No description provided for @listFiltersStatusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado'**
  String get listFiltersStatusLabel;

  /// No description provided for @listFiltersAssignmentLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuição'**
  String get listFiltersAssignmentLabel;

  /// No description provided for @listFiltersAssignmentAssigned.
  ///
  /// In pt_PT, this message translates to:
  /// **'Com atribuição'**
  String get listFiltersAssignmentAssigned;

  /// No description provided for @listFiltersAssignmentUnassigned.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem atribuição'**
  String get listFiltersAssignmentUnassigned;

  /// No description provided for @listFiltersDebtNegative.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo negativo'**
  String get listFiltersDebtNegative;

  /// No description provided for @listFiltersDebtOverLimit.
  ///
  /// In pt_PT, this message translates to:
  /// **'No limite'**
  String get listFiltersDebtOverLimit;

  /// No description provided for @listFiltersWeekdayLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dia da semana'**
  String get listFiltersWeekdayLabel;

  /// No description provided for @adminReportsSortHighestCost.
  ///
  /// In pt_PT, this message translates to:
  /// **'Maior custo'**
  String get adminReportsSortHighestCost;

  /// No description provided for @adminReportsSortMostTrips.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais viagens'**
  String get adminReportsSortMostTrips;

  /// No description provided for @adminReportsSortLongestDuration.
  ///
  /// In pt_PT, this message translates to:
  /// **'Maior duração'**
  String get adminReportsSortLongestDuration;

  /// No description provided for @adminReportsSortAlphabetical.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ordem alfabética'**
  String get adminReportsSortAlphabetical;

  /// No description provided for @identityReferenceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Referência'**
  String get identityReferenceLabel;

  /// No description provided for @tripParticipantUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indisponível'**
  String get tripParticipantUnavailable;

  /// No description provided for @tripParticipantsSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Participantes'**
  String get tripParticipantsSectionTitle;

  /// No description provided for @tripParticipantClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get tripParticipantClientLabel;

  /// No description provided for @tripParticipantDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get tripParticipantDriverLabel;

  /// No description provided for @tripParticipantVehicleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura'**
  String get tripParticipantVehicleLabel;

  /// No description provided for @technicalDetailsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhes técnicos'**
  String get technicalDetailsTitle;

  /// No description provided for @technicalDetailsCopyTooltip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Copiar'**
  String get technicalDetailsCopyTooltip;

  /// No description provided for @technicalDetailsCopiedMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Valor copiado.'**
  String get technicalDetailsCopiedMessage;

  /// No description provided for @technicalDetailsTripIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Trip ID'**
  String get technicalDetailsTripIdLabel;

  /// No description provided for @technicalDetailsClientIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Client ID'**
  String get technicalDetailsClientIdLabel;

  /// No description provided for @technicalDetailsDriverIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Driver ID'**
  String get technicalDetailsDriverIdLabel;

  /// No description provided for @technicalDetailsVehicleIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Vehicle ID'**
  String get technicalDetailsVehicleIdLabel;

  /// No description provided for @technicalDetailsUpdatedByLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualizado por'**
  String get technicalDetailsUpdatedByLabel;

  /// No description provided for @technicalDetailsAuditEntryIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Audit ID'**
  String get technicalDetailsAuditEntryIdLabel;

  /// No description provided for @technicalDetailsAdminIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Admin ID'**
  String get technicalDetailsAdminIdLabel;

  /// No description provided for @technicalDetailsAuditSubjectRawLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Subject bruto'**
  String get technicalDetailsAuditSubjectRawLabel;

  /// No description provided for @managerTripDetailTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhe operacional'**
  String get managerTripDetailTitle;

  /// No description provided for @managerTripTitleFallback.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem'**
  String get managerTripTitleFallback;

  /// No description provided for @managerTripStatusUpdatedAtLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado atualizado'**
  String get managerTripStatusUpdatedAtLabel;

  /// No description provided for @managerSupportStatusFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado de suporte'**
  String get managerSupportStatusFieldLabel;

  /// No description provided for @managerSupportStatusFieldRequired.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione um estado de suporte.'**
  String get managerSupportStatusFieldRequired;

  /// No description provided for @managerSupportStatusOpen.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aberto'**
  String get managerSupportStatusOpen;

  /// No description provided for @managerSupportStatusInAnalysis.
  ///
  /// In pt_PT, this message translates to:
  /// **'Em análise'**
  String get managerSupportStatusInAnalysis;

  /// No description provided for @managerSupportStatusWaitingClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'A aguardar cliente'**
  String get managerSupportStatusWaitingClient;

  /// No description provided for @managerSupportStatusResolved.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resolvido'**
  String get managerSupportStatusResolved;

  /// No description provided for @managerSupportStatusEscalated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escalado'**
  String get managerSupportStatusEscalated;

  /// No description provided for @managerSupportStatusNotDefined.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não definido'**
  String get managerSupportStatusNotDefined;

  /// No description provided for @managerSupportStatusLegacy.
  ///
  /// In pt_PT, this message translates to:
  /// **'Legacy: {rawValue}'**
  String managerSupportStatusLegacy(Object rawValue);

  /// No description provided for @managerSupportStatusLegacyNeedsSelection.
  ///
  /// In pt_PT, this message translates to:
  /// **'Valor legado \"{rawValue}\" fora da política. Selecione um estado válido para guardar.'**
  String managerSupportStatusLegacyNeedsSelection(Object rawValue);

  /// No description provided for @managerSupportCancelNotAvailableInCurrentState.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento indisponível no estado atual.'**
  String get managerSupportCancelNotAvailableInCurrentState;

  /// No description provided for @adminAuditSubjectTripLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem'**
  String get adminAuditSubjectTripLabel;

  /// No description provided for @adminAuditSubjectClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get adminAuditSubjectClientLabel;

  /// No description provided for @adminAuditSubjectTariffLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tarifário'**
  String get adminAuditSubjectTariffLabel;

  /// No description provided for @settingsChangePasswordAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mudar palavra-passe'**
  String get settingsChangePasswordAction;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirme a palavra-passe atual e defina uma nova palavra-passe segura.'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordCurrentPasswordLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Palavra-passe atual'**
  String get changePasswordCurrentPasswordLabel;

  /// No description provided for @changePasswordNewPasswordLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nova palavra-passe'**
  String get changePasswordNewPasswordLabel;

  /// No description provided for @changePasswordConfirmPasswordLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar nova palavra-passe'**
  String get changePasswordConfirmPasswordLabel;

  /// No description provided for @changePasswordSubmitAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar nova palavra-passe'**
  String get changePasswordSubmitAction;

  /// No description provided for @changePasswordLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A guardar…'**
  String get changePasswordLoading;

  /// No description provided for @changePasswordSuccessMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Palavra-passe atualizada com sucesso.'**
  String get changePasswordSuccessMessage;

  /// No description provided for @changePasswordMissingFieldsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha todos os campos obrigatórios.'**
  String get changePasswordMissingFieldsError;

  /// No description provided for @changePasswordMinLengthError.
  ///
  /// In pt_PT, this message translates to:
  /// **'A nova palavra-passe deve ter pelo menos {minLength} caracteres.'**
  String changePasswordMinLengthError(int minLength);

  /// No description provided for @changePasswordMismatchError.
  ///
  /// In pt_PT, this message translates to:
  /// **'A confirmação da palavra-passe não coincide.'**
  String get changePasswordMismatchError;

  /// No description provided for @changePasswordWrongCurrentPasswordError.
  ///
  /// In pt_PT, this message translates to:
  /// **'A palavra-passe atual está incorreta.'**
  String get changePasswordWrongCurrentPasswordError;

  /// No description provided for @changePasswordWeakPasswordError.
  ///
  /// In pt_PT, this message translates to:
  /// **'A nova palavra-passe não cumpre a política de segurança.'**
  String get changePasswordWeakPasswordError;

  /// No description provided for @changePasswordRequiresRecentLoginError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Para continuar, confirme novamente a palavra-passe atual.'**
  String get changePasswordRequiresRecentLoginError;

  /// No description provided for @changePasswordProviderUnsupportedError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Esta conta não suporta alteração de palavra-passe neste fluxo.'**
  String get changePasswordProviderUnsupportedError;

  /// No description provided for @changePasswordGenericError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível alterar a palavra-passe. Tente novamente.'**
  String get changePasswordGenericError;

  /// No description provided for @forgotPasswordConfirmTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar pedido de ajuda'**
  String get forgotPasswordConfirmTitle;

  /// No description provided for @forgotPasswordConfirmMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tem a certeza? Vamos notificar a equipa operacional.'**
  String get forgotPasswordConfirmMessage;

  /// No description provided for @forgotPasswordConfirmAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir ajuda'**
  String get forgotPasswordConfirmAction;

  /// No description provided for @forgotPasswordSubmitHelp.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir ajuda'**
  String get forgotPasswordSubmitHelp;

  /// No description provided for @forgotPasswordLoadingHelp.
  ///
  /// In pt_PT, this message translates to:
  /// **'A enviar pedido…'**
  String get forgotPasswordLoadingHelp;

  /// No description provided for @forgotPasswordRequestSentSupportNoticeWithoutPhone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido enviado. Dirija-se ao balcão para recuperar o acesso.'**
  String get forgotPasswordRequestSentSupportNoticeWithoutPhone;

  /// No description provided for @forgotPasswordRequestSentSupportNoticeWithPhone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido enviado. Dirija-se ao balcão ou contacte o número {supportPhone}.'**
  String forgotPasswordRequestSentSupportNoticeWithPhone(Object supportPhone);

  /// No description provided for @adminSupportRequestsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tickets de suporte'**
  String get adminSupportRequestsTitle;

  /// No description provided for @adminSupportRequestsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhar pedidos de suporte abertos pelos utilizadores.'**
  String get adminSupportRequestsDescription;

  /// No description provided for @adminSupportSettingsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Contacto de suporte'**
  String get adminSupportSettingsTitle;

  /// No description provided for @adminSupportSettingsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Definir o número oficial de contacto usado no fluxo de recuperação de palavra-passe.'**
  String get adminSupportSettingsDescription;

  /// No description provided for @adminSupportSettingsHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração de contacto de suporte'**
  String get adminSupportSettingsHeadline;

  /// No description provided for @adminSupportSettingsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a configuração de suporte.'**
  String get adminSupportSettingsLoadError;

  /// No description provided for @adminSupportSettingsPhoneLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Número de suporte'**
  String get adminSupportSettingsPhoneLabel;

  /// No description provided for @adminSupportSettingsPhoneRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza o número de suporte.'**
  String get adminSupportSettingsPhoneRequiredError;

  /// No description provided for @adminSupportSettingsPhoneInvalidError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza um número de telefone válido.'**
  String get adminSupportSettingsPhoneInvalidError;

  /// No description provided for @adminSupportSettingsSaveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar número'**
  String get adminSupportSettingsSaveAction;

  /// No description provided for @adminSupportSettingsSaving.
  ///
  /// In pt_PT, this message translates to:
  /// **'A guardar…'**
  String get adminSupportSettingsSaving;

  /// No description provided for @adminSupportSettingsSaveSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Número de suporte atualizado com sucesso.'**
  String get adminSupportSettingsSaveSuccess;

  /// No description provided for @adminSupportSettingsSaveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar o número de suporte.'**
  String get adminSupportSettingsSaveError;

  /// No description provided for @adminSupportSettingsMissingAdminError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível identificar o utilizador autenticado para guardar a configuração.'**
  String get adminSupportSettingsMissingAdminError;

  /// No description provided for @adminSupportSettingsLastUpdatedUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última atualização indisponível.'**
  String get adminSupportSettingsLastUpdatedUnknown;

  /// No description provided for @adminSupportSettingsLastUpdated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última atualização: {updatedAt} por {updatedBy}.'**
  String adminSupportSettingsLastUpdated(Object updatedAt, Object updatedBy);

  /// No description provided for @supportRequestsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tickets de suporte'**
  String get supportRequestsTitle;

  /// No description provided for @supportRequestsEmptyState.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem tickets de suporte pendentes.'**
  String get supportRequestsEmptyState;

  /// No description provided for @supportRequestsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os tickets de suporte.'**
  String get supportRequestsLoadError;

  /// No description provided for @supportRequestsResolveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Marcar como resolvido'**
  String get supportRequestsResolveAction;

  /// No description provided for @supportRequestsResolving.
  ///
  /// In pt_PT, this message translates to:
  /// **'A resolver…'**
  String get supportRequestsResolving;

  /// No description provided for @supportRequestsResolveSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido marcado como resolvido.'**
  String get supportRequestsResolveSuccess;

  /// No description provided for @supportRequestsResolveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível resolver o pedido.'**
  String get supportRequestsResolveError;

  /// No description provided for @supportRequestsStatusOpen.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aberto'**
  String get supportRequestsStatusOpen;

  /// No description provided for @supportRequestsStatusResolved.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resolvido'**
  String get supportRequestsStatusResolved;

  /// No description provided for @supportRequestsStatusUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado desconhecido'**
  String get supportRequestsStatusUnknown;

  /// No description provided for @supportRequestsUnknownUser.
  ///
  /// In pt_PT, this message translates to:
  /// **'Utilizador sem identificação'**
  String get supportRequestsUnknownUser;

  /// No description provided for @supportRequestsUnknownRole.
  ///
  /// In pt_PT, this message translates to:
  /// **'Papel desconhecido'**
  String get supportRequestsUnknownRole;

  /// No description provided for @supportRequestsUnknownDate.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data indisponível'**
  String get supportRequestsUnknownDate;

  /// No description provided for @supportRequestsReference.
  ///
  /// In pt_PT, this message translates to:
  /// **'Referência {value}'**
  String supportRequestsReference(Object value);

  /// No description provided for @supportRequestsCardSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'{role} · pedido em {requestedAt}'**
  String supportRequestsCardSubtitle(Object role, Object requestedAt);

  /// No description provided for @adminUsersPasswordHelpOpenLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de password'**
  String get adminUsersPasswordHelpOpenLabel;

  /// No description provided for @adminUsersPasswordHelpResolvedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido resolvido'**
  String get adminUsersPasswordHelpResolvedLabel;

  /// No description provided for @adminStatusMissingConfigSupportPhone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Número de suporte não configurado'**
  String get adminStatusMissingConfigSupportPhone;

  /// No description provided for @adminStatusMissingConfigCtaSupportPhone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configurar contacto de suporte'**
  String get adminStatusMissingConfigCtaSupportPhone;

  /// No description provided for @managerNoPermissionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem acesso ao módulo'**
  String get managerNoPermissionTitle;

  /// No description provided for @managerNoPermissionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não tem permissões para aceder a esta área. Atualize as permissões ou contacte um administrador.'**
  String get managerNoPermissionDescription;

  /// No description provided for @managerPermissionsRefreshAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualizar permissões'**
  String get managerPermissionsRefreshAction;

  /// No description provided for @managerPermissionsUnconfiguredDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'As permissões deste manager ainda não foram configuradas. Peça ao administrador para aplicar um preset e volte a atualizar.'**
  String get managerPermissionsUnconfiguredDescription;

  /// No description provided for @adminManagerPermissionsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permissões de managers'**
  String get adminManagerPermissionsTitle;

  /// No description provided for @adminManagerPermissionsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Defina, por manager, os módulos e ações operacionais permitidos.'**
  String get adminManagerPermissionsDescription;

  /// No description provided for @adminManagerPermissionsHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração operacional de permissões'**
  String get adminManagerPermissionsHeadline;

  /// No description provided for @adminManagerPermissionsEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem managers disponíveis para configuração.'**
  String get adminManagerPermissionsEmpty;

  /// No description provided for @adminManagerPermissionsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os managers para configuração de permissões.'**
  String get adminManagerPermissionsLoadError;

  /// No description provided for @adminManagerPermissionsNeverUpdated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nunca atualizado'**
  String get adminManagerPermissionsNeverUpdated;

  /// No description provided for @adminManagerPermissionsUnknownActor.
  ///
  /// In pt_PT, this message translates to:
  /// **'ator desconhecido'**
  String get adminManagerPermissionsUnknownActor;

  /// No description provided for @adminManagerPermissionsUpdatedBy.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualizado em {updatedAt} por {updatedBy}'**
  String adminManagerPermissionsUpdatedBy(Object updatedAt, Object updatedBy);

  /// No description provided for @adminManagerPermissionsPresetReadOnly.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplicar preset leitura'**
  String get adminManagerPermissionsPresetReadOnly;

  /// No description provided for @adminManagerPermissionsPresetOperational.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplicar preset operacional'**
  String get adminManagerPermissionsPresetOperational;

  /// No description provided for @adminManagerPermissionsSaveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar permissões'**
  String get adminManagerPermissionsSaveAction;

  /// No description provided for @adminManagerPermissionsSaveSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permissões do manager atualizadas com sucesso.'**
  String get adminManagerPermissionsSaveSuccess;

  /// No description provided for @adminManagerPermissionsSaveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar as permissões do manager.'**
  String get adminManagerPermissionsSaveError;

  /// No description provided for @adminManagerPermissionsBulkApplied.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preset operacional aplicado aos managers não configurados.'**
  String get adminManagerPermissionsBulkApplied;

  /// No description provided for @adminManagerPermissionsConfigured.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configurado'**
  String get adminManagerPermissionsConfigured;

  /// No description provided for @adminManagerPermissionsUnconfigured.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não configurado'**
  String get adminManagerPermissionsUnconfigured;

  /// No description provided for @adminManagerPermissionsUnconfiguredCount.
  ///
  /// In pt_PT, this message translates to:
  /// **'{count} manager(s) sem configuração de permissões.'**
  String adminManagerPermissionsUnconfiguredCount(Object count);

  /// No description provided for @adminManagerPermissionsApplyOperationalToPending.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplicar preset operacional aos não configurados'**
  String get adminManagerPermissionsApplyOperationalToPending;

  /// No description provided for @managerPermissionViewTrips.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver viagens'**
  String get managerPermissionViewTrips;

  /// No description provided for @managerPermissionViewReports.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver relatórios'**
  String get managerPermissionViewReports;

  /// No description provided for @managerPermissionViewAudit.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver auditoria'**
  String get managerPermissionViewAudit;

  /// No description provided for @managerPermissionViewDrivers.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver motoristas'**
  String get managerPermissionViewDrivers;

  /// No description provided for @managerPermissionViewClients.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver clientes'**
  String get managerPermissionViewClients;

  /// No description provided for @managerPermissionViewSupportRequests.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver pedidos de suporte'**
  String get managerPermissionViewSupportRequests;

  /// No description provided for @managerPermissionCancelTripBySupport.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem por suporte'**
  String get managerPermissionCancelTripBySupport;

  /// No description provided for @managerPermissionUpdateTripSupport.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualizar suporte da viagem'**
  String get managerPermissionUpdateTripSupport;

  /// No description provided for @managerPermissionResolvePasswordHelpRequest.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resolver pedidos de password'**
  String get managerPermissionResolvePasswordHelpRequest;

  /// No description provided for @managerPermissionManageEvents.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gerir eventos'**
  String get managerPermissionManageEvents;

  /// No description provided for @managerPermissionAssignVehicleToDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atribuir viatura'**
  String get managerPermissionAssignVehicleToDriver;

  /// No description provided for @managerPermissionEditDriverStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar estado do motorista'**
  String get managerPermissionEditDriverStatus;

  /// No description provided for @retryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get retryAction;

  /// No description provided for @clientTripsLoadingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar histórico'**
  String get clientTripsLoadingTitle;

  /// No description provided for @clientTripsLoadingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A preparar as suas viagens mais recentes.'**
  String get clientTripsLoadingMessage;

  /// No description provided for @clientTripsEmptyAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir viagem'**
  String get clientTripsEmptyAction;

  /// No description provided for @clientTripsLoadingMoreMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar mais viagens...'**
  String get clientTripsLoadingMoreMessage;

  /// No description provided for @clientTripsMissingClientError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível obter o cliente autenticado.'**
  String get clientTripsMissingClientError;

  /// No description provided for @clientTripsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as viagens.'**
  String get clientTripsLoadError;

  /// No description provided for @commonEditAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar'**
  String get commonEditAction;

  /// No description provided for @commonCancelAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar'**
  String get commonCancelAction;

  /// No description provided for @reservationStatusScheduled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agendada'**
  String get reservationStatusScheduled;

  /// No description provided for @reservationStatusPending.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pendente'**
  String get reservationStatusPending;

  /// No description provided for @reservationStatusConfirmed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmada'**
  String get reservationStatusConfirmed;

  /// No description provided for @reservationStatusCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelada'**
  String get reservationStatusCancelled;

  /// No description provided for @reservationStatusFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Falhada'**
  String get reservationStatusFailed;

  /// No description provided for @reservationStatusCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluída'**
  String get reservationStatusCompleted;

  /// No description provided for @weekdayMondayShort.
  ///
  /// In pt_PT, this message translates to:
  /// **'Seg'**
  String get weekdayMondayShort;

  /// No description provided for @weekdayTuesdayShort.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ter'**
  String get weekdayTuesdayShort;

  /// No description provided for @weekdayWednesdayShort.
  ///
  /// In pt_PT, this message translates to:
  /// **'Qua'**
  String get weekdayWednesdayShort;

  /// No description provided for @weekdayThursdayShort.
  ///
  /// In pt_PT, this message translates to:
  /// **'Qui'**
  String get weekdayThursdayShort;

  /// No description provided for @weekdayFridayShort.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sex'**
  String get weekdayFridayShort;

  /// No description provided for @weekdaySaturdayShort.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sáb'**
  String get weekdaySaturdayShort;

  /// No description provided for @weekdaySundayShort.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dom'**
  String get weekdaySundayShort;

  /// No description provided for @weekdayMondayLong.
  ///
  /// In pt_PT, this message translates to:
  /// **'Segunda'**
  String get weekdayMondayLong;

  /// No description provided for @weekdayTuesdayLong.
  ///
  /// In pt_PT, this message translates to:
  /// **'Terça'**
  String get weekdayTuesdayLong;

  /// No description provided for @weekdayWednesdayLong.
  ///
  /// In pt_PT, this message translates to:
  /// **'Quarta'**
  String get weekdayWednesdayLong;

  /// No description provided for @weekdayThursdayLong.
  ///
  /// In pt_PT, this message translates to:
  /// **'Quinta'**
  String get weekdayThursdayLong;

  /// No description provided for @weekdayFridayLong.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sexta'**
  String get weekdayFridayLong;

  /// No description provided for @weekdaySaturdayLong.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sábado'**
  String get weekdaySaturdayLong;

  /// No description provided for @weekdaySundayLong.
  ///
  /// In pt_PT, this message translates to:
  /// **'Domingo'**
  String get weekdaySundayLong;

  /// No description provided for @placeSelectionLoadingDetails.
  ///
  /// In pt_PT, this message translates to:
  /// **'A obter detalhes do local...'**
  String get placeSelectionLoadingDetails;

  /// No description provided for @placeSelectionPickupPermissionRationale.
  ///
  /// In pt_PT, this message translates to:
  /// **'Precisamos da localização para sugerir a recolha. Escreve a morada manualmente.'**
  String get placeSelectionPickupPermissionRationale;

  /// No description provided for @placeSelectionCurrentLocationError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível obter a localização atual.'**
  String get placeSelectionCurrentLocationError;

  /// No description provided for @placeSelectionPickupSuggestionsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível obter sugestões de recolha.'**
  String get placeSelectionPickupSuggestionsError;

  /// No description provided for @placeSelectionPickupSelectedPlaceError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível obter a recolha selecionada.'**
  String get placeSelectionPickupSelectedPlaceError;

  /// No description provided for @placeSelectionPickupMapUpdateError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar a recolha no mapa.'**
  String get placeSelectionPickupMapUpdateError;

  /// No description provided for @placeSelectionDestinationSuggestionsError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível obter sugestões de destino.'**
  String get placeSelectionDestinationSuggestionsError;

  /// No description provided for @placeSelectionDestinationSelectedPlaceError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível obter o destino selecionado.'**
  String get placeSelectionDestinationSelectedPlaceError;

  /// No description provided for @placeSelectionDestinationMapUpdateError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atualizar o destino no mapa.'**
  String get placeSelectionDestinationMapUpdateError;

  /// No description provided for @transportTypeLoadFailed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar tipos de transporte.'**
  String get transportTypeLoadFailed;

  /// No description provided for @transportTypeStandardDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens do dia a dia com conforto.'**
  String get transportTypeStandardDescription;

  /// No description provided for @transportTypeXlVanDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Mais espaço para grupos ou bagagem.'**
  String get transportTypeXlVanDescription;

  /// No description provided for @transportTypePremiumDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conforto extra e prioridade no serviço.'**
  String get transportTypePremiumDescription;

  /// No description provided for @transportTypeFallbackDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'{typeName} disponível para esta viagem.'**
  String transportTypeFallbackDescription(Object typeName);

  /// No description provided for @transportTypeEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não há tipos disponíveis.'**
  String get transportTypeEmptyTitle;

  /// No description provided for @transportTypeEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Vamos continuar com o modo standard.'**
  String get transportTypeEmptyDescription;

  /// No description provided for @transportTypeFallbackContinueWith.
  ///
  /// In pt_PT, this message translates to:
  /// **'Vamos continuar com {typeName}.'**
  String transportTypeFallbackContinueWith(Object typeName);

  /// No description provided for @operationalReservationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reservas operacionais'**
  String get operationalReservationsTitle;

  /// No description provided for @operationalReservationsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agende viagens futuras para clientes e atribua um motorista.'**
  String get operationalReservationsDescription;

  /// No description provided for @operationalReservationsCreateAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nova reserva'**
  String get operationalReservationsCreateAction;

  /// No description provided for @operationalReservationsEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem reservas operacionais futuras.'**
  String get operationalReservationsEmptyTitle;

  /// No description provided for @operationalReservationsEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'As reservas agendadas pela equipa interna vão aparecer aqui.'**
  String get operationalReservationsEmptyDescription;

  /// No description provided for @operationalReservationsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as reservas operacionais.'**
  String get operationalReservationsLoadError;

  /// No description provided for @operationalReservationsCancelDialogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar reserva?'**
  String get operationalReservationsCancelDialogTitle;

  /// No description provided for @operationalReservationsCancelDialogDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'A reserva será cancelada e deixará de poder ativar uma viagem.'**
  String get operationalReservationsCancelDialogDescription;

  /// No description provided for @operationalReservationsCancelAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar reserva'**
  String get operationalReservationsCancelAction;

  /// No description provided for @operationalReservationsCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reserva cancelada.'**
  String get operationalReservationsCancelled;

  /// No description provided for @operationalReservationsCancelError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível cancelar a reserva.'**
  String get operationalReservationsCancelError;

  /// No description provided for @operationalReservationsEditAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar'**
  String get operationalReservationsEditAction;

  /// No description provided for @operationalReservationsFormCreateTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nova reserva operacional'**
  String get operationalReservationsFormCreateTitle;

  /// No description provided for @operationalReservationsFormEditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar reserva operacional'**
  String get operationalReservationsFormEditTitle;

  /// No description provided for @operationalReservationsClientLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get operationalReservationsClientLabel;

  /// No description provided for @operationalReservationsDriverLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get operationalReservationsDriverLabel;

  /// No description provided for @operationalReservationsScheduledAtLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data e hora'**
  String get operationalReservationsScheduledAtLabel;

  /// No description provided for @operationalReservationsPickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha'**
  String get operationalReservationsPickupLabel;

  /// No description provided for @operationalReservationsDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get operationalReservationsDestinationLabel;

  /// No description provided for @operationalReservationsTransportTypeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo de transporte'**
  String get operationalReservationsTransportTypeLabel;

  /// No description provided for @operationalReservationsRequiredFieldError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha todos os campos obrigatórios.'**
  String get operationalReservationsRequiredFieldError;

  /// No description provided for @operationalReservationsAssignmentUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista selecionado não está disponível para este horário.'**
  String get operationalReservationsAssignmentUnavailable;

  /// No description provided for @operationalReservationsSaveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar a reserva.'**
  String get operationalReservationsSaveError;

  /// No description provided for @operationalReservationsPickPlace.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar local'**
  String get operationalReservationsPickPlace;

  /// No description provided for @managerHomeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Operações'**
  String get managerHomeTitle;

  /// No description provided for @managerHomeHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Centro Operacional'**
  String get managerHomeHeadline;

  /// No description provided for @managerHomeDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acesso rápido a suporte de viagens e gestão operacional de motoristas.'**
  String get managerHomeDescription;

  /// No description provided for @managerHomeModulesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Módulos'**
  String get managerHomeModulesTitle;

  /// No description provided for @managerHomeModuleChatsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chats de viagem'**
  String get managerHomeModuleChatsTitle;

  /// No description provided for @managerHomeModuleChatsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Inbox operacional para chats de viagens.'**
  String get managerHomeModuleChatsDescription;

  /// No description provided for @managerHomeModuleTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens Operacionais'**
  String get managerHomeModuleTripsTitle;

  /// No description provided for @managerHomeModuleTripsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhe viagens e execute ações de suporte.'**
  String get managerHomeModuleTripsDescription;

  /// No description provided for @managerHomeModuleSupportRequestsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tickets de suporte'**
  String get managerHomeModuleSupportRequestsTitle;

  /// No description provided for @managerHomeModuleSupportRequestsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resolva pedidos operacionais de recuperação de acesso.'**
  String get managerHomeModuleSupportRequestsDescription;

  /// No description provided for @managerHomeModuleDriversTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motoristas'**
  String get managerHomeModuleDriversTitle;

  /// No description provided for @managerHomeModuleDriversDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gerir estado operacional e atribuições de viaturas.'**
  String get managerHomeModuleDriversDescription;

  /// No description provided for @managerDriversListTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Lista de motoristas'**
  String get managerDriversListTitle;

  /// No description provided for @managerDriversEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas para apresentar.'**
  String get managerDriversEmptyTitle;

  /// No description provided for @managerDriversEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Quando existirem motoristas configurados, aparecem aqui para gestão operacional.'**
  String get managerDriversEmptyDescription;

  /// No description provided for @managerHomeModuleReportsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Relatórios'**
  String get managerHomeModuleReportsTitle;

  /// No description provided for @managerHomeModuleReportsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Consultar indicadores operacionais com filtros.'**
  String get managerHomeModuleReportsDescription;

  /// No description provided for @managerHomeModuleAuditTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Auditoria'**
  String get managerHomeModuleAuditTitle;

  /// No description provided for @managerHomeModuleAuditDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Consultar ações administrativas auditáveis.'**
  String get managerHomeModuleAuditDescription;

  /// No description provided for @managerHomeModuleEventsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Eventos'**
  String get managerHomeModuleEventsTitle;

  /// No description provided for @managerHomeModuleEventsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gerir alertas e eventos operacionais.'**
  String get managerHomeModuleEventsDescription;

  /// No description provided for @managerHomeModuleLockedNote.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bloqueado pelo administrador'**
  String get managerHomeModuleLockedNote;

  /// No description provided for @managerHomeLockedModuleDialogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Módulo bloqueado'**
  String get managerHomeLockedModuleDialogTitle;

  /// No description provided for @managerHomeLockedModuleDialogMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bloqueado pelo administrador. Contacte o administrador para desbloquear este módulo.'**
  String get managerHomeLockedModuleDialogMessage;

  /// No description provided for @managerHomePermissionsPendingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permissões por configurar'**
  String get managerHomePermissionsPendingTitle;

  /// No description provided for @managerHomeNoModulesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem acesso a módulos'**
  String get managerHomeNoModulesTitle;

  /// No description provided for @managerHomeNoModulesDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todos os módulos operacionais estão bloqueados pelo administrador.'**
  String get managerHomeNoModulesDescription;

  /// No description provided for @managerTripsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens Operacionais'**
  String get managerTripsTitle;

  /// No description provided for @managerTripsFilterOpen.
  ///
  /// In pt_PT, this message translates to:
  /// **'Em curso'**
  String get managerTripsFilterOpen;

  /// No description provided for @managerTripsFilterFinalized.
  ///
  /// In pt_PT, this message translates to:
  /// **'Finalizadas'**
  String get managerTripsFilterFinalized;

  /// No description provided for @managerTripsFilterCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Canceladas'**
  String get managerTripsFilterCancelled;

  /// No description provided for @managerTripsEmptyState.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagens operacionais para apresentar.'**
  String get managerTripsEmptyState;

  /// No description provided for @managerTripsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as viagens operacionais.'**
  String get managerTripsLoadError;

  /// No description provided for @managerTripSupportStatusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado suporte'**
  String get managerTripSupportStatusLabel;

  /// No description provided for @managerTripNoteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nota'**
  String get managerTripNoteLabel;

  /// No description provided for @managerTripReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get managerTripReasonLabel;

  /// No description provided for @managerTripTechnicalCodeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Código técnico'**
  String get managerTripTechnicalCodeLabel;

  /// No description provided for @managerTripUnfulfilledReasonUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indisponível.'**
  String get managerTripUnfulfilledReasonUnavailable;

  /// No description provided for @managerTripUnfulfilledNoLocationsWithinKm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem localizações de motoristas num raio de {km} km.'**
  String managerTripUnfulfilledNoLocationsWithinKm(Object km);

  /// No description provided for @managerTripUnfulfilledNoAvailableNearPickupWithinKm.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas disponíveis perto da recolha num raio de {km} km.'**
  String managerTripUnfulfilledNoAvailableNearPickupWithinKm(Object km);

  /// No description provided for @managerTripUnfulfilledPickupMissing.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ponto de recolha inválido ou em falta.'**
  String get managerTripUnfulfilledPickupMissing;

  /// No description provided for @managerTripUnfulfilledDestinationMissing.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino inválido ou em falta.'**
  String get managerTripUnfulfilledDestinationMissing;

  /// No description provided for @managerTripUnfulfilledNoAvailableDriversStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem motoristas disponíveis neste momento.'**
  String get managerTripUnfulfilledNoAvailableDriversStatus;

  /// No description provided for @managerTripUnfulfilledNoVehicleAssignmentForNearbyDrivers.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os motoristas próximos não têm viatura atribuída.'**
  String get managerTripUnfulfilledNoVehicleAssignmentForNearbyDrivers;

  /// No description provided for @managerTripUnfulfilledNearbyDriversBusy.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os motoristas próximos estão ocupados.'**
  String get managerTripUnfulfilledNearbyDriversBusy;

  /// No description provided for @managerTripUnfulfilledNearbyDriversReservationConflict.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os motoristas próximos têm conflito com reservas.'**
  String get managerTripUnfulfilledNearbyDriversReservationConflict;

  /// No description provided for @managerTripUnfulfilledNearbyDriversReservedInBatch.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os motoristas próximos ficaram reservados noutra atribuição.'**
  String get managerTripUnfulfilledNearbyDriversReservedInBatch;

  /// No description provided for @managerTripUnfulfilledNoAssignableCandidate.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível atribuir motorista e viatura elegíveis.'**
  String get managerTripUnfulfilledNoAssignableCandidate;

  /// No description provided for @managerTripUnfulfilledNoEligibleCandidates.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foram encontrados candidatos elegíveis para atribuição.'**
  String get managerTripUnfulfilledNoEligibleCandidates;

  /// No description provided for @managerTripUnfulfilledDriverTimeout.
  ///
  /// In pt_PT, this message translates to:
  /// **'O motorista atribuído não aceitou dentro do tempo limite.'**
  String get managerTripUnfulfilledDriverTimeout;

  /// No description provided for @managerTripUnfulfilledReasonUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motorista disponível (motivo operacional não mapeado).'**
  String get managerTripUnfulfilledReasonUnknown;

  /// No description provided for @driverBackgroundTrackingDisclosureTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permitir localização em segundo plano'**
  String get driverBackgroundTrackingDisclosureTitle;

  /// No description provided for @driverBackgroundTrackingDisclosureMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Durante uma viagem ativa, precisamos da tua localização em segundo plano para atualizar o cliente e a operação, mesmo com a app minimizada. Fora de viagem ativa, a app não usa localização em segundo plano.'**
  String get driverBackgroundTrackingDisclosureMessage;

  /// No description provided for @driverBackgroundTrackingDisclosureContinue.
  ///
  /// In pt_PT, this message translates to:
  /// **'Continuar'**
  String get driverBackgroundTrackingDisclosureContinue;

  /// No description provided for @driverBackgroundTrackingDisclosureDismiss.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agora não'**
  String get driverBackgroundTrackingDisclosureDismiss;

  /// No description provided for @driverBackgroundTrackingDisabledTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Localização em segundo plano desativada'**
  String get driverBackgroundTrackingDisabledTitle;

  /// No description provided for @driverBackgroundTrackingDisabledMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Com a permissão atual, a viagem só é atualizada enquanto a app estiver aberta. Permita “Sempre” nas Definições para continuar a partilhar localização em segundo plano durante a viagem.'**
  String get driverBackgroundTrackingDisabledMessage;

  /// No description provided for @driverBackgroundTrackingPermissionMissingTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Localização do motorista desativada'**
  String get driverBackgroundTrackingPermissionMissingTitle;

  /// No description provided for @driverBackgroundTrackingPermissionMissingMessage.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permite o acesso à localização para atualizar a viagem atual. Depois ativa a opção “Sempre” para continuar a partilhar localização em segundo plano com a app minimizada.'**
  String get driverBackgroundTrackingPermissionMissingMessage;

  /// No description provided for @driverBackgroundTrackingPermissionAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Permitir localização'**
  String get driverBackgroundTrackingPermissionAction;

  /// No description provided for @driverBackgroundTrackingOpenSettingsAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir Definições'**
  String get driverBackgroundTrackingOpenSettingsAction;

  /// No description provided for @saveActionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar'**
  String get saveActionLabel;

  /// No description provided for @saveSuccessLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Alterações guardadas.'**
  String get saveSuccessLabel;

  /// No description provided for @saveErrorLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar as alterações.'**
  String get saveErrorLabel;

  /// No description provided for @retryActionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tentar novamente'**
  String get retryActionLabel;

  /// No description provided for @tripPackageManagementTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pacotes de viagem'**
  String get tripPackageManagementTitle;

  /// No description provided for @tripPackageManagementDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Crie e mantenha pacotes pré-pagos com destino, preço fixo e reserva operacional imediata.'**
  String get tripPackageManagementDescription;

  /// No description provided for @tripPackageManagementHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Catálogo de pacotes'**
  String get tripPackageManagementHeadline;

  /// No description provided for @tripPackageManagementCreateAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Criar pacote'**
  String get tripPackageManagementCreateAction;

  /// No description provided for @tripPackageManagementEditAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Editar pacote'**
  String get tripPackageManagementEditAction;

  /// No description provided for @tripPackageManagementPhotoAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolher fotografia'**
  String get tripPackageManagementPhotoAction;

  /// No description provided for @tripPackageManagementNameLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nome do pacote'**
  String get tripPackageManagementNameLabel;

  /// No description provided for @tripPackageManagementNameError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza um nome com pelo menos 3 caracteres.'**
  String get tripPackageManagementNameError;

  /// No description provided for @tripPackageManagementDescriptionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Descrição'**
  String get tripPackageManagementDescriptionLabel;

  /// No description provided for @tripPackageManagementDescriptionError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza uma descrição com pelo menos 10 caracteres.'**
  String get tripPackageManagementDescriptionError;

  /// No description provided for @tripPackageManagementOneWayPriceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço só ida'**
  String get tripPackageManagementOneWayPriceLabel;

  /// No description provided for @tripPackageManagementRoundTripPriceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço ida e volta'**
  String get tripPackageManagementRoundTripPriceLabel;

  /// No description provided for @tripPackageManagementPriceError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza um preço válido.'**
  String get tripPackageManagementPriceError;

  /// No description provided for @tripPackageManagementRoundTripPriceError.
  ///
  /// In pt_PT, this message translates to:
  /// **'O preço ida e volta tem de ser superior ao preço só ida.'**
  String get tripPackageManagementRoundTripPriceError;

  /// No description provided for @tripPackageManagementTransportTypeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo de transporte'**
  String get tripPackageManagementTransportTypeLabel;

  /// No description provided for @tripPackageManagementTransportTypeError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione um tipo de transporte.'**
  String get tripPackageManagementTransportTypeError;

  /// No description provided for @tripPackageManagementDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino fixo'**
  String get tripPackageManagementDestinationLabel;

  /// No description provided for @tripPackageManagementDestinationPlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha o destino do pacote'**
  String get tripPackageManagementDestinationPlaceholder;

  /// No description provided for @tripPackageManagementDestinationAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolher destino'**
  String get tripPackageManagementDestinationAction;

  /// No description provided for @tripPackageManagementCheckoutCopyLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Texto de checkout'**
  String get tripPackageManagementCheckoutCopyLabel;

  /// No description provided for @tripPackageManagementCheckoutCopyError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza o texto apresentado no checkout.'**
  String get tripPackageManagementCheckoutCopyError;

  /// No description provided for @tripPackageManagementActiveLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pacote ativo'**
  String get tripPackageManagementActiveLabel;

  /// No description provided for @tripPackageManagementPhotoPlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Adicione uma fotografia para apresentar o pacote.'**
  String get tripPackageManagementPhotoPlaceholder;

  /// No description provided for @tripPackageManagementEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem pacotes configurados.'**
  String get tripPackageManagementEmpty;

  /// No description provided for @tripPackageManagementDeactivateAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Desativar'**
  String get tripPackageManagementDeactivateAction;

  /// No description provided for @tripPackageManagementActivateAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ativar'**
  String get tripPackageManagementActivateAction;

  /// No description provided for @tripPackageManagementActiveChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ativo'**
  String get tripPackageManagementActiveChip;

  /// No description provided for @tripPackageManagementInactiveChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Inativo'**
  String get tripPackageManagementInactiveChip;

  /// No description provided for @tripPackageManagementLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os pacotes.'**
  String get tripPackageManagementLoadError;

  /// No description provided for @tripPackageManagementTransportTypeLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os tipos de transporte.'**
  String get tripPackageManagementTransportTypeLoadError;

  /// No description provided for @managerHomeModuleTripPackagesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pacotes'**
  String get managerHomeModuleTripPackagesTitle;

  /// No description provided for @managerHomeModuleTripPackagesDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gerir catálogo, preços e estado operacional dos pacotes.'**
  String get managerHomeModuleTripPackagesDescription;

  /// No description provided for @managerPermissionManageTripPackages.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gerir pacotes de viagem'**
  String get managerPermissionManageTripPackages;

  /// No description provided for @clientDashboardTripPackagesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pacotes'**
  String get clientDashboardTripPackagesTitle;

  /// No description provided for @tripPackageLocationPickerEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquise uma morada para escolher a localização.'**
  String get tripPackageLocationPickerEmpty;

  /// No description provided for @tripPackageLocationPickerError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as localizações.'**
  String get tripPackageLocationPickerError;

  /// No description provided for @clientTripPackagesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pacotes de viagem'**
  String get clientTripPackagesTitle;

  /// No description provided for @clientTripPackagesHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha um pacote pré-pago.'**
  String get clientTripPackagesHeadline;

  /// No description provided for @clientTripPackagesDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reserve já a ida ou ida e volta com preço fixo e destino definido.'**
  String get clientTripPackagesDescription;

  /// No description provided for @clientTripPackagesCatalogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Catálogo disponível'**
  String get clientTripPackagesCatalogTitle;

  /// No description provided for @clientTripPackagesEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem pacotes ativos neste momento.'**
  String get clientTripPackagesEmpty;

  /// No description provided for @clientTripPackagesBookingsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'As minhas marcações de pacote'**
  String get clientTripPackagesBookingsTitle;

  /// No description provided for @clientTripPackagesBookingsEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não tem compras de pacote.'**
  String get clientTripPackagesBookingsEmpty;

  /// No description provided for @clientTripPackagesLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os pacotes.'**
  String get clientTripPackagesLoadError;

  /// No description provided for @tripPackageBookingStatusConfirmed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmado'**
  String get tripPackageBookingStatusConfirmed;

  /// No description provided for @tripPackageBookingStatusPartiallyUsed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Parcialmente utilizado'**
  String get tripPackageBookingStatusPartiallyUsed;

  /// No description provided for @tripPackageBookingStatusPartiallyCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Volta cancelada'**
  String get tripPackageBookingStatusPartiallyCancelled;

  /// No description provided for @tripPackageBookingStatusCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluído'**
  String get tripPackageBookingStatusCompleted;

  /// No description provided for @tripPackageBookingStatusCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelado'**
  String get tripPackageBookingStatusCancelled;

  /// No description provided for @tripPackageBookingStatusOpsException.
  ///
  /// In pt_PT, this message translates to:
  /// **'A aguardar operação'**
  String get tripPackageBookingStatusOpsException;

  /// No description provided for @tripPackageBookingModeOneWay.
  ///
  /// In pt_PT, this message translates to:
  /// **'Só ida'**
  String get tripPackageBookingModeOneWay;

  /// No description provided for @tripPackageBookingModeRoundTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ida e volta'**
  String get tripPackageBookingModeRoundTrip;

  /// No description provided for @clientTripPackageBookingSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhes da marcação'**
  String get clientTripPackageBookingSectionTitle;

  /// No description provided for @clientTripPackagePickupLocationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Local de recolha'**
  String get clientTripPackagePickupLocationLabel;

  /// No description provided for @clientTripPackagePickupLocationPlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha o local de recolha'**
  String get clientTripPackagePickupLocationPlaceholder;

  /// No description provided for @clientTripPackageOutboundTimeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora da ida'**
  String get clientTripPackageOutboundTimeLabel;

  /// No description provided for @clientTripPackageReturnTimeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora da volta'**
  String get clientTripPackageReturnTimeLabel;

  /// No description provided for @clientTripPackageTimePlaceholder.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha data e hora'**
  String get clientTripPackageTimePlaceholder;

  /// No description provided for @clientTripPackageSelectedPriceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço selecionado'**
  String get clientTripPackageSelectedPriceLabel;

  /// No description provided for @clientTripPackageConfirmAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar pacote'**
  String get clientTripPackageConfirmAction;

  /// No description provided for @clientTripPackageValidationError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha a recolha e os horários obrigatórios.'**
  String get clientTripPackageValidationError;

  /// No description provided for @clientTripPackageConfirmError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível confirmar o pacote.'**
  String get clientTripPackageConfirmError;

  /// No description provided for @clientTripPackageBookingDetailTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhe do pacote'**
  String get clientTripPackageBookingDetailTitle;

  /// No description provided for @clientTripPackageRefundedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Valor reembolsado'**
  String get clientTripPackageRefundedLabel;

  /// No description provided for @clientTripPackageCancelBookingAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar pacote'**
  String get clientTripPackageCancelBookingAction;

  /// No description provided for @clientTripPackageCancelReturnAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar volta'**
  String get clientTripPackageCancelReturnAction;

  /// No description provided for @tripPackageLegStatusReserved.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reservado'**
  String get tripPackageLegStatusReserved;

  /// No description provided for @tripPackageLegStatusActivating.
  ///
  /// In pt_PT, this message translates to:
  /// **'A ativar'**
  String get tripPackageLegStatusActivating;

  /// No description provided for @tripPackageLegStatusTripCreated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem criada'**
  String get tripPackageLegStatusTripCreated;

  /// No description provided for @tripPackageLegStatusCancelled.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelado'**
  String get tripPackageLegStatusCancelled;

  /// No description provided for @tripPackageLegStatusCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluído'**
  String get tripPackageLegStatusCompleted;

  /// No description provided for @tripPackageLegStatusOpsException.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exceção operacional'**
  String get tripPackageLegStatusOpsException;

  /// No description provided for @clientTripPackageViewTripAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver viagem'**
  String get clientTripPackageViewTripAction;

  /// No description provided for @clientTripPackageIncludedBanner.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incluído num pacote pré-pago. Esta viagem não gera nova cobrança.'**
  String get clientTripPackageIncludedBanner;

  /// No description provided for @operationalIncidentsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incidentes operacionais'**
  String get operationalIncidentsTitle;

  /// No description provided for @operationalIncidentsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reveja desvios, movimento pós-serviço e utilização operacional não autorizada.'**
  String get operationalIncidentsDescription;

  /// No description provided for @operationalMonitoringSettingsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração de monitorização operacional'**
  String get operationalMonitoringSettingsTitle;

  /// No description provided for @operationalMonitoringSettingsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste raios, tolerâncias e limiares usados na deteção e revisão de incidentes operacionais.'**
  String get operationalMonitoringSettingsDescription;

  /// No description provided for @operationalMonitoringSettingsHeadline.
  ///
  /// In pt_PT, this message translates to:
  /// **'Parâmetros operacionais dos incidentes'**
  String get operationalMonitoringSettingsHeadline;

  /// No description provided for @operationalMonitoringSettingsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a configuração de monitorização operacional.'**
  String get operationalMonitoringSettingsLoadError;

  /// No description provided for @operationalMonitoringSettingsMissingConfigWarning.
  ///
  /// In pt_PT, this message translates to:
  /// **'A configuração ainda não existe. Preencha os campos para criar o documento canónico.'**
  String get operationalMonitoringSettingsMissingConfigWarning;

  /// No description provided for @operationalMonitoringSettingsValidationRequired.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preencha um valor para este parâmetro.'**
  String get operationalMonitoringSettingsValidationRequired;

  /// No description provided for @operationalMonitoringSettingsValidationInvalid.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza um número válido.'**
  String get operationalMonitoringSettingsValidationInvalid;

  /// No description provided for @operationalMonitoringSettingsValidationOutOfRange.
  ///
  /// In pt_PT, this message translates to:
  /// **'O valor está fora do intervalo permitido para este parâmetro.'**
  String get operationalMonitoringSettingsValidationOutOfRange;

  /// No description provided for @operationalMonitoringSettingsSaveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar parâmetros'**
  String get operationalMonitoringSettingsSaveAction;

  /// No description provided for @operationalMonitoringSettingsSaving.
  ///
  /// In pt_PT, this message translates to:
  /// **'A guardar...'**
  String get operationalMonitoringSettingsSaving;

  /// No description provided for @operationalMonitoringSettingsSaveSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configuração operacional atualizada com sucesso.'**
  String get operationalMonitoringSettingsSaveSuccess;

  /// No description provided for @operationalMonitoringSettingsSaveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível guardar a configuração operacional.'**
  String get operationalMonitoringSettingsSaveError;

  /// No description provided for @operationalMonitoringSettingsMissingAdminError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível identificar o utilizador autenticado para guardar a configuração.'**
  String get operationalMonitoringSettingsMissingAdminError;

  /// No description provided for @operationalMonitoringSettingsLastUpdatedUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última atualização indisponível.'**
  String get operationalMonitoringSettingsLastUpdatedUnknown;

  /// No description provided for @operationalMonitoringSettingsLastUpdated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última atualização: {dateLabel} por {updatedBy}'**
  String operationalMonitoringSettingsLastUpdated(
    Object dateLabel,
    Object updatedBy,
  );

  /// No description provided for @operationalMonitoringSettingsGeofenceTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Geofences de contexto'**
  String get operationalMonitoringSettingsGeofenceTitle;

  /// No description provided for @operationalMonitoringSettingsGeofenceBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'As geofences de base e de serviço continuam a ser lidas do documento canónico. Este ecrã expõe os parâmetros numéricos usados pela deteção.'**
  String get operationalMonitoringSettingsGeofenceBody;

  /// No description provided for @operationalMonitoringSettingsConfiguredLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Configurado'**
  String get operationalMonitoringSettingsConfiguredLabel;

  /// No description provided for @operationalMonitoringSettingsNotConfiguredLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não configurado'**
  String get operationalMonitoringSettingsNotConfiguredLabel;

  /// No description provided for @operationalMonitoringSettingsBaseGeofenceStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Geofence base: {statusLabel}'**
  String operationalMonitoringSettingsBaseGeofenceStatus(Object statusLabel);

  /// No description provided for @operationalMonitoringSettingsServiceGeofencesStatus.
  ///
  /// In pt_PT, this message translates to:
  /// **'Geofences de serviço: {count}'**
  String operationalMonitoringSettingsServiceGeofencesStatus(Object count);

  /// No description provided for @operationalMonitoringSettingsSectionDeviationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Desvio em viagem ativa'**
  String get operationalMonitoringSettingsSectionDeviationTitle;

  /// No description provided for @operationalMonitoringSettingsSectionDeviationBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Controla o corredor esperado, o tempo sustentado de desvio e as tolerâncias de distância usadas como sinal complementar.'**
  String get operationalMonitoringSettingsSectionDeviationBody;

  /// No description provided for @operationalMonitoringSettingsRouteDeviationCorridorLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Corredor de desvio da rota (m)'**
  String get operationalMonitoringSettingsRouteDeviationCorridorLabel;

  /// No description provided for @operationalMonitoringSettingsRouteDeviationCorridorHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância máxima ao percurso esperado antes de iniciar contagem de desvio.'**
  String get operationalMonitoringSettingsRouteDeviationCorridorHelper;

  /// No description provided for @operationalMonitoringSettingsSustainedDeviationThresholdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo sustentado de desvio (s)'**
  String get operationalMonitoringSettingsSustainedDeviationThresholdLabel;

  /// No description provided for @operationalMonitoringSettingsSustainedDeviationThresholdHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo mínimo fora do corredor para abrir incidente de viagem ativa.'**
  String get operationalMonitoringSettingsSustainedDeviationThresholdHelper;

  /// No description provided for @operationalMonitoringSettingsActiveTripVarianceKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tolerância de variância em viagem (km)'**
  String get operationalMonitoringSettingsActiveTripVarianceKmLabel;

  /// No description provided for @operationalMonitoringSettingsActiveTripVarianceKmHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sinal de apoio para comparar distância esperada vs. real em viagem.'**
  String get operationalMonitoringSettingsActiveTripVarianceKmHelper;

  /// No description provided for @operationalMonitoringSettingsActiveTripVariancePctLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tolerância de variância em viagem (%)'**
  String get operationalMonitoringSettingsActiveTripVariancePctLabel;

  /// No description provided for @operationalMonitoringSettingsActiveTripVariancePctHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Percentagem máxima de variância usada como evidência complementar.'**
  String get operationalMonitoringSettingsActiveTripVariancePctHelper;

  /// No description provided for @operationalMonitoringSettingsSectionPostDropoffTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pós-drop-off'**
  String get operationalMonitoringSettingsSectionPostDropoffTitle;

  /// No description provided for @operationalMonitoringSettingsSectionPostDropoffBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Define o raio de espera após entrega, o período de graça e a tolerância ao regresso à base.'**
  String get operationalMonitoringSettingsSectionPostDropoffBody;

  /// No description provided for @operationalMonitoringSettingsDropoffRadiusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Raio de espera após drop-off (m)'**
  String get operationalMonitoringSettingsDropoffRadiusLabel;

  /// No description provided for @operationalMonitoringSettingsDropoffRadiusHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Zona considerada conforme enquanto o motorista permanece junto ao ponto de entrega.'**
  String get operationalMonitoringSettingsDropoffRadiusHelper;

  /// No description provided for @operationalMonitoringSettingsPostDropoffGraceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Período de graça pós-drop-off (min)'**
  String get operationalMonitoringSettingsPostDropoffGraceLabel;

  /// No description provided for @operationalMonitoringSettingsPostDropoffGraceHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo concedido após chegada ao destino antes de avaliar incumprimento.'**
  String get operationalMonitoringSettingsPostDropoffGraceHelper;

  /// No description provided for @operationalMonitoringSettingsPostDropoffAllowanceKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Movimento local permitido após drop-off (km)'**
  String get operationalMonitoringSettingsPostDropoffAllowanceKmLabel;

  /// No description provided for @operationalMonitoringSettingsPostDropoffAllowanceKmHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Margem local aceite antes de considerar desvio operacional após entrega.'**
  String get operationalMonitoringSettingsPostDropoffAllowanceKmHelper;

  /// No description provided for @operationalMonitoringSettingsPostDropoffVarianceKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tolerância de regresso à base (km)'**
  String get operationalMonitoringSettingsPostDropoffVarianceKmLabel;

  /// No description provided for @operationalMonitoringSettingsPostDropoffVarianceKmHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Diferença máxima em km no percurso esperado de regresso.'**
  String get operationalMonitoringSettingsPostDropoffVarianceKmHelper;

  /// No description provided for @operationalMonitoringSettingsPostDropoffVariancePctLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tolerância de regresso à base (%)'**
  String get operationalMonitoringSettingsPostDropoffVariancePctLabel;

  /// No description provided for @operationalMonitoringSettingsPostDropoffVariancePctHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Diferença máxima em percentagem no percurso esperado de regresso.'**
  String get operationalMonitoringSettingsPostDropoffVariancePctHelper;

  /// No description provided for @operationalMonitoringSettingsSectionNoTripTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem ativa'**
  String get operationalMonitoringSettingsSectionNoTripTitle;

  /// No description provided for @operationalMonitoringSettingsSectionNoTripBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aplica-se ao contexto operacional sem viagem nem nova atribuição imediata.'**
  String get operationalMonitoringSettingsSectionNoTripBody;

  /// No description provided for @operationalMonitoringSettingsNoTripAllowanceKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Movimento local permitido sem viagem (km)'**
  String get operationalMonitoringSettingsNoTripAllowanceKmLabel;

  /// No description provided for @operationalMonitoringSettingsNoTripAllowanceKmHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Margem local tolerada antes de gerar incidente sem viagem ativa.'**
  String get operationalMonitoringSettingsNoTripAllowanceKmHelper;

  /// No description provided for @operationalMonitoringSettingsNoTripGraceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Período de graça sem viagem (min)'**
  String get operationalMonitoringSettingsNoTripGraceLabel;

  /// No description provided for @operationalMonitoringSettingsNoTripGraceHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo antes de vigiar movimento operacional sem viagem ativa.'**
  String get operationalMonitoringSettingsNoTripGraceHelper;

  /// No description provided for @operationalMonitoringSettingsNextAssignmentLookaheadLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Janela para próxima atribuição (min)'**
  String get operationalMonitoringSettingsNextAssignmentLookaheadLabel;

  /// No description provided for @operationalMonitoringSettingsNextAssignmentLookaheadHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Suprime incidentes quando existe uma nova atribuição iminente dentro desta janela.'**
  String get operationalMonitoringSettingsNextAssignmentLookaheadHelper;

  /// No description provided for @operationalMonitoringSettingsSectionTelemetryTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Telemetria e replay'**
  String get operationalMonitoringSettingsSectionTelemetryTitle;

  /// No description provided for @operationalMonitoringSettingsSectionTelemetryBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Controla stale telemetry, auto-resolução e a densidade do replay guardado como evidência.'**
  String get operationalMonitoringSettingsSectionTelemetryBody;

  /// No description provided for @operationalMonitoringSettingsStaleTelemetryLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limite de telemetria stale (s)'**
  String get operationalMonitoringSettingsStaleTelemetryLabel;

  /// No description provided for @operationalMonitoringSettingsStaleTelemetryHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem novas localizações acima deste limite a monitorização fica suprimida.'**
  String get operationalMonitoringSettingsStaleTelemetryHelper;

  /// No description provided for @operationalMonitoringSettingsIncidentClearanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo para auto-resolução (s)'**
  String get operationalMonitoringSettingsIncidentClearanceLabel;

  /// No description provided for @operationalMonitoringSettingsIncidentClearanceHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo contínuo em conformidade necessário para fechar automaticamente o incidente.'**
  String get operationalMonitoringSettingsIncidentClearanceHelper;

  /// No description provided for @operationalMonitoringSettingsReplayDistanceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância mínima entre amostras de replay (m)'**
  String get operationalMonitoringSettingsReplayDistanceLabel;

  /// No description provided for @operationalMonitoringSettingsReplayDistanceHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Downsampling mínimo por distância no trilho guardado como evidência.'**
  String get operationalMonitoringSettingsReplayDistanceHelper;

  /// No description provided for @operationalMonitoringSettingsReplayIntervalLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Intervalo mínimo entre amostras de replay (s)'**
  String get operationalMonitoringSettingsReplayIntervalLabel;

  /// No description provided for @operationalMonitoringSettingsReplayIntervalHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Downsampling mínimo por tempo no trilho guardado como evidência.'**
  String get operationalMonitoringSettingsReplayIntervalHelper;

  /// No description provided for @operationalMonitoringSettingsSectionApprovalsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aprovações operacionais'**
  String get operationalMonitoringSettingsSectionApprovalsTitle;

  /// No description provided for @operationalMonitoringSettingsSectionApprovalsBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajusta a confirmação de chegada ao destino numa aprovação temporária.'**
  String get operationalMonitoringSettingsSectionApprovalsBody;

  /// No description provided for @operationalMonitoringSettingsApprovalRadiusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Raio de chegada ao destino aprovado (m)'**
  String get operationalMonitoringSettingsApprovalRadiusLabel;

  /// No description provided for @operationalMonitoringSettingsApprovalRadiusHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Distância usada para concluir uma aprovação com destino específico.'**
  String get operationalMonitoringSettingsApprovalRadiusHelper;

  /// No description provided for @operationalIncidentsEmptyState.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem incidentes operacionais neste momento.'**
  String get operationalIncidentsEmptyState;

  /// No description provided for @operationalIncidentsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar os incidentes operacionais.'**
  String get operationalIncidentsLoadError;

  /// No description provided for @operationalIncidentStatusOpen.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aberto'**
  String get operationalIncidentStatusOpen;

  /// No description provided for @operationalIncidentStatusAcknowledged.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reconhecido'**
  String get operationalIncidentStatusAcknowledged;

  /// No description provided for @operationalIncidentStatusApproved.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exceção aprovada'**
  String get operationalIncidentStatusApproved;

  /// No description provided for @operationalIncidentStatusDismissed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Descartado'**
  String get operationalIncidentStatusDismissed;

  /// No description provided for @operationalIncidentStatusConfirmed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmado'**
  String get operationalIncidentStatusConfirmed;

  /// No description provided for @operationalIncidentExpectedKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km esperados'**
  String get operationalIncidentExpectedKmLabel;

  /// No description provided for @operationalIncidentActualKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km reais'**
  String get operationalIncidentActualKmLabel;

  /// No description provided for @operationalIncidentExtraKmLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km extra'**
  String get operationalIncidentExtraKmLabel;

  /// No description provided for @operationalIncidentVariancePctLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Variação'**
  String get operationalIncidentVariancePctLabel;

  /// No description provided for @operationalIncidentMapTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo do percurso'**
  String get operationalIncidentMapTitle;

  /// No description provided for @operationalIncidentMapSubtitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veja a rota esperada, o movimento registado e a última posição recebida.'**
  String get operationalIncidentMapSubtitle;

  /// No description provided for @operationalIncidentMapSubtitleExpectedOnly.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veja a rota esperada e a última posição recebida.'**
  String get operationalIncidentMapSubtitleExpectedOnly;

  /// No description provided for @operationalIncidentMapSubtitleActualOnly.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veja o movimento registado e a última posição recebida.'**
  String get operationalIncidentMapSubtitleActualOnly;

  /// No description provided for @operationalIncidentMapSubtitleLatestOnly.
  ///
  /// In pt_PT, this message translates to:
  /// **'Veja a última posição recebida.'**
  String get operationalIncidentMapSubtitleLatestOnly;

  /// No description provided for @operationalIncidentMapStartMarker.
  ///
  /// In pt_PT, this message translates to:
  /// **'Início'**
  String get operationalIncidentMapStartMarker;

  /// No description provided for @operationalIncidentMapLatestMarker.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última posição'**
  String get operationalIncidentMapLatestMarker;

  /// No description provided for @operationalIncidentMapExpectedRouteMissing.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem rota esperada disponível.'**
  String get operationalIncidentMapExpectedRouteMissing;

  /// No description provided for @operationalIncidentMapExpectedRoutePoints.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rota esperada: {count} pontos'**
  String operationalIncidentMapExpectedRoutePoints(Object count);

  /// No description provided for @operationalIncidentMapActualPathMissing.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem percurso registado até ao momento.'**
  String get operationalIncidentMapActualPathMissing;

  /// No description provided for @operationalIncidentMapActualPathPoints.
  ///
  /// In pt_PT, this message translates to:
  /// **'Movimento registado: {count} pontos'**
  String operationalIncidentMapActualPathPoints(Object count);

  /// No description provided for @operationalIncidentMapOnlyLatestLocation.
  ///
  /// In pt_PT, this message translates to:
  /// **'O mapa está centrado na última posição conhecida.'**
  String get operationalIncidentMapOnlyLatestLocation;

  /// No description provided for @operationalIncidentMapLimitedDataHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem pontos suficientes para desenhar o percurso completo. O mapa mostra a última posição disponível.'**
  String get operationalIncidentMapLimitedDataHint;

  /// No description provided for @operationalIncidentApproveRepositionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aprovar reposicionamento'**
  String get operationalIncidentApproveRepositionTitle;

  /// No description provided for @operationalIncidentApproveRepositionDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Registe uma exceção operacional temporária com motivo e expiração obrigatórios.'**
  String get operationalIncidentApproveRepositionDescription;

  /// No description provided for @operationalIncidentDriverFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get operationalIncidentDriverFieldLabel;

  /// No description provided for @operationalIncidentReasonFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get operationalIncidentReasonFieldLabel;

  /// No description provided for @operationalIncidentReasonFieldError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indique o motivo da aprovação.'**
  String get operationalIncidentReasonFieldError;

  /// No description provided for @operationalIncidentExpiryFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Duração'**
  String get operationalIncidentExpiryFieldLabel;

  /// No description provided for @operationalIncidentAllowedRadiusFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Raio permitido (m)'**
  String get operationalIncidentAllowedRadiusFieldLabel;

  /// No description provided for @operationalIncidentAllowedRadiusFieldHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Opcional. Ex.: 300'**
  String get operationalIncidentAllowedRadiusFieldHint;

  /// No description provided for @operationalIncidentAllowedRadiusFieldError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indique um raio válido em metros.'**
  String get operationalIncidentAllowedRadiusFieldError;

  /// No description provided for @operationalIncidentAllowedRadiusMissingLocationError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem localização recente para criar a área permitida.'**
  String get operationalIncidentAllowedRadiusMissingLocationError;

  /// No description provided for @operationalIncidentAllowedRadiusHelper.
  ///
  /// In pt_PT, this message translates to:
  /// **'Se indicar um raio, a aprovação passa a permitir movimento numa área circular centrada na localização operacional atual.'**
  String get operationalIncidentAllowedRadiusHelper;

  /// No description provided for @operationalIncidentApproveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aprovar exceção'**
  String get operationalIncidentApproveAction;

  /// No description provided for @operationalIncidentApproveDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'A exceção fica auditada, com motivo obrigatório e expiração limitada.'**
  String get operationalIncidentApproveDescription;

  /// No description provided for @operationalIncidentApproveSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exceção operacional aprovada.'**
  String get operationalIncidentApproveSuccess;

  /// No description provided for @operationalIncidentApproveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível aprovar a exceção operacional.'**
  String get operationalIncidentApproveError;

  /// No description provided for @operationalIncidentNoteFieldLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nota'**
  String get operationalIncidentNoteFieldLabel;

  /// No description provided for @operationalIncidentNoteFieldError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Indique uma nota para esta ação.'**
  String get operationalIncidentNoteFieldError;

  /// No description provided for @operationalIncidentAcknowledgeAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reconhecer'**
  String get operationalIncidentAcknowledgeAction;

  /// No description provided for @operationalIncidentAcknowledgeDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Marca o incidente como visto pela operação sem o encerrar.'**
  String get operationalIncidentAcknowledgeDescription;

  /// No description provided for @operationalIncidentDismissAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Descartar falso positivo'**
  String get operationalIncidentDismissAction;

  /// No description provided for @operationalIncidentDismissDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fecha o incidente como falso positivo e mantém a decisão auditada.'**
  String get operationalIncidentDismissDescription;

  /// No description provided for @operationalIncidentConfirmAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar violação'**
  String get operationalIncidentConfirmAction;

  /// No description provided for @operationalIncidentConfirmDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fecha o incidente como confirmado sem aplicar penalizações automáticas.'**
  String get operationalIncidentConfirmDescription;

  /// No description provided for @operationalIncidentNoCandidates.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem janelas operacionais elegíveis para aprovação preventiva.'**
  String get operationalIncidentNoCandidates;

  /// No description provided for @operationalIncidentDetailTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Detalhe do incidente'**
  String get operationalIncidentDetailTitle;

  /// No description provided for @operationalIncidentInfoAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Como funciona'**
  String get operationalIncidentInfoAction;

  /// No description provided for @operationalIncidentInfoTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Como este incidente foi gerado'**
  String get operationalIncidentInfoTitle;

  /// No description provided for @operationalIncidentInfoDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Um incidente é aberto quando o veículo entra num contexto operacional monitorizado e o sistema deteta movimento sustentado fora do comportamento esperado. Isso pode acontecer durante uma viagem ativa, após o drop-off ou quando existe circulação sem viagem atribuída.\n\nNeste detalhe encontra a última posição recebida, o percurso esperado quando existir, o movimento registado, os momentos-chave e a decisão tomada pela operação.\n\nO incidente serve para revisão e auditoria. Neste fluxo não existem penalizações automáticas nem bloqueios imediatos.'**
  String get operationalIncidentInfoDescription;

  /// No description provided for @operationalIncidentInfoDismissAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Percebi'**
  String get operationalIncidentInfoDismissAction;

  /// No description provided for @operationalIncidentNotFound.
  ///
  /// In pt_PT, this message translates to:
  /// **'O incidente já não está disponível.'**
  String get operationalIncidentNotFound;

  /// No description provided for @operationalIncidentReviewError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível concluir a ação sobre o incidente.'**
  String get operationalIncidentReviewError;

  /// No description provided for @operationalIncidentReviewSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ação registada com sucesso.'**
  String get operationalIncidentReviewSuccess;

  /// No description provided for @operationalIncidentTripEvidenceTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km da viagem ativa'**
  String get operationalIncidentTripEvidenceTitle;

  /// No description provided for @operationalIncidentPostDropoffEvidenceTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km pós-dropoff / retorno à base'**
  String get operationalIncidentPostDropoffEvidenceTitle;

  /// No description provided for @operationalIncidentNoTripEvidenceTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km sem viagem atribuída'**
  String get operationalIncidentNoTripEvidenceTitle;

  /// No description provided for @operationalIncidentTotalEvidenceTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km totais do ciclo operacional'**
  String get operationalIncidentTotalEvidenceTitle;

  /// No description provided for @operationalIncidentLinkedApprovalTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exceção ligada'**
  String get operationalIncidentLinkedApprovalTitle;

  /// No description provided for @operationalIncidentReviewActionsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ações de revisão'**
  String get operationalIncidentReviewActionsTitle;

  /// No description provided for @operationalIncidentAuditTrailTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Trilho de auditoria'**
  String get operationalIncidentAuditTrailTitle;

  /// No description provided for @operationalIncidentAuditTrailEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem eventos registados.'**
  String get operationalIncidentAuditTrailEmpty;

  /// No description provided for @operationalIncidentTypeActiveTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Desvio sustentado em viagem ativa'**
  String get operationalIncidentTypeActiveTrip;

  /// No description provided for @operationalIncidentTypeUnauthorizedMovement.
  ///
  /// In pt_PT, this message translates to:
  /// **'Movimento operacional não autorizado'**
  String get operationalIncidentTypeUnauthorizedMovement;

  /// No description provided for @operationalIncidentSubreasonAbandonedReturn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Retorno à base abandonado'**
  String get operationalIncidentSubreasonAbandonedReturn;

  /// No description provided for @operationalIncidentSubreasonNoTripMovement.
  ///
  /// In pt_PT, this message translates to:
  /// **'Movimento sem viagem atribuída'**
  String get operationalIncidentSubreasonNoTripMovement;

  /// No description provided for @operationalIncidentCurrentStateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado atual'**
  String get operationalIncidentCurrentStateLabel;

  /// No description provided for @operationalIncidentTripContextLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem'**
  String get operationalIncidentTripContextLabel;

  /// No description provided for @operationalIncidentStartedAtLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Início'**
  String get operationalIncidentStartedAtLabel;

  /// No description provided for @operationalIncidentDurationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Duração'**
  String get operationalIncidentDurationLabel;

  /// No description provided for @operationalIncidentCurrentLocationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última posição recebida'**
  String get operationalIncidentCurrentLocationLabel;

  /// No description provided for @operationalIncidentKmSummaryLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resumo km'**
  String get operationalIncidentKmSummaryLabel;

  /// No description provided for @operationalIncidentNoTripLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem atribuída'**
  String get operationalIncidentNoTripLabel;

  /// No description provided for @operationalIncidentTripContextActiveTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem em curso'**
  String get operationalIncidentTripContextActiveTrip;

  /// No description provided for @operationalIncidentTripContextPostDropoff.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última viagem concluída'**
  String get operationalIncidentTripContextPostDropoff;

  /// No description provided for @operationalIncidentTripContextNoClientTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem de cliente associada'**
  String get operationalIncidentTripContextNoClientTrip;

  /// No description provided for @operationalIncidentOperationalWindowLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Contexto operacional'**
  String get operationalIncidentOperationalWindowLabel;

  /// No description provided for @operationalIncidentVehicleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura'**
  String get operationalIncidentVehicleLabel;

  /// No description provided for @operationalIncidentNoVehicleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viatura identificada'**
  String get operationalIncidentNoVehicleLabel;

  /// No description provided for @operationalIncidentCoordinatesLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Coordenadas'**
  String get operationalIncidentCoordinatesLabel;

  /// No description provided for @operationalIncidentNoDataLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem registo'**
  String get operationalIncidentNoDataLabel;

  /// No description provided for @operationalIncidentOpenLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Por resolver'**
  String get operationalIncidentOpenLabel;

  /// No description provided for @operationalIncidentWindowActiveTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem ativa'**
  String get operationalIncidentWindowActiveTrip;

  /// No description provided for @operationalIncidentWindowPostDropoff.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pós-drop-off'**
  String get operationalIncidentWindowPostDropoff;

  /// No description provided for @operationalIncidentWindowNoTripOperational.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem atribuída'**
  String get operationalIncidentWindowNoTripOperational;

  /// No description provided for @operationalIncidentTripStartedAtLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Início da viagem'**
  String get operationalIncidentTripStartedAtLabel;

  /// No description provided for @operationalIncidentDropoffAtLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Drop-off'**
  String get operationalIncidentDropoffAtLabel;

  /// No description provided for @operationalIncidentPostDropoffWindowLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Janela pós-dropoff'**
  String get operationalIncidentPostDropoffWindowLabel;

  /// No description provided for @operationalIncidentResolvedAtLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Resolução'**
  String get operationalIncidentResolvedAtLabel;

  /// No description provided for @operationalIncidentStatusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado'**
  String get operationalIncidentStatusLabel;

  /// No description provided for @operationalIncidentTimelineTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Marcos temporais'**
  String get operationalIncidentTimelineTitle;

  /// No description provided for @operationalIncidentApprovalStatusActive.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ativa'**
  String get operationalIncidentApprovalStatusActive;

  /// No description provided for @operationalIncidentApprovalStatusExpired.
  ///
  /// In pt_PT, this message translates to:
  /// **'Expirada'**
  String get operationalIncidentApprovalStatusExpired;

  /// No description provided for @operationalIncidentApprovalStatusCompleted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluída'**
  String get operationalIncidentApprovalStatusCompleted;

  /// No description provided for @operationalIncidentApprovalStatusRevoked.
  ///
  /// In pt_PT, this message translates to:
  /// **'Revogada'**
  String get operationalIncidentApprovalStatusRevoked;

  /// No description provided for @operationalIncidentDecisionNotesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Notas e decisão'**
  String get operationalIncidentDecisionNotesTitle;

  /// No description provided for @operationalIncidentResolutionReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo de resolução'**
  String get operationalIncidentResolutionReasonLabel;

  /// No description provided for @operationalIncidentReviewNoteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nota de revisão'**
  String get operationalIncidentReviewNoteLabel;

  /// No description provided for @operationalIncidentAuditEventCreated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incidente criado'**
  String get operationalIncidentAuditEventCreated;

  /// No description provided for @operationalIncidentAuditEventAcknowledged.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incidente reconhecido pela operação'**
  String get operationalIncidentAuditEventAcknowledged;

  /// No description provided for @operationalIncidentAuditEventDismissed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incidente marcado como falso positivo'**
  String get operationalIncidentAuditEventDismissed;

  /// No description provided for @operationalIncidentAuditEventConfirmed.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incidente confirmado pela operação'**
  String get operationalIncidentAuditEventConfirmed;

  /// No description provided for @operationalIncidentAuditEventApprovedException.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exceção operacional aprovada'**
  String get operationalIncidentAuditEventApprovedException;

  /// No description provided for @operationalIncidentAuditEventAutoResolved.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incidente resolvido automaticamente'**
  String get operationalIncidentAuditEventAutoResolved;

  /// No description provided for @operationalIncidentAuditEventApprovalCreated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aprovação operacional criada'**
  String get operationalIncidentAuditEventApprovalCreated;

  /// No description provided for @operationalIncidentAuditEventTelemetryEvidenceUpdated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Evidência telemática atualizada'**
  String get operationalIncidentAuditEventTelemetryEvidenceUpdated;

  /// No description provided for @operationalIncidentResolutionDismissedByReviewer.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fechado como falso positivo pela operação'**
  String get operationalIncidentResolutionDismissedByReviewer;

  /// No description provided for @operationalIncidentResolutionConfirmedByReviewer.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fechado como violação confirmada pela operação'**
  String get operationalIncidentResolutionConfirmedByReviewer;

  /// No description provided for @operationalIncidentResolutionApprovedException.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fechado com aprovação de exceção operacional'**
  String get operationalIncidentResolutionApprovedException;

  /// No description provided for @operationalIncidentResolutionReturnedToCompliantPath.
  ///
  /// In pt_PT, this message translates to:
  /// **'O veículo voltou ao percurso esperado'**
  String get operationalIncidentResolutionReturnedToCompliantPath;

  /// No description provided for @operationalIncidentResolutionEnteredWaitingZone.
  ///
  /// In pt_PT, this message translates to:
  /// **'O veículo regressou à zona de espera permitida'**
  String get operationalIncidentResolutionEnteredWaitingZone;

  /// No description provided for @operationalIncidentResolutionEnteredBase.
  ///
  /// In pt_PT, this message translates to:
  /// **'O veículo entrou na base'**
  String get operationalIncidentResolutionEnteredBase;

  /// No description provided for @operationalIncidentResolutionEnteredServiceGeofence.
  ///
  /// In pt_PT, this message translates to:
  /// **'O veículo entrou numa zona de serviço autorizada'**
  String get operationalIncidentResolutionEnteredServiceGeofence;

  /// No description provided for @operationalIncidentResolutionNextAssignmentStarted.
  ///
  /// In pt_PT, this message translates to:
  /// **'Foi iniciada uma nova atribuição'**
  String get operationalIncidentResolutionNextAssignmentStarted;

  /// No description provided for @operationalIncidentResolutionApprovalBecameActive.
  ///
  /// In pt_PT, this message translates to:
  /// **'Entrou em vigor uma aprovação operacional'**
  String get operationalIncidentResolutionApprovalBecameActive;

  /// No description provided for @operationalIncidentResolutionWentOffDuty.
  ///
  /// In pt_PT, this message translates to:
  /// **'A monitorização terminou porque o motorista ficou fora de serviço'**
  String get operationalIncidentResolutionWentOffDuty;

  /// No description provided for @operationalIncidentResolutionStaleTelemetry.
  ///
  /// In pt_PT, this message translates to:
  /// **'A monitorização foi suspensa por falta de localização recente'**
  String get operationalIncidentResolutionStaleTelemetry;

  /// No description provided for @operationalIncidentDurationMinutes.
  ///
  /// In pt_PT, this message translates to:
  /// **'{minutes} min'**
  String operationalIncidentDurationMinutes(Object minutes);

  /// No description provided for @operationalIncidentDurationHoursMinutes.
  ///
  /// In pt_PT, this message translates to:
  /// **'{hours} h {minutes} min'**
  String operationalIncidentDurationHoursMinutes(Object hours, Object minutes);

  /// No description provided for @operationalStateOnActiveTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Em viagem ativa'**
  String get operationalStateOnActiveTrip;

  /// No description provided for @operationalStatePostDropoffWaiting.
  ///
  /// In pt_PT, this message translates to:
  /// **'Espera pós-dropoff'**
  String get operationalStatePostDropoffWaiting;

  /// No description provided for @operationalStateReturningToBase.
  ///
  /// In pt_PT, this message translates to:
  /// **'A regressar à base'**
  String get operationalStateReturningToBase;

  /// No description provided for @operationalStateAtBase.
  ///
  /// In pt_PT, this message translates to:
  /// **'Na base'**
  String get operationalStateAtBase;

  /// No description provided for @operationalStateApprovedReposition.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reposicionamento aprovado'**
  String get operationalStateApprovedReposition;

  /// No description provided for @operationalStateOperationalIdle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Operacional sem viagem'**
  String get operationalStateOperationalIdle;

  /// No description provided for @operationalStateOffDuty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fora de serviço'**
  String get operationalStateOffDuty;

  /// No description provided for @driverOperationalMonitoringTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Monitorização operacional do veículo'**
  String get driverOperationalMonitoringTitle;

  /// No description provided for @driverOperationalMonitoringBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Durante o período operacional e de disponibilidade, a empresa monitoriza o uso do veículo de serviço para revisão operacional e auditoria. O acesso é restrito e não existem penalizações automáticas neste MVP.'**
  String get driverOperationalMonitoringBody;

  /// No description provided for @placeSelectionRecentRemoveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Remover dos recentes'**
  String get placeSelectionRecentRemoveAction;

  /// No description provided for @adminUsersEditPasswordLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nova palavra-passe'**
  String get adminUsersEditPasswordLabel;

  /// No description provided for @adminUsersEditPasswordHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Opcional. Preencha apenas se quiser alterar a palavra-passe deste utilizador.'**
  String get adminUsersEditPasswordHint;

  /// No description provided for @tripRequestRepeatAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedir novamente'**
  String get tripRequestRepeatAction;

  /// No description provided for @tripRequestTimerRemainingSuffix.
  ///
  /// In pt_PT, this message translates to:
  /// **'restante'**
  String get tripRequestTimerRemainingSuffix;

  /// No description provided for @tripRequestTimerElapsedSuffix.
  ///
  /// In pt_PT, this message translates to:
  /// **'decorrido'**
  String get tripRequestTimerElapsedSuffix;

  /// No description provided for @tripRequestTimerLoading.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar temporizador…'**
  String get tripRequestTimerLoading;

  /// No description provided for @tripRequestTimerUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Temporizador indisponível.'**
  String get tripRequestTimerUnavailable;

  /// No description provided for @tripRequestNoDriversDialogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem motoristas disponíveis'**
  String get tripRequestNoDriversDialogTitle;

  /// No description provided for @tripRequestNoDriversDialogBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não encontrámos um motorista disponível para esta viagem. Se precisar de ajuda, contacte o suporte.'**
  String get tripRequestNoDriversDialogBody;

  /// No description provided for @tripRequestNoDriversDialogBodyWithPhone.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não encontrámos um motorista disponível para esta viagem. Se precisar de ajuda, contacte o suporte em {phone}.'**
  String tripRequestNoDriversDialogBodyWithPhone(Object phone);

  /// No description provided for @tripRequestSupportCallAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ligar para suporte'**
  String get tripRequestSupportCallAction;

  /// No description provided for @tripRequestSupportCallUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível iniciar a chamada para o suporte.'**
  String get tripRequestSupportCallUnavailable;

  /// No description provided for @tripPackageManagementCatalogDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gerir produtos comerciais com destino fixo, preço fixo e tipos de transporte permitidos.'**
  String get tripPackageManagementCatalogDescription;

  /// No description provided for @tripPackageManagementFixedPriceDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino fixo'**
  String get tripPackageManagementFixedPriceDestinationLabel;

  /// No description provided for @tripPackageManagementDestinationPickerTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar destino'**
  String get tripPackageManagementDestinationPickerTitle;

  /// No description provided for @tripPackageManagementDestinationPickerHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Procurar destino'**
  String get tripPackageManagementDestinationPickerHint;

  /// No description provided for @tripPackageManagementDestinationRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione o destino fixo do pacote.'**
  String get tripPackageManagementDestinationRequiredError;

  /// No description provided for @tripPackageManagementPhotoRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'A fotografia do pacote é obrigatória.'**
  String get tripPackageManagementPhotoRequiredError;

  /// No description provided for @tripPackageManagementFixedPriceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço fixo'**
  String get tripPackageManagementFixedPriceLabel;

  /// No description provided for @tripPackageManagementSalesActiveLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Vendas ativas'**
  String get tripPackageManagementSalesActiveLabel;

  /// No description provided for @tripPackageManagementSalesActiveHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Quando desligado, o pacote deixa de aparecer para novas compras.'**
  String get tripPackageManagementSalesActiveHint;

  /// No description provided for @tripPackageManagementAllowedTransportTypesTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipos de transporte permitidos'**
  String get tripPackageManagementAllowedTransportTypesTitle;

  /// No description provided for @tripPackageManagementAllowedTransportTypesHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'O cliente só poderá comprar este pacote com um dos tipos abaixo.'**
  String get tripPackageManagementAllowedTransportTypesHint;

  /// No description provided for @tripPackageManagementTransportTypeRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione pelo menos um tipo de transporte.'**
  String get tripPackageManagementTransportTypeRequiredError;

  /// No description provided for @tripPackageManagementTransportTypeUnavailableError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Os tipos de transporte selecionados já não estão disponíveis.'**
  String get tripPackageManagementTransportTypeUnavailableError;

  /// No description provided for @tripPackageManagementDeleteAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Eliminar'**
  String get tripPackageManagementDeleteAction;

  /// No description provided for @tripPackageManagementArchiveTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Arquivar pacote'**
  String get tripPackageManagementArchiveTitle;

  /// No description provided for @tripPackageManagementArchiveBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'O pacote deixa de aparecer no catálogo para novas compras. Marcações já aprovadas mantêm-se válidas.'**
  String get tripPackageManagementArchiveBody;

  /// No description provided for @tripPackageManagementArchiveSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pacote arquivado com sucesso.'**
  String get tripPackageManagementArchiveSuccess;

  /// No description provided for @tripPackageManagementArchiveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível arquivar o pacote.'**
  String get tripPackageManagementArchiveError;

  /// No description provided for @tripPackageManagementDeleteTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Eliminar pacote'**
  String get tripPackageManagementDeleteTitle;

  /// No description provided for @tripPackageManagementDeleteBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Eliminar o template bloqueia novas vendas. Marcações futuras já aprovadas continuam válidas até existir cancelamento explícito.'**
  String get tripPackageManagementDeleteBody;

  /// No description provided for @tripPackageManagementDeleteSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pacote eliminado com sucesso.'**
  String get tripPackageManagementDeleteSuccess;

  /// No description provided for @tripPackageManagementDeleteSuccessWithRefunds.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pacote eliminado com sucesso. Marcações reembolsadas: {count}.'**
  String tripPackageManagementDeleteSuccessWithRefunds(Object count);

  /// No description provided for @tripPackageManagementDeleteError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível eliminar o pacote.'**
  String get tripPackageManagementDeleteError;

  /// No description provided for @tripPackageManagementPermissionError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem permissão para gerir pacotes. Atualize a sessão e confirme a permissão de catálogo.'**
  String get tripPackageManagementPermissionError;

  /// No description provided for @confirmActionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar'**
  String get confirmActionLabel;

  /// No description provided for @chatSupportTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Suporte'**
  String get chatSupportTitle;

  /// No description provided for @chatSupportEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Suporte operacional'**
  String get chatSupportEmptyTitle;

  /// No description provided for @chatSupportEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escreva uma mensagem para falar com a equipa operacional.'**
  String get chatSupportEmptyDescription;

  /// No description provided for @chatUnavailableError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível abrir o chat neste momento.'**
  String get chatUnavailableError;

  /// No description provided for @chatTripChatTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chat da viagem'**
  String get chatTripChatTitle;

  /// No description provided for @chatTripChatEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Chat da viagem'**
  String get chatTripChatEmptyTitle;

  /// No description provided for @chatTripChatEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem mensagens nesta viagem.'**
  String get chatTripChatEmptyDescription;

  /// No description provided for @chatNoActiveTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem viagem ativa para conversar.'**
  String get chatNoActiveTrip;

  /// No description provided for @chatOpsConversationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conversa'**
  String get chatOpsConversationTitle;

  /// No description provided for @chatOpsConversationNotFound.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conversa não encontrada.'**
  String get chatOpsConversationNotFound;

  /// No description provided for @chatOpsConversationEmptyTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conversa operacional'**
  String get chatOpsConversationEmptyTitle;

  /// No description provided for @chatOpsConversationEmptyDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não existem mensagens.'**
  String get chatOpsConversationEmptyDescription;

  /// No description provided for @chatOpsConversationLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a conversa.'**
  String get chatOpsConversationLoadError;

  /// No description provided for @chatOpsListTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conversas'**
  String get chatOpsListTitle;

  /// No description provided for @chatOpsFilterAll.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todas'**
  String get chatOpsFilterAll;

  /// No description provided for @chatOpsFilterSupport.
  ///
  /// In pt_PT, this message translates to:
  /// **'Suporte'**
  String get chatOpsFilterSupport;

  /// No description provided for @chatOpsFilterTrip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem'**
  String get chatOpsFilterTrip;

  /// No description provided for @chatOpsFilterNeedsAttention.
  ///
  /// In pt_PT, this message translates to:
  /// **'Precisa atenção'**
  String get chatOpsFilterNeedsAttention;

  /// No description provided for @chatOpsEmptyState.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem conversas para mostrar.'**
  String get chatOpsEmptyState;

  /// No description provided for @chatOpsNoMessages.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem mensagens ainda.'**
  String get chatOpsNoMessages;

  /// No description provided for @chatOpsLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as conversas.'**
  String get chatOpsLoadError;

  /// No description provided for @chatOpsSupportThreadTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Suporte · {clientId}'**
  String chatOpsSupportThreadTitle(Object clientId);

  /// No description provided for @chatOpsTripThreadTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem · {tripId}'**
  String chatOpsTripThreadTitle(Object tripId);

  /// No description provided for @chatMessagesLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar as mensagens.'**
  String get chatMessagesLoadError;

  /// No description provided for @chatComposerHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escrever mensagem'**
  String get chatComposerHint;

  /// No description provided for @chatSendAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Enviar'**
  String get chatSendAction;

  /// No description provided for @chatClosedNotice.
  ///
  /// In pt_PT, this message translates to:
  /// **'Esta conversa está fechada para novas mensagens.'**
  String get chatClosedNotice;

  /// No description provided for @chatMessageTimestampNow.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agora'**
  String get chatMessageTimestampNow;

  /// No description provided for @chatSenderRoleClient.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get chatSenderRoleClient;

  /// No description provided for @chatSenderRoleDriver.
  ///
  /// In pt_PT, this message translates to:
  /// **'Condutor'**
  String get chatSenderRoleDriver;

  /// No description provided for @chatSenderRoleAdmin.
  ///
  /// In pt_PT, this message translates to:
  /// **'Admin'**
  String get chatSenderRoleAdmin;

  /// No description provided for @chatSenderRoleManager.
  ///
  /// In pt_PT, this message translates to:
  /// **'Gestor'**
  String get chatSenderRoleManager;

  /// No description provided for @chatSenderRoleOps.
  ///
  /// In pt_PT, this message translates to:
  /// **'Operação'**
  String get chatSenderRoleOps;

  /// No description provided for @chatSenderRoleSystem.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sistema'**
  String get chatSenderRoleSystem;

  /// No description provided for @chatSenderRoleUnknown.
  ///
  /// In pt_PT, this message translates to:
  /// **'Desconhecido'**
  String get chatSenderRoleUnknown;

  /// No description provided for @settingsSupportChatAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Falar com o suporte'**
  String get settingsSupportChatAction;

  /// No description provided for @clientDashboardSupportCta.
  ///
  /// In pt_PT, this message translates to:
  /// **'Suporte'**
  String get clientDashboardSupportCta;

  /// No description provided for @clientTripCurrentBackHomeAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Voltar ao início'**
  String get clientTripCurrentBackHomeAction;

  /// No description provided for @clientDashboardViewTripAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhar viagem'**
  String get clientDashboardViewTripAction;

  /// No description provided for @clientTripReuseRouteError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível reutilizar o percurso da viagem.'**
  String get clientTripReuseRouteError;

  /// No description provided for @clientTripCancelAndRepeatAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar e pedir novamente'**
  String get clientTripCancelAndRepeatAction;

  /// No description provided for @driverActiveTripChatTooltip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir chat da viagem'**
  String get driverActiveTripChatTooltip;

  /// No description provided for @driverActiveTripOpeningDialog.
  ///
  /// In pt_PT, this message translates to:
  /// **'A abrir viagem ativa'**
  String get driverActiveTripOpeningDialog;

  /// No description provided for @driverTripsLoadingDialog.
  ///
  /// In pt_PT, this message translates to:
  /// **'A carregar viagens'**
  String get driverTripsLoadingDialog;

  /// No description provided for @driverActiveTripTerminalFeedback.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem {status}.'**
  String driverActiveTripTerminalFeedback(Object status);

  /// No description provided for @driverActiveTripSyncingCurrentState.
  ///
  /// In pt_PT, this message translates to:
  /// **'A sincronizar o estado atual da viagem do motorista.'**
  String get driverActiveTripSyncingCurrentState;

  /// No description provided for @validationMaxLength240.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza no máximo 240 caracteres.'**
  String get validationMaxLength240;

  /// No description provided for @driverHomeViewTripHistoryAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ver histórico de viagens'**
  String get driverHomeViewTripHistoryAction;

  /// No description provided for @managerTripSupportSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Suporte'**
  String get managerTripSupportSectionTitle;

  /// No description provided for @managerTripOpenChatAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Abrir chat da viagem'**
  String get managerTripOpenChatAction;

  /// No description provided for @managerTripSaveSupportAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Guardar suporte'**
  String get managerTripSaveSupportAction;

  /// No description provided for @managerTripCancelSupportAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem (suporte)'**
  String get managerTripCancelSupportAction;

  /// No description provided for @managerTripCancelDialogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar viagem'**
  String get managerTripCancelDialogTitle;

  /// No description provided for @managerTripOperationalStateSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado operacional'**
  String get managerTripOperationalStateSectionTitle;

  /// No description provided for @managerTripDriverRefusalsSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusas de motorista'**
  String get managerTripDriverRefusalsSectionTitle;

  /// No description provided for @managerTripSupportSavedSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Suporte atualizado.'**
  String get managerTripSupportSavedSuccess;

  /// No description provided for @managerTripNoDriverRefusals.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recusas de motorista: sem registos.'**
  String get managerTripNoDriverRefusals;

  /// No description provided for @managerTripInternalNoteLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nota interna'**
  String get managerTripInternalNoteLabel;

  /// No description provided for @validationMaxLength500.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza no máximo 500 caracteres.'**
  String get validationMaxLength500;

  /// No description provided for @validationMinLength3.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza pelo menos 3 caracteres.'**
  String get validationMinLength3;

  /// No description provided for @managerTripLastUpdatedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Última atualização: {value}'**
  String managerTripLastUpdatedLabel(Object value);

  /// No description provided for @managerTripUpdatedByLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Atualizado por: {value}'**
  String managerTripUpdatedByLabel(Object value);

  /// No description provided for @managerTripDetailLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Falha ao carregar a viagem.'**
  String get managerTripDetailLoadError;

  /// No description provided for @authInvalidSessionReauthenticate.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sessão inválida. Reautentique-se.'**
  String get authInvalidSessionReauthenticate;

  /// No description provided for @managerTripSupportSaveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Falha ao guardar suporte.'**
  String get managerTripSupportSaveError;

  /// No description provided for @managerTripCancelReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo obrigatório'**
  String get managerTripCancelReasonLabel;

  /// No description provided for @managerTripCancelReasonRequired.
  ///
  /// In pt_PT, this message translates to:
  /// **'Introduza o motivo do cancelamento.'**
  String get managerTripCancelReasonRequired;

  /// No description provided for @managerTripCancelSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento enviado com sucesso.'**
  String get managerTripCancelSuccess;

  /// No description provided for @managerTripCancelError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Falha ao cancelar viagem.'**
  String get managerTripCancelError;

  /// No description provided for @clientTripPackageBookingCancelSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Compra cancelada com sucesso.'**
  String get clientTripPackageBookingCancelSuccess;

  /// No description provided for @clientTripPackageBookingCancelError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível cancelar a compra.'**
  String get clientTripPackageBookingCancelError;

  /// No description provided for @clientTripPackageBookingCommercialSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado comercial'**
  String get clientTripPackageBookingCommercialSectionTitle;

  /// No description provided for @clientTripPackageBookingStatusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado do booking'**
  String get clientTripPackageBookingStatusLabel;

  /// No description provided for @clientTripPackageBookingScheduleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Horário'**
  String get clientTripPackageBookingScheduleLabel;

  /// No description provided for @clientTripPackageBookingPickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha'**
  String get clientTripPackageBookingPickupLabel;

  /// No description provided for @clientTripPackageBookingDestinationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino'**
  String get clientTripPackageBookingDestinationLabel;

  /// No description provided for @clientTripPackageBookingTransportLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Transporte'**
  String get clientTripPackageBookingTransportLabel;

  /// No description provided for @clientTripPackageBookingPriceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço'**
  String get clientTripPackageBookingPriceLabel;

  /// No description provided for @clientTripPackageBookingTotalChargedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Total cobrado'**
  String get clientTripPackageBookingTotalChargedLabel;

  /// No description provided for @clientTripPackageBookingTotalRefundedLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Total reembolsado'**
  String get clientTripPackageBookingTotalRefundedLabel;

  /// No description provided for @clientTripPackageBookingCancellationUntilLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento até'**
  String get clientTripPackageBookingCancellationUntilLabel;

  /// No description provided for @clientTripPackageBookingTeamDecisionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Decisão da equipa'**
  String get clientTripPackageBookingTeamDecisionLabel;

  /// No description provided for @clientTripPackageBookingApprovalRequestLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido de aprovação'**
  String get clientTripPackageBookingApprovalRequestLabel;

  /// No description provided for @clientTripPackageBookingDecisionDateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Decisão tomada em'**
  String get clientTripPackageBookingDecisionDateLabel;

  /// No description provided for @clientTripPackageBookingDecisionReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo da decisão'**
  String get clientTripPackageBookingDecisionReasonLabel;

  /// No description provided for @clientTripPackageBookingCancellationReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo do cancelamento'**
  String get clientTripPackageBookingCancellationReasonLabel;

  /// No description provided for @clientTripPackageBookingOperationalSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado operacional'**
  String get clientTripPackageBookingOperationalSectionTitle;

  /// No description provided for @clientTripPackageBookingReservationLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Reserva'**
  String get clientTripPackageBookingReservationLabel;

  /// No description provided for @clientTripPackageBookingTripLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem'**
  String get clientTripPackageBookingTripLabel;

  /// No description provided for @clientTripPackageBookingOperationalStateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado operacional'**
  String get clientTripPackageBookingOperationalStateLabel;

  /// No description provided for @clientTripPackageBookingOpsQueueLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fila operacional'**
  String get clientTripPackageBookingOpsQueueLabel;

  /// No description provided for @clientTripPackageBookingOpsIncidentLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incidente operacional'**
  String get clientTripPackageBookingOpsIncidentLabel;

  /// No description provided for @clientTripPackageBookingCancelAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelar compra'**
  String get clientTripPackageBookingCancelAction;

  /// No description provided for @clientTripPackageBookingCancelUnavailable.
  ///
  /// In pt_PT, this message translates to:
  /// **'Este booking já não pode ser cancelado pelo cliente.'**
  String get clientTripPackageBookingCancelUnavailable;

  /// No description provided for @clientTripPackageBookingTripNotCreated.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ainda não criado'**
  String get clientTripPackageBookingTripNotCreated;

  /// No description provided for @clientTripPackageFixedDestinationChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Destino fixo'**
  String get clientTripPackageFixedDestinationChip;

  /// No description provided for @clientTripPackageNoMinSeatsChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem lugares mínimos'**
  String get clientTripPackageNoMinSeatsChip;

  /// No description provided for @clientTripPackageBuySectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Comprar package'**
  String get clientTripPackageBuySectionTitle;

  /// No description provided for @clientTripPackageTransportLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Transporte'**
  String get clientTripPackageTransportLabel;

  /// No description provided for @clientTripPackageConfirmPurchaseAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Confirmar compra'**
  String get clientTripPackageConfirmPurchaseAction;

  /// No description provided for @clientTripPackageAboutTransportTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sobre o transporte'**
  String get clientTripPackageAboutTransportTitle;

  /// No description provided for @clientTripPackageCancellationTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cancelamento'**
  String get clientTripPackageCancellationTitle;

  /// No description provided for @clientTripPackageSelectPickupTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar recolha'**
  String get clientTripPackageSelectPickupTitle;

  /// No description provided for @clientTripPackagesFlexChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha, data e hora escolhidas por si'**
  String get clientTripPackagesFlexChip;

  /// No description provided for @tripPackageOpsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Operação dos packages'**
  String get tripPackageOpsTitle;

  /// No description provided for @tripPackageOpsQueueSectionTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fila operacional'**
  String get tripPackageOpsQueueSectionTitle;

  /// No description provided for @tripPackageOpsBookingApprovedSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Booking aprovado com sucesso.'**
  String get tripPackageOpsBookingApprovedSuccess;

  /// No description provided for @tripPackageOpsBookingApproveError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível aprovar o booking.'**
  String get tripPackageOpsBookingApproveError;

  /// No description provided for @tripPackageOpsRejectDialogTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rejeitar booking'**
  String get tripPackageOpsRejectDialogTitle;

  /// No description provided for @tripPackageOpsRejectAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Rejeitar'**
  String get tripPackageOpsRejectAction;

  /// No description provided for @tripPackageOpsBookingRejectedSuccess.
  ///
  /// In pt_PT, this message translates to:
  /// **'Booking rejeitado com sucesso.'**
  String get tripPackageOpsBookingRejectedSuccess;

  /// No description provided for @tripPackageOpsBookingRejectError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível rejeitar o booking.'**
  String get tripPackageOpsBookingRejectError;

  /// No description provided for @tripPackageOpsBookingIdLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Booking: {bookingId}'**
  String tripPackageOpsBookingIdLabel(Object bookingId);

  /// No description provided for @tripPackageManagementArchiveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Arquivar'**
  String get tripPackageManagementArchiveAction;

  /// No description provided for @adminStatementStructuredFiltersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtros estruturados'**
  String get adminStatementStructuredFiltersTitle;

  /// No description provided for @adminStatementScopeTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Âmbito do extrato'**
  String get adminStatementScopeTitle;

  /// No description provided for @adminStatementFilterClientButton.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtrar cliente'**
  String get adminStatementFilterClientButton;

  /// No description provided for @adminStatementAllClientsButton.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todos os clientes'**
  String get adminStatementAllClientsButton;

  /// No description provided for @adminStatementFiltersPresetsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtros e presets'**
  String get adminStatementFiltersPresetsTitle;

  /// No description provided for @adminStatementManualChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Manual'**
  String get adminStatementManualChip;

  /// No description provided for @adminStatementHeaderTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Extrato'**
  String get adminStatementHeaderTitle;

  /// No description provided for @adminStatementDateColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data'**
  String get adminStatementDateColumn;

  /// No description provided for @adminStatementMovementColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Movimento'**
  String get adminStatementMovementColumn;

  /// No description provided for @adminStatementClientColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get adminStatementClientColumn;

  /// No description provided for @adminStatementTypeColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tipo'**
  String get adminStatementTypeColumn;

  /// No description provided for @adminStatementReasonColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo'**
  String get adminStatementReasonColumn;

  /// No description provided for @adminStatementDeltaColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Delta'**
  String get adminStatementDeltaColumn;

  /// No description provided for @adminStatementBalanceAfterColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saldo após'**
  String get adminStatementBalanceAfterColumn;

  /// No description provided for @adminStatementTripColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagem'**
  String get adminStatementTripColumn;

  /// No description provided for @adminStatementDriverColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get adminStatementDriverColumn;

  /// No description provided for @adminStatementVehicleColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura'**
  String get adminStatementVehicleColumn;

  /// No description provided for @adminStatementNoClientFound.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nenhum cliente encontrado.'**
  String get adminStatementNoClientFound;

  /// No description provided for @adminStatementClientLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar clientes.'**
  String get adminStatementClientLoadError;

  /// No description provided for @adminClientStatementTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Extrato do Cliente'**
  String get adminClientStatementTitle;

  /// No description provided for @adminClientStatementSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar cliente'**
  String get adminClientStatementSearchHint;

  /// No description provided for @adminDriverStatementFilterDriverButton.
  ///
  /// In pt_PT, this message translates to:
  /// **'Filtrar motorista'**
  String get adminDriverStatementFilterDriverButton;

  /// No description provided for @adminDriverStatementAllDriversButton.
  ///
  /// In pt_PT, this message translates to:
  /// **'Todos os motoristas'**
  String get adminDriverStatementAllDriversButton;

  /// No description provided for @adminDriverStatementHeaderTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Extrato do motorista'**
  String get adminDriverStatementHeaderTitle;

  /// No description provided for @adminDriverStatementReferenceColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Referência'**
  String get adminDriverStatementReferenceColumn;

  /// No description provided for @adminDriverStatementRequestColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido'**
  String get adminDriverStatementRequestColumn;

  /// No description provided for @adminDriverStatementStatusColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado'**
  String get adminDriverStatementStatusColumn;

  /// No description provided for @adminDriverStatementKmColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km'**
  String get adminDriverStatementKmColumn;

  /// No description provided for @adminDriverStatementDurationColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Duração'**
  String get adminDriverStatementDurationColumn;

  /// No description provided for @adminDriverStatementGrossColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bruto'**
  String get adminDriverStatementGrossColumn;

  /// No description provided for @adminDriverStatementDebtColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dívida'**
  String get adminDriverStatementDebtColumn;

  /// No description provided for @adminDriverStatementNoDriverFound.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nenhum motorista encontrado.'**
  String get adminDriverStatementNoDriverFound;

  /// No description provided for @adminDriverStatementDriverLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar motoristas.'**
  String get adminDriverStatementDriverLoadError;

  /// No description provided for @adminDriverStatementTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Extrato do Motorista'**
  String get adminDriverStatementTitle;

  /// No description provided for @adminDriverStatementSearchHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pesquisar motorista'**
  String get adminDriverStatementSearchHint;

  /// No description provided for @adminDriverStatementTotalTripsTooltip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Total de viagens atribuídas aos motoristas neste extrato.'**
  String get adminDriverStatementTotalTripsTooltip;

  /// No description provided for @adminDriverStatementCompletedTripsTooltip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens deste extrato que chegaram ao estado concluído.'**
  String get adminDriverStatementCompletedTripsTooltip;

  /// No description provided for @adminDriverStatementTotalDurationTooltip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Tempo total acumulado das viagens incluídas neste extrato.'**
  String get adminDriverStatementTotalDurationTooltip;

  /// No description provided for @adminHomeSupportConversationsTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Conversas'**
  String get adminHomeSupportConversationsTitle;

  /// No description provided for @adminHomeSupportConversationsDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhar chats de suporte e de viagens em tempo real.'**
  String get adminHomeSupportConversationsDescription;

  /// No description provided for @adminOpsFilterWithDebt.
  ///
  /// In pt_PT, this message translates to:
  /// **'Com dívida'**
  String get adminOpsFilterWithDebt;

  /// No description provided for @adminOpsFilterWithoutDebt.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem dívida'**
  String get adminOpsFilterWithoutDebt;

  /// No description provided for @adminOpsPanoramaTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Panorama Operacional'**
  String get adminOpsPanoramaTitle;

  /// No description provided for @adminOpsPanoramaTripsHeader.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viagens'**
  String get adminOpsPanoramaTripsHeader;

  /// No description provided for @adminOpsPanoramaGroupingLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Agrupamento {mode}'**
  String adminOpsPanoramaGroupingLabel(Object mode);

  /// No description provided for @adminOpsPanoramaGroupColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Grupo'**
  String get adminOpsPanoramaGroupColumn;

  /// No description provided for @adminOpsPanoramaRequestsColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedidos'**
  String get adminOpsPanoramaRequestsColumn;

  /// No description provided for @adminOpsPanoramaCompletedColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Concluídas'**
  String get adminOpsPanoramaCompletedColumn;

  /// No description provided for @adminOpsPanoramaCancelledColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Canceladas'**
  String get adminOpsPanoramaCancelledColumn;

  /// No description provided for @adminOpsPanoramaNoShowColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'No-show'**
  String get adminOpsPanoramaNoShowColumn;

  /// No description provided for @adminOpsPanoramaKmColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Km'**
  String get adminOpsPanoramaKmColumn;

  /// No description provided for @adminOpsPanoramaDurationColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Duração'**
  String get adminOpsPanoramaDurationColumn;

  /// No description provided for @adminOpsPanoramaGrossColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Bruto'**
  String get adminOpsPanoramaGrossColumn;

  /// No description provided for @adminOpsPanoramaDebtColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Dívida'**
  String get adminOpsPanoramaDebtColumn;

  /// No description provided for @adminOpsPanoramaReferenceColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Referência'**
  String get adminOpsPanoramaReferenceColumn;

  /// No description provided for @adminOpsPanoramaClientColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Cliente'**
  String get adminOpsPanoramaClientColumn;

  /// No description provided for @adminOpsPanoramaEndColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Fim'**
  String get adminOpsPanoramaEndColumn;

  /// No description provided for @adminOpsPanoramaTotalColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Total'**
  String get adminOpsPanoramaTotalColumn;

  /// No description provided for @adminOpsPanoramaRequestColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pedido'**
  String get adminOpsPanoramaRequestColumn;

  /// No description provided for @adminOpsPanoramaDriverNameHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Nome ou referência legível'**
  String get adminOpsPanoramaDriverNameHint;

  /// No description provided for @adminOpsPanoramaVehicleHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Matrícula ou identificação útil'**
  String get adminOpsPanoramaVehicleHint;

  /// No description provided for @adminOpsPanoramaViewFiltersTitle.
  ///
  /// In pt_PT, this message translates to:
  /// **'Vista e filtros'**
  String get adminOpsPanoramaViewFiltersTitle;

  /// No description provided for @adminOpsPanoramaClearFiltersTooltip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Limpar filtros'**
  String get adminOpsPanoramaClearFiltersTooltip;

  /// No description provided for @adminOpsPanoramaDriverColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motorista'**
  String get adminOpsPanoramaDriverColumn;

  /// No description provided for @adminOpsPanoramaVehicleColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Viatura'**
  String get adminOpsPanoramaVehicleColumn;

  /// No description provided for @adminOpsPanoramaStatusColumn.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado'**
  String get adminOpsPanoramaStatusColumn;

  /// No description provided for @adminOpsPanoramaLimitWarning.
  ///
  /// In pt_PT, this message translates to:
  /// **'O resultado ultrapassa 5000 linhas. O ecrã mostra o teto local atual, mas a exportação completa está bloqueada até refinar os filtros.'**
  String get adminOpsPanoramaLimitWarning;

  /// No description provided for @commonProcessingLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'A processar...'**
  String get commonProcessingLabel;

  /// No description provided for @durationMinutesShort.
  ///
  /// In pt_PT, this message translates to:
  /// **'{minutes} min'**
  String durationMinutesShort(Object minutes);

  /// No description provided for @tripPackageManagementDeactivateSalesAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Desativar vendas'**
  String get tripPackageManagementDeactivateSalesAction;

  /// No description provided for @tripPackageManagementActivateSalesAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ativar vendas'**
  String get tripPackageManagementActivateSalesAction;

  /// No description provided for @tripPackageManagementArchivedChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Arquivado'**
  String get tripPackageManagementArchivedChip;

  /// No description provided for @tripPackageManagementSalesBlockedChip.
  ///
  /// In pt_PT, this message translates to:
  /// **'Vendas bloqueadas'**
  String get tripPackageManagementSalesBlockedChip;

  /// No description provided for @tripPackageManagementTransportTypesCount.
  ///
  /// In pt_PT, this message translates to:
  /// **'{count, plural, =1{1 tipo de transporte} other{{count} tipos de transporte}}'**
  String tripPackageManagementTransportTypesCount(num count);

  /// No description provided for @tripPackageOpsQueueDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Acompanhar aprovação, janela operacional, aceitação do motorista e incidentes dos packages.'**
  String get tripPackageOpsQueueDescription;

  /// No description provided for @tripPackageOpsQueueEmpty.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não existem bookings de package na fila operacional.'**
  String get tripPackageOpsQueueEmpty;

  /// No description provided for @tripPackageOpsRejectReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo da rejeição'**
  String get tripPackageOpsRejectReasonLabel;

  /// No description provided for @tripPackageOpsDepartureLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Saída: {value}'**
  String tripPackageOpsDepartureLabel(Object value);

  /// No description provided for @tripPackageOpsPickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha: {value}'**
  String tripPackageOpsPickupLabel(Object value);

  /// No description provided for @tripPackageOpsNextActionLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Próxima ação: {value}'**
  String tripPackageOpsNextActionLabel(Object value);

  /// No description provided for @tripPackageOpsIncidentLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Incidente: {value}'**
  String tripPackageOpsIncidentLabel(Object value);

  /// No description provided for @tripPackageOpsReasonLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Motivo: {value}'**
  String tripPackageOpsReasonLabel(Object value);

  /// No description provided for @tripPackageOpsApproveAction.
  ///
  /// In pt_PT, this message translates to:
  /// **'Aprovar'**
  String get tripPackageOpsApproveAction;

  /// No description provided for @tripPackageOpsNoDateDefined.
  ///
  /// In pt_PT, this message translates to:
  /// **'Sem data definida'**
  String get tripPackageOpsNoDateDefined;

  /// No description provided for @tripPackageOpsQueueLoadError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível carregar a fila operacional dos packages.'**
  String get tripPackageOpsQueueLoadError;

  /// No description provided for @clientTripPackagePurchaseDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha a recolha, o dia, a hora e o transporte. A escolha do transporte é sua e deve ser adequada ao grupo que pretende levar.'**
  String get clientTripPackagePurchaseDescription;

  /// No description provided for @clientTripPackagePickupLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Recolha'**
  String get clientTripPackagePickupLabel;

  /// No description provided for @clientTripPackageSelectPickupHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar recolha'**
  String get clientTripPackageSelectPickupHint;

  /// No description provided for @clientTripPackageDateLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Data'**
  String get clientTripPackageDateLabel;

  /// No description provided for @clientTripPackageSelectDateHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar data'**
  String get clientTripPackageSelectDateHint;

  /// No description provided for @clientTripPackageTimeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Hora'**
  String get clientTripPackageTimeLabel;

  /// No description provided for @clientTripPackageSelectTimeHint.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecionar hora'**
  String get clientTripPackageSelectTimeHint;

  /// No description provided for @clientTripPackageScheduleTimezoneError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não foi possível interpretar a data e hora escolhidas no timezone operacional.'**
  String get clientTripPackageScheduleTimezoneError;

  /// No description provided for @clientTripPackagePortugalScheduleLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Horário em Portugal'**
  String get clientTripPackagePortugalScheduleLabel;

  /// No description provided for @clientTripPackageBasePriceLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Preço base'**
  String get clientTripPackageBasePriceLabel;

  /// No description provided for @clientTripPackageAdjustmentLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Ajuste'**
  String get clientTripPackageAdjustmentLabel;

  /// No description provided for @clientTripPackageTotalChargeLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Total a cobrar'**
  String get clientTripPackageTotalChargeLabel;

  /// No description provided for @clientTripPackageLateCancellationWarning.
  ///
  /// In pt_PT, this message translates to:
  /// **'Compra permitida, mas já não poderá cancelar este package pela app.'**
  String get clientTripPackageLateCancellationWarning;

  /// No description provided for @clientTripPackageAboutTransportBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Não recolhemos número de pessoas. Escolha um transporte adequado ao grupo que pretende levar.'**
  String get clientTripPackageAboutTransportBody;

  /// No description provided for @clientTripPackageCancellationBody.
  ///
  /// In pt_PT, this message translates to:
  /// **'Pode cancelar até 1 hora antes do horário marcado. Dentro da última hora o cancelamento pelo cliente fica indisponível.'**
  String get clientTripPackageCancellationBody;

  /// No description provided for @clientTripPackagePickupRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione a recolha.'**
  String get clientTripPackagePickupRequiredError;

  /// No description provided for @clientTripPackageScheduleRequiredError.
  ///
  /// In pt_PT, this message translates to:
  /// **'Selecione uma data e hora válidas.'**
  String get clientTripPackageScheduleRequiredError;

  /// No description provided for @clientTripPackagesPurchaseDescription.
  ///
  /// In pt_PT, this message translates to:
  /// **'Escolha um package, defina recolha, data, hora e o transporte adequado ao seu grupo.'**
  String get clientTripPackagesPurchaseDescription;

  /// No description provided for @clientTripPackageTransportOptionsCount.
  ///
  /// In pt_PT, this message translates to:
  /// **'{count, plural, =1{1 opção de transporte} other{{count} opções de transporte}}'**
  String clientTripPackageTransportOptionsCount(num count);

  /// No description provided for @clientTripPackageCommercialStatusLabel.
  ///
  /// In pt_PT, this message translates to:
  /// **'Estado comercial: {status}'**
  String clientTripPackageCommercialStatusLabel(Object status);

  /// No description provided for @reportExportCsv.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exportar CSV'**
  String get reportExportCsv;

  /// No description provided for @reportExportXlsx.
  ///
  /// In pt_PT, this message translates to:
  /// **'Exportar XLSX'**
  String get reportExportXlsx;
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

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
    case 'es':
      return AppLocalizationsEs();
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
