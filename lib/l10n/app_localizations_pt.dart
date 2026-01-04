// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Local Transport';

  @override
  String get routeLoginTitle => 'Iniciar sessão';

  @override
  String get routeClientHomeTitle => 'Início do cliente';

  @override
  String get routeDriverHomeTitle => 'Início do motorista';

  @override
  String get routeDriverRequestsTitle => 'Pedidos pendentes';

  @override
  String get routeTripTitle => 'Viagem';

  @override
  String get routeChatTitle => 'Chat';

  @override
  String get routePaymentSummaryTitle => 'Pagamento';

  @override
  String get routeTripRatingTitle => 'Avaliar viagem';

  @override
  String get routeOnboardingTitle => 'Bem-vindo';

  @override
  String get routeNotFoundTitle => 'Não encontrado';

  @override
  String get routeNotFoundMessage => 'A página solicitada não foi encontrada.';

  @override
  String get chatMissingTripMessage =>
      'O chat não está disponível sem uma viagem ativa.';

  @override
  String get onboardingWelcomeTitle => 'Bem-vindo ao Local Transport';

  @override
  String get onboardingWelcomeMessage =>
      'Veja motoristas e viagens próximos no mapa após iniciar sessão.';

  @override
  String get onboardingStartAction => 'Começar';

  @override
  String get onboardingBackAction => 'Voltar';

  @override
  String get backAction => 'Voltar';

  @override
  String get onboardingLocationTitle => 'A localização ajuda';

  @override
  String get onboardingLocationMessage =>
      'A sua localização permite mostrar motoristas próximos e melhorar a precisão das recolhas.';

  @override
  String get onboardingLocationAllowAction => 'Permitir localização';

  @override
  String get onboardingLocationSkipAction => 'Agora não';

  @override
  String get loginTitle => 'Iniciar sessão';

  @override
  String get loginSubtitle =>
      'Introduza as suas credenciais de trabalho para aceder ao Local Transport.';

  @override
  String get authFailureTitle => 'Não foi possível iniciar sessão';

  @override
  String get dismissAction => 'Fechar';

  @override
  String get skipAction => 'Ignorar';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get accountAction => 'Conta';

  @override
  String get accountSheetTitle => 'A sua conta';

  @override
  String get accountSheetSubtitle => 'Gerir sessão e preferências';

  @override
  String get accountSheetSignedInLabel => 'Sessão iniciada';

  @override
  String get accountSheetPreferencesHint =>
      'As preferências ficam disponíveis em breve.';

  @override
  String get logoutAction => 'Terminar sessão';

  @override
  String get logoutConfirmTitle => 'Terminar sessão?';

  @override
  String get logoutConfirmMessage =>
      'Tem a certeza de que pretende terminar a sessão?';

  @override
  String get logoutFailedMessage =>
      'Não foi possível terminar a sessão. Tente novamente.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'client@localtransport.com';

  @override
  String get passwordLabel => 'Palavra-passe';

  @override
  String get passwordHint => 'Introduza a sua palavra-passe';

  @override
  String get loginCta => 'Entrar';

  @override
  String get authMissingCredentials =>
      'O email e a palavra-passe são obrigatórios.';

  @override
  String get authInvalidEmail => 'O endereço de email não é válido.';

  @override
  String get authInvalidCredentials =>
      'O email ou a palavra-passe estão incorretos.';

  @override
  String get authUnsupportedRole => 'A conta não tem um perfil suportado.';

  @override
  String get authGenericError =>
      'Não foi possível iniciar sessão de momento. Tente novamente.';

  @override
  String get fieldRequiredError => 'Obrigatório';

  @override
  String clientHomeGreeting(Object name) {
    return 'Olá, $name';
  }

  @override
  String get clientHomeSubtitle => 'Planeie a sua próxima viagem com conforto.';

  @override
  String get clientHomeServiceArea => 'Cabo Verde';

  @override
  String get clientHomeSheetTitle => 'Viagens próximas';

  @override
  String get clientHomeRequestSheetTitle => 'Pedir viagem';

  @override
  String get clientHomeCompactSearchPlaceholder => 'Definir recolha e destino';

  @override
  String get clientHomeRideOptionsTitle => 'Opções de viagem';

  @override
  String get clientHomeRecentDestinationsTitle => 'Destinos recentes';

  @override
  String get clientHomeSuggestedDestinationsTitle => 'Destinos sugeridos';

  @override
  String get clientHomeMatchedLocationsTitle => 'Localizações correspondentes';

  @override
  String get clientHomeMatchedLocationsEmptyMessage =>
      'Não foram encontradas localizações.';

  @override
  String get clientHomeMatchedLocationsLoadFailedMessage =>
      'Não foi possível carregar as localizações correspondentes.';

  @override
  String get clientHomeSetDestinationTitle => 'Defina o seu destino';

  @override
  String get clientHomeDragMapHint => 'Arraste o mapa para mover o pino';

  @override
  String get clientHomeRecenterAction => 'Centrar mapa';

  @override
  String get clientHomeSelectedLocationLabel => 'Local selecionado';

  @override
  String get clientHomeSearchDestinationCta => 'Pesquisar destino';

  @override
  String get clientHomePlanRideTitle => 'Planear a viagem';

  @override
  String get pickupInputHint => 'Localização atual';

  @override
  String get destinationInputTitle => 'Para onde vamos?';

  @override
  String get destinationInputLabel => 'Destino';

  @override
  String get destinationInputHint => 'Introduza a morada ou local';

  @override
  String get destinationInputHelper =>
      'Pode ajustar o destino no mapa mais tarde.';

  @override
  String get rideOptionsLoadFailedMessage =>
      'Não foi possível carregar as opções de viagem.';

  @override
  String get destinationSuggestionsLoadFailedMessage =>
      'Não foi possível carregar os destinos sugeridos.';

  @override
  String get rideOptionBasicLabel => 'Básico';

  @override
  String get rideOptionBasicDescription => 'Conforto diário';

  @override
  String get rideOptionPremiumLabel => 'Premium';

  @override
  String get rideOptionPremiumDescription => 'Mais espaço e silêncio';

  @override
  String get rideOptionSharedLabel => 'Partilhado';

  @override
  String get rideOptionSharedDescription => 'Tarifa mais baixa com paragens';

  @override
  String rideOptionEtaLabel(Object eta) {
    return 'Chegada em $eta';
  }

  @override
  String get destinationSuggestionHomeLabel => 'Casa';

  @override
  String get destinationSuggestionHomeSubtitle => 'Morada guardada';

  @override
  String get destinationSuggestionWorkLabel => 'Trabalho';

  @override
  String get destinationSuggestionWorkSubtitle => 'Destino frequente';

  @override
  String get destinationSuggestionAirportLabel => 'Aeroporto';

  @override
  String get destinationSuggestionAirportSubtitle => 'Terminal principal';

  @override
  String get destinationSuggestionCityCenterLabel => 'Centro da cidade';

  @override
  String get destinationSuggestionCityCenterSubtitle => 'Zona central';

  @override
  String get destinationSuggestionTrainStationLabel => 'Estação';

  @override
  String get destinationSuggestionTrainStationSubtitle =>
      'Plataforma principal';

  @override
  String driverHomeGreeting(Object name) {
    return 'Olá, $name';
  }

  @override
  String get driverHomeSubtitle => 'Esteja pronto para aceitar novas viagens.';

  @override
  String get driverAvailabilityTitle => 'Disponibilidade';

  @override
  String get availableDriversTitle => 'Motoristas disponíveis';

  @override
  String get driverAvailabilityLoadFailed =>
      'Não foi possível carregar a disponibilidade dos motoristas.';

  @override
  String get noDriversAvailable => 'Não há motoristas disponíveis de momento.';

  @override
  String get driverStatusOnline => 'Online';

  @override
  String get driverStatusOffline => 'Offline';

  @override
  String get mapUnavailableTitle => 'Mapa indisponível';

  @override
  String get mapDisabledMessage =>
      'O Google Maps está desativado nesta versão.';

  @override
  String get mapUnavailableWebMessage =>
      'O Google Maps não está disponível na web.';

  @override
  String get mapMissingApiKeyMessage =>
      'A chave da API do Google Maps está em falta.';

  @override
  String get mapPlatformUnavailableMessage =>
      'A integração do Google Maps não está disponível.';

  @override
  String get mapPlatformErrorMessage =>
      'Não foi possível verificar a disponibilidade do Google Maps.';

  @override
  String get mapUnavailableMessage => 'O Google Maps não está disponível.';

  @override
  String get mapDisabledTrackingMessage =>
      'O Google Maps está desativado nesta versão. Acompanhe viagens na app móvel.';

  @override
  String get mapDisabledNavigationMessage =>
      'O Google Maps está desativado nesta versão. Use a app móvel para navegação.';

  @override
  String get defaultClientName => 'Cliente';

  @override
  String get defaultDriverName => 'Motorista';

  @override
  String get locationAccessNeededTitle => 'Acesso à localização necessário';

  @override
  String get locationAccessNeededMessage =>
      'Ative a localização para mostrar a sua posição no mapa.';

  @override
  String get locationBlockedTitle => 'Localização bloqueada';

  @override
  String get locationBlockedMessage =>
      'Abra as definições para permitir a localização para o Local Transport.';

  @override
  String get locationUnavailableTitle => 'Localização indisponível';

  @override
  String get locationPermissionCheckFailed =>
      'Não foi possível verificar a permissão de localização.';

  @override
  String get locationPermissionRequestFailed =>
      'Não foi possível pedir a permissão de localização.';

  @override
  String get locationPermissionOpenSettingsFailed =>
      'Não foi possível abrir as definições neste momento.';

  @override
  String get allowAction => 'Permitir';

  @override
  String get openSettingsAction => 'Abrir definições';

  @override
  String get locationBroadcastNeededMessage =>
      'Ative a localização para partilhar a sua posição com os passageiros.';

  @override
  String get locationBlockedSettingsMessage =>
      'Abra as definições para permitir as permissões de localização.';

  @override
  String get driversUnavailableTitle => 'Motoristas indisponíveis';

  @override
  String get driversLoadFailedMessage =>
      'Não foi possível carregar motoristas neste momento.';

  @override
  String get requestTripCta => 'Pedir viagem';

  @override
  String get selectDriverToContinueHelper =>
      'Selecione um motorista para continuar';

  @override
  String get driverSelectedLabel => 'Motorista selecionado';

  @override
  String continueWithDriverCta(Object driverName) {
    return 'Continuar com $driverName';
  }

  @override
  String welcomeDriver(Object name) {
    return 'Bem-vindo, $name';
  }

  @override
  String get driverOnlineStatus => 'Está online';

  @override
  String get driverOfflineStatus => 'Está offline';

  @override
  String get driverAvailabilityWatchFailed =>
      'Não foi possível carregar a disponibilidade.';

  @override
  String get driverAvailabilityUpdateFailed =>
      'Não foi possível atualizar a disponibilidade.';

  @override
  String get noActiveTripTitle => 'Sem viagem ativa';

  @override
  String get noActiveTripMessage =>
      'Verifique os pedidos pendentes para aceitar a próxima viagem.';

  @override
  String get viewIncomingRequestsCta => 'Ver pedidos pendentes';

  @override
  String get currentTripTitle => 'Viagem atual';

  @override
  String tripClientLabel(Object client) {
    return 'Cliente: $client';
  }

  @override
  String tripPickupLabel(Object location) {
    return 'Recolha: $location';
  }

  @override
  String tripDestinationLabel(Object location) {
    return 'Destino: $location';
  }

  @override
  String get tripStatusLabel => 'Estado';

  @override
  String get tripFareLabel => 'Tarifa';

  @override
  String get tripDistanceLabel => 'Distância';

  @override
  String get tripEtaLabel => 'ETA';

  @override
  String get paymentSummaryTitle => 'Resumo do pagamento';

  @override
  String get paymentSummarySubtitle =>
      'Revise o resumo da viagem e confirme o método de pagamento.';

  @override
  String get paymentSummaryFailedTitle => 'Detalhes de pagamento indisponíveis';

  @override
  String get paymentDetailsLoadFailedMessage =>
      'Não foi possível carregar os detalhes de pagamento neste momento.';

  @override
  String get paymentMethodUpdateFailedMessage =>
      'Não foi possível atualizar o método de pagamento neste momento.';

  @override
  String get paymentBreakdownTitle => 'Resumo da viagem';

  @override
  String get paymentDistanceLabel => 'Distância';

  @override
  String get paymentDurationLabel => 'Duração';

  @override
  String get paymentTotalLabel => 'Tarifa total';

  @override
  String get paymentMethodSectionTitle => 'Método de pagamento';

  @override
  String paymentMethodCardLabel(Object lastFour) {
    return 'Cartão •••• $lastFour';
  }

  @override
  String get paymentMethodCashLabel => 'Dinheiro';

  @override
  String get paymentMethodWalletLabel => 'Carteira';

  @override
  String get paymentContinueCta => 'Continuar para avaliação';

  @override
  String get tripRatingTitle => 'Avaliar a viagem';

  @override
  String get tripRatingSubtitle =>
      'Partilhe feedback para melhorar a experiência.';

  @override
  String get tripRatingPrompt => 'Como foi a viagem?';

  @override
  String get tripRatingFeedbackLabel => 'Comentário adicional (opcional)';

  @override
  String get tripRatingFeedbackHint => 'Partilhe o que devemos saber';

  @override
  String get tripRatingSubmitCta => 'Enviar avaliação';

  @override
  String get tripRatingFailedTitle => 'Não foi possível enviar a avaliação';

  @override
  String get tripRatingSubmitFailedMessage =>
      'Não foi possível enviar a avaliação neste momento.';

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
  String get openTripDetailsCta => 'Abrir detalhes da viagem';

  @override
  String get tripStatusRequested => 'Pedido';

  @override
  String get tripStatusAccepted => 'Aceite';

  @override
  String get tripStatusArrived => 'Chegado';

  @override
  String get tripStatusInProgress => 'Em curso';

  @override
  String get tripStatusCompleted => 'Concluído';

  @override
  String get tripStatusCancelled => 'Cancelado';

  @override
  String get acceptTripCta => 'Aceitar viagem';

  @override
  String get markArrivalCta => 'Marcar chegada';

  @override
  String get startTripCta => 'Iniciar viagem';

  @override
  String get endTripCta => 'Terminar viagem';

  @override
  String tripStatusLabelValue(Object status) {
    return 'Estado: $status';
  }

  @override
  String tripFareValue(Object price) {
    return 'Tarifa: $price';
  }

  @override
  String get requestTripTitle => 'Pedir viagem';

  @override
  String get pickupLabel => 'Recolha';

  @override
  String get destinationLabel => 'Destino';

  @override
  String get locationPending => 'A aguardar confirmação';

  @override
  String get locationConfirmed => 'Local confirmado';

  @override
  String get tripUpdateFailedTitle => 'Falha ao atualizar a viagem';

  @override
  String get confirmPickupCta => 'Confirmar recolha';

  @override
  String get confirmDestinationCta => 'Confirmar destino';

  @override
  String get confirmRequestCta => 'Confirmar pedido';

  @override
  String get cancelRequestCta => 'Cancelar pedido';

  @override
  String get contactDriverCta => 'Contactar motorista';

  @override
  String get driverRatingLabel => 'Avaliação';

  @override
  String get driverRatingUnavailable => 'Sem avaliações';

  @override
  String get reviewConfirmationCardTitle => 'Motorista e estimativa';

  @override
  String get valueUnavailable => 'Indisponível';

  @override
  String get clearAction => 'Limpar';

  @override
  String get estimatedFareTitle => 'Estimativa da viagem';

  @override
  String get selectPickupTitle => 'Selecionar local de recolha';

  @override
  String get selectPickupDescription =>
      'Desloque o mapa até ao ponto de recolha e confirme.';

  @override
  String get selectDestinationTitle => 'Selecionar destino';

  @override
  String get selectDestinationDescription =>
      'Ajuste o mapa até ao destino e confirme.';

  @override
  String get reviewConfirmTitle => 'Rever e confirmar';

  @override
  String get reviewConfirmDescription =>
      'Verifique a estimativa e confirme o pedido.';

  @override
  String get tripEstimateFailedMessage =>
      'Não foi possível calcular a estimativa da viagem.';

  @override
  String get tripRequestFailedMessage => 'Não foi possível pedir a viagem.';

  @override
  String get tripWatchFailedMessage => 'Não foi possível acompanhar a viagem.';

  @override
  String get tripUpdateFailedMessage => 'Não foi possível atualizar a viagem.';

  @override
  String get tripTrackingTitle => 'Acompanhamento da viagem';

  @override
  String get tripDataUnavailableMessage =>
      'Os dados da viagem ainda não estão disponíveis.';

  @override
  String get waitingForTripDetailsMessage => 'A aguardar detalhes da viagem...';

  @override
  String get etaCountdownLabel => 'Chegada estimada';

  @override
  String etaCountdownValue(Object minutes, Object seconds) {
    return '$minutes:$seconds';
  }

  @override
  String driverLabel(Object name) {
    return 'Motorista: $name';
  }

  @override
  String vehicleLabel(Object model, Object plate) {
    return 'Veículo: $model • $plate';
  }

  @override
  String get shareEtaTitle => 'ETA da viagem';

  @override
  String get shareEtaSubject => 'ETA da viagem';

  @override
  String get shareEtaDriverLabel => 'Motorista:';

  @override
  String get shareEtaClientLabel => 'Cliente:';

  @override
  String get shareEtaEtaLabel => 'Chegada estimada:';

  @override
  String get shareEtaFooterLabel => 'Enviado via';

  @override
  String get chatTitle => 'Chat';

  @override
  String get shareEtaCta => 'Partilhar ETA';

  @override
  String get safetyEmergencyCta => 'Segurança/Emergência';

  @override
  String get openInGoogleMapsCta => 'Abrir no Google Maps';

  @override
  String get cancelTripCta => 'Cancelar viagem';

  @override
  String get safetySheetTitle => 'Precisa de ajuda?';

  @override
  String get safetySheetSubtitle =>
      'Contacte a emergência ou o apoio para assistência imediata.';

  @override
  String get safetyEmergencyNumber => '112';

  @override
  String get safetySupportNumber => '800123456';

  @override
  String safetyEmergencyCallCta(Object number) {
    return 'Ligar para a emergência ($number)';
  }

  @override
  String safetySupportCallCta(Object number) {
    return 'Ligar para o apoio ($number)';
  }

  @override
  String get activeTripTitle => 'Viagem ativa';

  @override
  String get routeUpdateTitle => 'Atualização de rota';

  @override
  String get routeUpdateFailedMessage => 'Não foi possível atualizar a rota.';

  @override
  String get noActiveTripAssignedMessage =>
      'Ainda não foi atribuída uma viagem ativa.';

  @override
  String get noActiveTripIncomingMessage =>
      'Consulte os pedidos pendentes para aceitar uma viagem.';

  @override
  String get driverTripWatchFailed =>
      'Não foi possível carregar a viagem ativa.';

  @override
  String get driverTripUpdateFailed => 'Não foi possível atualizar a viagem.';

  @override
  String get incomingRequestsTitle => 'Pedidos pendentes';

  @override
  String incomingRequestsSubtitle(Object name) {
    return 'Olá $name, reveja e responda aos pedidos atribuídos.';
  }

  @override
  String get requestsTitle => 'Pedidos';

  @override
  String get requestsUnavailableTitle => 'Pedidos indisponíveis';

  @override
  String get requestsLoadFailedMessage =>
      'Não foi possível carregar os pedidos de viagem.';

  @override
  String get noIncomingRequestsMessage =>
      'Não há pedidos pendentes neste momento.';

  @override
  String tripIdLabel(Object id) {
    return 'Viagem $id';
  }

  @override
  String tripRouteSummary(Object pickup, Object destination) {
    return 'Recolha $pickup → $destination';
  }

  @override
  String tripRouteLabelsSummary(Object pickup, Object destination) {
    return '$pickup → $destination';
  }

  @override
  String get selectRequestMessage =>
      'Selecione um pedido para ver os detalhes.';

  @override
  String get tripPreviewTitle => 'Pré-visualização da viagem';

  @override
  String estimatedFareValue(Object price) {
    return 'Estimativa: $price';
  }

  @override
  String get requestUpdateFailedMessage =>
      'Não foi possível atualizar o pedido.';

  @override
  String get rejectTripCta => 'Rejeitar';

  @override
  String get chatUnavailableTitle => 'Chat indisponível';

  @override
  String get chatMessageHint => 'Escreva uma mensagem ao motorista';

  @override
  String get chatSenderClientLabel => 'Cliente';

  @override
  String get chatSenderDriverLabel => 'Motorista';

  @override
  String get chatSenderAdminLabel => 'Sistema';

  @override
  String get sendMessageAction => 'Enviar';

  @override
  String get chatEmptyMessage => 'Ainda não há mensagens.';

  @override
  String get chatWatchFailedMessage => 'Não foi possível carregar o chat.';

  @override
  String get chatSendFailedMessage => 'Não foi possível enviar a mensagem.';
}

/// The translations for Portuguese, as used in Portugal (`pt_PT`).
class AppLocalizationsPtPt extends AppLocalizationsPt {
  AppLocalizationsPtPt() : super('pt_PT');

  @override
  String get appTitle => 'Local Transport';

  @override
  String get routeLoginTitle => 'Iniciar sessão';

  @override
  String get routeClientHomeTitle => 'Início do cliente';

  @override
  String get routeDriverHomeTitle => 'Início do motorista';

  @override
  String get routeDriverRequestsTitle => 'Pedidos pendentes';

  @override
  String get routeTripTitle => 'Viagem';

  @override
  String get routeChatTitle => 'Chat';

  @override
  String get routePaymentSummaryTitle => 'Pagamento';

  @override
  String get routeTripRatingTitle => 'Avaliar viagem';

  @override
  String get routeOnboardingTitle => 'Bem-vindo';

  @override
  String get routeNotFoundTitle => 'Não encontrado';

  @override
  String get routeNotFoundMessage => 'A página solicitada não foi encontrada.';

  @override
  String get chatMissingTripMessage =>
      'O chat não está disponível sem uma viagem ativa.';

  @override
  String get onboardingWelcomeTitle => 'Bem-vindo ao Local Transport';

  @override
  String get onboardingWelcomeMessage =>
      'Veja motoristas e viagens próximos no mapa após iniciar sessão.';

  @override
  String get onboardingStartAction => 'Começar';

  @override
  String get onboardingBackAction => 'Voltar';

  @override
  String get backAction => 'Voltar';

  @override
  String get onboardingLocationTitle => 'A localização ajuda';

  @override
  String get onboardingLocationMessage =>
      'A sua localização permite mostrar motoristas próximos e melhorar a precisão das recolhas.';

  @override
  String get onboardingLocationAllowAction => 'Permitir localização';

  @override
  String get onboardingLocationSkipAction => 'Agora não';

  @override
  String get loginTitle => 'Iniciar sessão';

  @override
  String get loginSubtitle =>
      'Introduza as suas credenciais de trabalho para aceder ao Local Transport.';

  @override
  String get authFailureTitle => 'Não foi possível iniciar sessão';

  @override
  String get dismissAction => 'Fechar';

  @override
  String get skipAction => 'Ignorar';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get accountAction => 'Conta';

  @override
  String get accountSheetTitle => 'A sua conta';

  @override
  String get accountSheetSubtitle => 'Gerir sessão e preferências';

  @override
  String get accountSheetSignedInLabel => 'Sessão iniciada';

  @override
  String get accountSheetPreferencesHint =>
      'As preferências ficam disponíveis em breve.';

  @override
  String get logoutAction => 'Terminar sessão';

  @override
  String get logoutConfirmTitle => 'Terminar sessão?';

  @override
  String get logoutConfirmMessage =>
      'Tem a certeza de que pretende terminar a sessão?';

  @override
  String get logoutFailedMessage =>
      'Não foi possível terminar a sessão. Tente novamente.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'client@localtransport.com';

  @override
  String get passwordLabel => 'Palavra-passe';

  @override
  String get passwordHint => 'Introduza a sua palavra-passe';

  @override
  String get loginCta => 'Entrar';

  @override
  String get authMissingCredentials =>
      'O email e a palavra-passe são obrigatórios.';

  @override
  String get authInvalidEmail => 'O endereço de email não é válido.';

  @override
  String get authInvalidCredentials =>
      'O email ou a palavra-passe estão incorretos.';

  @override
  String get authUnsupportedRole => 'A conta não tem um perfil suportado.';

  @override
  String get authGenericError =>
      'Não foi possível iniciar sessão de momento. Tente novamente.';

  @override
  String get fieldRequiredError => 'Obrigatório';

  @override
  String clientHomeGreeting(Object name) {
    return 'Olá, $name';
  }

  @override
  String get clientHomeSubtitle => 'Planeie a sua próxima viagem com conforto.';

  @override
  String get clientHomeServiceArea => 'Cabo Verde';

  @override
  String get clientHomeSheetTitle => 'Viagens próximas';

  @override
  String get clientHomeRequestSheetTitle => 'Pedir viagem';

  @override
  String get clientHomeCompactSearchPlaceholder => 'Definir recolha e destino';

  @override
  String get clientHomeRideOptionsTitle => 'Opções de viagem';

  @override
  String get clientHomeRecentDestinationsTitle => 'Destinos recentes';

  @override
  String get clientHomeSuggestedDestinationsTitle => 'Destinos sugeridos';

  @override
  String get clientHomeMatchedLocationsTitle => 'Localizações correspondentes';

  @override
  String get clientHomeMatchedLocationsEmptyMessage =>
      'Não foram encontradas localizações.';

  @override
  String get clientHomeMatchedLocationsLoadFailedMessage =>
      'Não foi possível carregar as localizações correspondentes.';

  @override
  String get clientHomeSetDestinationTitle => 'Defina o seu destino';

  @override
  String get clientHomeDragMapHint => 'Arraste o mapa para mover o pino';

  @override
  String get clientHomeRecenterAction => 'Centrar mapa';

  @override
  String get clientHomeSelectedLocationLabel => 'Local selecionado';

  @override
  String get clientHomeSearchDestinationCta => 'Pesquisar destino';

  @override
  String get clientHomePlanRideTitle => 'Planear a viagem';

  @override
  String get pickupInputHint => 'Localização atual';

  @override
  String get destinationInputTitle => 'Para onde vamos?';

  @override
  String get destinationInputLabel => 'Destino';

  @override
  String get destinationInputHint => 'Introduza a morada ou local';

  @override
  String get destinationInputHelper =>
      'Pode ajustar o destino no mapa mais tarde.';

  @override
  String get rideOptionsLoadFailedMessage =>
      'Não foi possível carregar as opções de viagem.';

  @override
  String get destinationSuggestionsLoadFailedMessage =>
      'Não foi possível carregar os destinos sugeridos.';

  @override
  String get rideOptionBasicLabel => 'Básico';

  @override
  String get rideOptionBasicDescription => 'Conforto diário';

  @override
  String get rideOptionPremiumLabel => 'Premium';

  @override
  String get rideOptionPremiumDescription => 'Mais espaço e silêncio';

  @override
  String get rideOptionSharedLabel => 'Partilhado';

  @override
  String get rideOptionSharedDescription => 'Tarifa mais baixa com paragens';

  @override
  String rideOptionEtaLabel(Object eta) {
    return 'Chegada em $eta';
  }

  @override
  String get destinationSuggestionHomeLabel => 'Casa';

  @override
  String get destinationSuggestionHomeSubtitle => 'Morada guardada';

  @override
  String get destinationSuggestionWorkLabel => 'Trabalho';

  @override
  String get destinationSuggestionWorkSubtitle => 'Destino frequente';

  @override
  String get destinationSuggestionAirportLabel => 'Aeroporto';

  @override
  String get destinationSuggestionAirportSubtitle => 'Terminal principal';

  @override
  String get destinationSuggestionCityCenterLabel => 'Centro da cidade';

  @override
  String get destinationSuggestionCityCenterSubtitle => 'Zona central';

  @override
  String get destinationSuggestionTrainStationLabel => 'Estação';

  @override
  String get destinationSuggestionTrainStationSubtitle =>
      'Plataforma principal';

  @override
  String driverHomeGreeting(Object name) {
    return 'Olá, $name';
  }

  @override
  String get driverHomeSubtitle => 'Esteja pronto para aceitar novas viagens.';

  @override
  String get driverAvailabilityTitle => 'Disponibilidade';

  @override
  String get availableDriversTitle => 'Motoristas disponíveis';

  @override
  String get driverAvailabilityLoadFailed =>
      'Não foi possível carregar a disponibilidade dos motoristas.';

  @override
  String get noDriversAvailable => 'Não há motoristas disponíveis de momento.';

  @override
  String get driverStatusOnline => 'Online';

  @override
  String get driverStatusOffline => 'Offline';

  @override
  String get mapUnavailableTitle => 'Mapa indisponível';

  @override
  String get mapDisabledMessage =>
      'O Google Maps está desativado nesta versão.';

  @override
  String get mapUnavailableWebMessage =>
      'O Google Maps não está disponível na web.';

  @override
  String get mapMissingApiKeyMessage =>
      'A chave da API do Google Maps está em falta.';

  @override
  String get mapPlatformUnavailableMessage =>
      'A integração do Google Maps não está disponível.';

  @override
  String get mapPlatformErrorMessage =>
      'Não foi possível verificar a disponibilidade do Google Maps.';

  @override
  String get mapUnavailableMessage => 'O Google Maps não está disponível.';

  @override
  String get mapDisabledTrackingMessage =>
      'O Google Maps está desativado nesta versão. Acompanhe viagens na app móvel.';

  @override
  String get mapDisabledNavigationMessage =>
      'O Google Maps está desativado nesta versão. Use a app móvel para navegação.';

  @override
  String get defaultClientName => 'Cliente';

  @override
  String get defaultDriverName => 'Motorista';

  @override
  String get locationAccessNeededTitle => 'Acesso à localização necessário';

  @override
  String get locationAccessNeededMessage =>
      'Ative a localização para mostrar a sua posição no mapa.';

  @override
  String get locationBlockedTitle => 'Localização bloqueada';

  @override
  String get locationBlockedMessage =>
      'Abra as definições para permitir a localização para o Local Transport.';

  @override
  String get locationUnavailableTitle => 'Localização indisponível';

  @override
  String get locationPermissionCheckFailed =>
      'Não foi possível verificar a permissão de localização.';

  @override
  String get locationPermissionRequestFailed =>
      'Não foi possível pedir a permissão de localização.';

  @override
  String get locationPermissionOpenSettingsFailed =>
      'Não foi possível abrir as definições neste momento.';

  @override
  String get allowAction => 'Permitir';

  @override
  String get openSettingsAction => 'Abrir definições';

  @override
  String get locationBroadcastNeededMessage =>
      'Ative a localização para partilhar a sua posição com os passageiros.';

  @override
  String get locationBlockedSettingsMessage =>
      'Abra as definições para permitir as permissões de localização.';

  @override
  String get driversUnavailableTitle => 'Motoristas indisponíveis';

  @override
  String get driversLoadFailedMessage =>
      'Não foi possível carregar motoristas neste momento.';

  @override
  String get requestTripCta => 'Pedir viagem';

  @override
  String get selectDriverToContinueHelper =>
      'Selecione um motorista para continuar';

  @override
  String get driverSelectedLabel => 'Motorista selecionado';

  @override
  String continueWithDriverCta(Object driverName) {
    return 'Continuar com $driverName';
  }

  @override
  String welcomeDriver(Object name) {
    return 'Bem-vindo, $name';
  }

  @override
  String get driverOnlineStatus => 'Está online';

  @override
  String get driverOfflineStatus => 'Está offline';

  @override
  String get driverAvailabilityWatchFailed =>
      'Não foi possível carregar a disponibilidade.';

  @override
  String get driverAvailabilityUpdateFailed =>
      'Não foi possível atualizar a disponibilidade.';

  @override
  String get noActiveTripTitle => 'Sem viagem ativa';

  @override
  String get noActiveTripMessage =>
      'Verifique os pedidos pendentes para aceitar a próxima viagem.';

  @override
  String get viewIncomingRequestsCta => 'Ver pedidos pendentes';

  @override
  String get currentTripTitle => 'Viagem atual';

  @override
  String tripClientLabel(Object client) {
    return 'Cliente: $client';
  }

  @override
  String tripPickupLabel(Object location) {
    return 'Recolha: $location';
  }

  @override
  String tripDestinationLabel(Object location) {
    return 'Destino: $location';
  }

  @override
  String get tripStatusLabel => 'Estado';

  @override
  String get tripFareLabel => 'Tarifa';

  @override
  String get tripDistanceLabel => 'Distância';

  @override
  String get tripEtaLabel => 'ETA';

  @override
  String get paymentSummaryTitle => 'Resumo do pagamento';

  @override
  String get paymentSummarySubtitle =>
      'Revise o resumo da viagem e confirme o método de pagamento.';

  @override
  String get paymentSummaryFailedTitle => 'Detalhes de pagamento indisponíveis';

  @override
  String get paymentDetailsLoadFailedMessage =>
      'Não foi possível carregar os detalhes de pagamento neste momento.';

  @override
  String get paymentMethodUpdateFailedMessage =>
      'Não foi possível atualizar o método de pagamento neste momento.';

  @override
  String get paymentBreakdownTitle => 'Resumo da viagem';

  @override
  String get paymentDistanceLabel => 'Distância';

  @override
  String get paymentDurationLabel => 'Duração';

  @override
  String get paymentTotalLabel => 'Tarifa total';

  @override
  String get paymentMethodSectionTitle => 'Método de pagamento';

  @override
  String paymentMethodCardLabel(Object lastFour) {
    return 'Cartão •••• $lastFour';
  }

  @override
  String get paymentMethodCashLabel => 'Dinheiro';

  @override
  String get paymentMethodWalletLabel => 'Carteira';

  @override
  String get paymentContinueCta => 'Continuar para avaliação';

  @override
  String get tripRatingTitle => 'Avaliar a viagem';

  @override
  String get tripRatingSubtitle =>
      'Partilhe feedback para melhorar a experiência.';

  @override
  String get tripRatingPrompt => 'Como foi a viagem?';

  @override
  String get tripRatingFeedbackLabel => 'Comentário adicional (opcional)';

  @override
  String get tripRatingFeedbackHint => 'Partilhe o que devemos saber';

  @override
  String get tripRatingSubmitCta => 'Enviar avaliação';

  @override
  String get tripRatingFailedTitle => 'Não foi possível enviar a avaliação';

  @override
  String get tripRatingSubmitFailedMessage =>
      'Não foi possível enviar a avaliação neste momento.';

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
  String get openTripDetailsCta => 'Abrir detalhes da viagem';

  @override
  String get tripStatusRequested => 'Pedido';

  @override
  String get tripStatusAccepted => 'Aceite';

  @override
  String get tripStatusArrived => 'Chegado';

  @override
  String get tripStatusInProgress => 'Em curso';

  @override
  String get tripStatusCompleted => 'Concluído';

  @override
  String get tripStatusCancelled => 'Cancelado';

  @override
  String get acceptTripCta => 'Aceitar viagem';

  @override
  String get markArrivalCta => 'Marcar chegada';

  @override
  String get startTripCta => 'Iniciar viagem';

  @override
  String get endTripCta => 'Terminar viagem';

  @override
  String tripStatusLabelValue(Object status) {
    return 'Estado: $status';
  }

  @override
  String tripFareValue(Object price) {
    return 'Tarifa: $price';
  }

  @override
  String get requestTripTitle => 'Pedir viagem';

  @override
  String get pickupLabel => 'Recolha';

  @override
  String get destinationLabel => 'Destino';

  @override
  String get locationPending => 'A aguardar confirmação';

  @override
  String get locationConfirmed => 'Local confirmado';

  @override
  String get tripUpdateFailedTitle => 'Falha ao atualizar a viagem';

  @override
  String get confirmPickupCta => 'Confirmar recolha';

  @override
  String get confirmDestinationCta => 'Confirmar destino';

  @override
  String get confirmRequestCta => 'Confirmar pedido';

  @override
  String get cancelRequestCta => 'Cancelar pedido';

  @override
  String get contactDriverCta => 'Contactar motorista';

  @override
  String get driverRatingLabel => 'Avaliação';

  @override
  String get driverRatingUnavailable => 'Sem avaliações';

  @override
  String get reviewConfirmationCardTitle => 'Motorista e estimativa';

  @override
  String get valueUnavailable => 'Indisponível';

  @override
  String get clearAction => 'Limpar';

  @override
  String get estimatedFareTitle => 'Estimativa da viagem';

  @override
  String get selectPickupTitle => 'Selecionar local de recolha';

  @override
  String get selectPickupDescription =>
      'Desloque o mapa até ao ponto de recolha e confirme.';

  @override
  String get selectDestinationTitle => 'Selecionar destino';

  @override
  String get selectDestinationDescription =>
      'Ajuste o mapa até ao destino e confirme.';

  @override
  String get reviewConfirmTitle => 'Rever e confirmar';

  @override
  String get reviewConfirmDescription =>
      'Verifique a estimativa e confirme o pedido.';

  @override
  String get tripEstimateFailedMessage =>
      'Não foi possível calcular a estimativa da viagem.';

  @override
  String get tripRequestFailedMessage => 'Não foi possível pedir a viagem.';

  @override
  String get tripWatchFailedMessage => 'Não foi possível acompanhar a viagem.';

  @override
  String get tripUpdateFailedMessage => 'Não foi possível atualizar a viagem.';

  @override
  String get tripTrackingTitle => 'Acompanhamento da viagem';

  @override
  String get tripDataUnavailableMessage =>
      'Os dados da viagem ainda não estão disponíveis.';

  @override
  String get waitingForTripDetailsMessage => 'A aguardar detalhes da viagem...';

  @override
  String get etaCountdownLabel => 'Chegada estimada';

  @override
  String etaCountdownValue(Object minutes, Object seconds) {
    return '$minutes:$seconds';
  }

  @override
  String driverLabel(Object name) {
    return 'Motorista: $name';
  }

  @override
  String vehicleLabel(Object model, Object plate) {
    return 'Veículo: $model • $plate';
  }

  @override
  String get shareEtaTitle => 'ETA da viagem';

  @override
  String get shareEtaSubject => 'ETA da viagem';

  @override
  String get shareEtaDriverLabel => 'Motorista:';

  @override
  String get shareEtaClientLabel => 'Cliente:';

  @override
  String get shareEtaEtaLabel => 'Chegada estimada:';

  @override
  String get shareEtaFooterLabel => 'Enviado via';

  @override
  String get chatTitle => 'Chat';

  @override
  String get shareEtaCta => 'Partilhar ETA';

  @override
  String get safetyEmergencyCta => 'Segurança/Emergência';

  @override
  String get openInGoogleMapsCta => 'Abrir no Google Maps';

  @override
  String get cancelTripCta => 'Cancelar viagem';

  @override
  String get safetySheetTitle => 'Precisa de ajuda?';

  @override
  String get safetySheetSubtitle =>
      'Contacte a emergência ou o apoio para assistência imediata.';

  @override
  String get safetyEmergencyNumber => '112';

  @override
  String get safetySupportNumber => '800123456';

  @override
  String safetyEmergencyCallCta(Object number) {
    return 'Ligar para a emergência ($number)';
  }

  @override
  String safetySupportCallCta(Object number) {
    return 'Ligar para o apoio ($number)';
  }

  @override
  String get activeTripTitle => 'Viagem ativa';

  @override
  String get routeUpdateTitle => 'Atualização de rota';

  @override
  String get routeUpdateFailedMessage => 'Não foi possível atualizar a rota.';

  @override
  String get noActiveTripAssignedMessage =>
      'Ainda não foi atribuída uma viagem ativa.';

  @override
  String get noActiveTripIncomingMessage =>
      'Consulte os pedidos pendentes para aceitar uma viagem.';

  @override
  String get driverTripWatchFailed =>
      'Não foi possível carregar a viagem ativa.';

  @override
  String get driverTripUpdateFailed => 'Não foi possível atualizar a viagem.';

  @override
  String get incomingRequestsTitle => 'Pedidos pendentes';

  @override
  String incomingRequestsSubtitle(Object name) {
    return 'Olá $name, reveja e responda aos pedidos atribuídos.';
  }

  @override
  String get requestsTitle => 'Pedidos';

  @override
  String get requestsUnavailableTitle => 'Pedidos indisponíveis';

  @override
  String get requestsLoadFailedMessage =>
      'Não foi possível carregar os pedidos de viagem.';

  @override
  String get noIncomingRequestsMessage =>
      'Não há pedidos pendentes neste momento.';

  @override
  String tripIdLabel(Object id) {
    return 'Viagem $id';
  }

  @override
  String tripRouteSummary(Object pickup, Object destination) {
    return 'Recolha $pickup → $destination';
  }

  @override
  String tripRouteLabelsSummary(Object pickup, Object destination) {
    return '$pickup → $destination';
  }

  @override
  String get selectRequestMessage =>
      'Selecione um pedido para ver os detalhes.';

  @override
  String get tripPreviewTitle => 'Pré-visualização da viagem';

  @override
  String estimatedFareValue(Object price) {
    return 'Estimativa: $price';
  }

  @override
  String get requestUpdateFailedMessage =>
      'Não foi possível atualizar o pedido.';

  @override
  String get rejectTripCta => 'Rejeitar';

  @override
  String get chatUnavailableTitle => 'Chat indisponível';

  @override
  String get chatMessageHint => 'Escreva uma mensagem ao motorista';

  @override
  String get chatSenderClientLabel => 'Cliente';

  @override
  String get chatSenderDriverLabel => 'Motorista';

  @override
  String get chatSenderAdminLabel => 'Sistema';

  @override
  String get sendMessageAction => 'Enviar';

  @override
  String get chatEmptyMessage => 'Ainda não há mensagens.';

  @override
  String get chatWatchFailedMessage => 'Não foi possível carregar o chat.';

  @override
  String get chatSendFailedMessage => 'Não foi possível enviar a mensagem.';
}
