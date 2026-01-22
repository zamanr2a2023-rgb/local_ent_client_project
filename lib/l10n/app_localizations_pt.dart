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
  String get clientHomeFavoriteLocationsTitle => 'Favoritos';

  @override
  String get clientHomeFavoriteLocationsEmptyMessage =>
      'Ainda não existem favoritos.';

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
  String get clientHomeUpdatingLocationLabel => 'A atualizar localização…';

  @override
  String get clientHomeLocatingPickupLabel => 'A localizar…';

  @override
  String get pickupLocationStatusLocating => 'A localizar…';

  @override
  String get pickupLocationStatusFailed =>
      'Não foi possível obter a localização. Pesquise ou arraste o mapa.';

  @override
  String get clientHomeStartTypingMessage =>
      'Comece a escrever para ver sugestões.';

  @override
  String get clientHomeSearchDestinationCta => 'Pesquisar destino';

  @override
  String get clientHomeRecenterAction => 'Centrar mapa';

  @override
  String get clientHomeSelectedLocationLabel => 'Local selecionado';

  @override
  String get clientHomePinnedLocationLabel => 'Local fixado';

  @override
  String get clientHomePlanRideTitle => 'Planear a viagem';

  @override
  String dashboardGreeting(Object name) {
    return 'Boa tarde, $name';
  }

  @override
  String get dashboardGuestName => 'Convidado';

  @override
  String get dashboardSubtitle => 'Pronto quando estiver.';

  @override
  String get dashboardWhereToPlaceholder => 'Para onde?';

  @override
  String get dashboardQuickActionsTitle => 'Ações rápidas';

  @override
  String get dashboardQuickHomeTitle => 'Casa';

  @override
  String get dashboardQuickHomeSubtitle => 'Rua da Liberdade 210';

  @override
  String get dashboardQuickWorkTitle => 'Trabalho';

  @override
  String get dashboardQuickWorkSubtitle => 'Avenida do Comércio 45';

  @override
  String get dashboardQuickSavedTitle => 'Locais guardados';

  @override
  String get dashboardQuickSavedSubtitle => 'A sua lista de favoritos';

  @override
  String get dashboardQuickRecentTitle => 'Recente';

  @override
  String get dashboardQuickRecentSubtitle => 'Último local visitado';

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
  String get pickupInputHint => 'Localização atual';

  @override
  String get destinationPromptPlaceholder => 'Para onde?';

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
  String get locationEnableHintMessage =>
      'Ative a localização para recolha mais rápida.';

  @override
  String get locationEnableHintAction => 'Ativar';

  @override
  String get searchOfflineMessage =>
      'Sem ligação — escolha entre recentes ou favoritos.';

  @override
  String get searchNoResultsTitle => 'Sem resultados.';

  @override
  String get searchNoResultsHint => 'Experimente uma morada mais específica.';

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
  String get tripWaitingLabel => 'Tempo de espera';

  @override
  String get tripDurationLabel => 'Duração da viagem';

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
  String get tripStatusAtDestination => 'Chegou ao destino';

  @override
  String get tripStatusExtensionWindow => 'Janela de extensão (1 min)';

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
  String get confirmDestinationCta => 'Continuar';

  @override
  String get confirmRequestCta => 'Confirmar pedido';

  @override
  String get cancelRequestCta => 'Cancelar pedido';

  @override
  String get cancelRequestConfirmTitle => 'Cancelar pedido?';

  @override
  String get cancelRequestConfirmMessage =>
      'O cancelamento remove o pedido imediatamente.';

  @override
  String cancelRequestPolicyWindowMessage(Object duration) {
    return 'Cancelamento gratuito durante $duration.';
  }

  @override
  String get cancelRequestPolicyUnavailableMessage =>
      'Não foi possível obter a política de cancelamento de momento.';

  @override
  String get cancelRequestKeepCta => 'Manter pedido';

  @override
  String get cancelRequestConfirmCta => 'Confirmar cancelamento';

  @override
  String get cancelTripTitle => 'Cancelar viagem?';

  @override
  String get cancelTripMessage =>
      'O cancelamento termina a viagem imediatamente.';

  @override
  String get cancelTripKeepCta => 'Manter viagem';

  @override
  String get cancelTripConfirmCta => 'Confirmar cancelamento';

  @override
  String cancelTripBeforeArrivalFeeMessage(Object amount) {
    return 'Taxa de cancelamento antes da chegada: $amount';
  }

  @override
  String cancelTripAfterArrivalFeeMessage(Object amount) {
    return 'Taxa de cancelamento após a chegada: $amount';
  }

  @override
  String get cancelTripNoFeeMessage => 'Sem taxa de cancelamento.';

  @override
  String get cancelTripFeeUnavailableMessage =>
      'Não foi possível calcular a taxa de cancelamento.';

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
  String get clearDestinationLabel => 'Limpar destino';

  @override
  String get estimatedFareTitle => 'Estimativa da viagem';

  @override
  String get selectPickupTitle => 'Confirmar recolha';

  @override
  String get selectPickupDescription =>
      'Desloque o mapa até ao ponto de recolha e confirme.';

  @override
  String get selectDestinationTitle => 'Para onde?';

  @override
  String get confirmDestinationTitle => 'Confirmar destino';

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
  String get tripInTripTitle => 'Viagem em curso';

  @override
  String get tripInTripEtaLabel => 'ETA até ao destino';

  @override
  String get tripInTripDistanceLabel => 'Distância restante';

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
  String get driverNameLabel => 'Motorista';

  @override
  String get vehicleInfoLabel => 'Veículo';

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
  String get tripIdTitle => 'ID da viagem';

  @override
  String get tripReceiptTitle => 'Recibo da viagem';

  @override
  String get tripReceiptBreakdownTitle => 'Detalhe da tarifa';

  @override
  String get totalFareLabel => 'Valor total';

  @override
  String get fareMultiplierLabel => 'Multiplicador da tarifa';

  @override
  String get doneCta => 'Concluir';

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
  String get tripPreviewRouteDetailsTitle => 'Detalhes do percurso';

  @override
  String get tripPreviewFareBreakdownTitle => 'Detalhe da tarifa';

  @override
  String get tripPreviewDisclaimerTitle => 'Aviso';

  @override
  String get tripPreviewEstimatedFareLabel => 'Tarifa estimada';

  @override
  String get tripPreviewEstimatedEtaLabel => 'ETA para recolha';

  @override
  String get tripPreviewDriversAvailableLabel => 'Motoristas disponíveis';

  @override
  String get tripPreviewAvailabilityLabel => 'Disponibilidade';

  @override
  String get tripPreviewAvailabilityHigh => 'Alta disponibilidade';

  @override
  String get tripPreviewAvailabilityLimited => 'Disponibilidade limitada';

  @override
  String get tripPreviewAvailabilityNone => 'Sem disponibilidade';

  @override
  String get tripPreviewCancellationSectionTitle => 'Cancelamento';

  @override
  String get tripPreviewCancellationPolicyLabel => 'Política de cancelamento';

  @override
  String tripPreviewCancellationPolicySummary(Object minutes) {
    return 'Cancelamento gratuito dentro de $minutes minutos';
  }

  @override
  String get tripPreviewCancellationPolicyDetails =>
      'Após a janela de cancelamento gratuito, aplicam-se taxas de cancelamento padrão.';

  @override
  String get tripPreviewMockDataDisclaimer =>
      'As estimativas são calculadas com base em dados atuais e podem variar após a confirmação do pedido.';

  @override
  String get tripPreviewLearnMoreCta => 'Saiba mais';

  @override
  String get tripPreviewCalculatingMessage => 'A calcular…';

  @override
  String get tripPreviewEstimateFailedTitle => 'Estimativas indisponíveis';

  @override
  String get tripPreviewEstimateFailedMessage =>
      'Não foi possível calcular estimativas agora.';

  @override
  String get estimatingMessage => 'Calculando estimativa...';

  @override
  String get unavailableMessage => 'Indisponível';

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

  @override
  String get routePreviewTitle => 'Pré-visualização do trajeto';

  @override
  String get routePreviewMessage => 'A mostrar um resumo simples do trajeto.';

  @override
  String get expandAction => 'Expandir';

  @override
  String get collapseAction => 'Recolher';

  @override
  String clientDriversAvailableCount(Object count) {
    return '$count motoristas próximos';
  }

  @override
  String driverIncomingTripsCount(Object count) {
    return '$count pedidos pendentes';
  }

  @override
  String get routeAdminHomeTitle => 'Início da administração';

  @override
  String get clientTabHome => 'Início';

  @override
  String get clientTabReservations => 'Reservas';

  @override
  String get clientTabTrips => 'Viagens';

  @override
  String get clientTabAccount => 'Conta';

  @override
  String get driverTabAvailability => 'Disponibilidade';

  @override
  String get driverTabTrips => 'Pedidos';

  @override
  String get driverTabHistory => 'Viagens';

  @override
  String get driverTabAccount => 'Conta';

  @override
  String get adminTabDashboard => 'Painel';

  @override
  String get adminTabUsers => 'Utilizadores';

  @override
  String get adminTabFleet => 'Frota';

  @override
  String get adminTabTariffs => 'Tarifas';

  @override
  String get adminTabReports => 'Relatórios';

  @override
  String get adminTabAudit => 'Auditoria';

  @override
  String get retryAction => 'Tentar novamente';

  @override
  String get ctaRequestRide => 'Confirmar e pedir';

  @override
  String get ctaGoOnline => 'Ficar online';

  @override
  String get ctaGoOffline => 'Ficar offline';

  @override
  String get ctaAcceptTrip => 'Aceitar viagem';

  @override
  String get ctaDeclineTrip => 'Recusar';

  @override
  String get ctaSignOut => 'Terminar sessão';

  @override
  String get loadingMapTitle => 'A carregar mapa';

  @override
  String get loadingMapMessage => 'A preparar o mapa.';

  @override
  String get errorMapTitle => 'Mapa indisponível';

  @override
  String get emptyDriversTitle => 'Sem motoristas disponíveis';

  @override
  String get emptyDriversMessage =>
      'Não existem motoristas próximos de momento.';

  @override
  String get clientRideReadyTitle => 'Pronto para pedir';

  @override
  String get clientRideReadyMessage =>
      'Defina recolha e destino para continuar.';

  @override
  String get clientRequestingRideTitle => 'A pedir viagem';

  @override
  String get clientRequestingRideMessage => 'A procurar um motorista próximo.';

  @override
  String get clientRequestSubmittingTitle => 'A pedir…';

  @override
  String get clientRequestSubmittingMessage => 'A enviar o seu pedido.';

  @override
  String get clientSearchingDriverTitle => 'À procura de motorista…';

  @override
  String get clientSearchingDriverMessage =>
      'A procurar disponibilidade próxima.';

  @override
  String get clientDriverAssignedTitle => 'Motorista atribuído';

  @override
  String get clientDriverAssignedMessage =>
      'O motorista está a rever o pedido.';

  @override
  String get clientDriverAcceptedTitle => 'Motorista confirmado';

  @override
  String get clientDriverAcceptedMessage => 'O motorista aceitou a viagem.';

  @override
  String get clientDriverOnTheWayStatus => 'Motorista a caminho';

  @override
  String get clientDriverArrivedStatus => 'Motorista chegou à recolha';

  @override
  String get clientNotAttendedTitle => 'Motorista indisponível';

  @override
  String get clientNotAttendedMessage =>
      'O motorista não conseguiu aceitar. Tente novamente.';

  @override
  String get clientNoShowTitle => 'Não comparência registada';

  @override
  String get clientNoShowMessage => 'O motorista marcou uma não comparência.';

  @override
  String clientNoShowFeeMessage(Object fee) {
    return 'O motorista marcou uma não comparência. Taxa aplicada: $fee €.';
  }

  @override
  String get clientRequestFailedTitle => 'Pedido falhou';

  @override
  String get clientRequestFailedMessage =>
      'Não foi possível pedir a viagem agora.';

  @override
  String get clientBackToHomeCta => 'Voltar ao início';

  @override
  String get clientRequestAgainCta => 'Pedir novamente';

  @override
  String get clientCloseCta => 'Fechar';

  @override
  String get recoveryRequiredTitle => 'Não foi possível recuperar a sua viagem';

  @override
  String get recoveryRequiredMessage => 'Tente novamente ou volte ao início.';

  @override
  String get clientCancelTripCta => 'Cancelar viagem';

  @override
  String get clientCancelTripConfirmTitle => 'Cancelar viagem?';

  @override
  String get clientCancelTripConfirmMessage =>
      'O cancelamento termina a viagem imediatamente.';

  @override
  String get clientCancelTripConfirmCta => 'Confirmar cancelamento';

  @override
  String get clientCancelTripFeeHint =>
      'Poderá ser aplicada uma taxa de cancelamento dependendo do estado atual.';

  @override
  String get clientCancelTripFailedMessage =>
      'Não foi possível cancelar a viagem.';

  @override
  String get clientCancelTripNoFeeMessage => 'Cancelamento sem custos.';

  @override
  String clientCancelTripFeeMessage(Object amount) {
    return 'Taxa de cancelamento aplicada: $amount €.';
  }

  @override
  String get clientCancelTripResetCta => 'Pedir nova viagem';

  @override
  String get clientTripCancelledTitle => 'Viagem cancelada';

  @override
  String get clientTripCancelledMessage => 'A viagem foi cancelada.';

  @override
  String get clientTripCancelledByDriverTitle => 'Motorista cancelou';

  @override
  String get clientTripCancelledByDriverMessage =>
      'O motorista cancelou a viagem.';

  @override
  String get keepTripCta => 'Manter viagem';

  @override
  String get driverCancelTripCta => 'Cancelar viagem';

  @override
  String get driverCancelTripTitle => 'Cancelar viagem';

  @override
  String get driverCancelTripSubtitle => 'Selecione um motivo para registo.';

  @override
  String get driverCancelTripReasonLabel => 'Motivo';

  @override
  String get driverCancelTripNoteLabel => 'Nota adicional (opcional)';

  @override
  String get driverCancelTripNoteHint => 'Escreva um detalhe, se necessário.';

  @override
  String get driverCancelTripConfirmCta => 'Confirmar cancelamento';

  @override
  String get driverCancelTripFailedMessage =>
      'Não foi possível cancelar a viagem.';

  @override
  String get driverNoShowFailedMessage =>
      'Não foi possível marcar a não comparência.';

  @override
  String get driverCancelReasonVehicleIssue => 'Problema no veículo';

  @override
  String get driverCancelReasonUnsafeConditions => 'Condições inseguras';

  @override
  String get driverCancelReasonDelayedTooLong => 'Atraso demasiado longo';

  @override
  String get driverCancelReasonOther => 'Outro motivo';

  @override
  String get requestExtraTimeCta => 'Pedir tempo extra';

  @override
  String get extensionAcceptCta => 'Aceitar tempo extra';

  @override
  String get extensionDeclineCta => 'Recusar tempo extra';

  @override
  String get extensionRequestPendingMessage => 'Pedido de tempo extra enviado.';

  @override
  String get extensionRequestAcceptedMessage => 'Tempo extra aprovado.';

  @override
  String get extensionRequestDeclinedMessage => 'Tempo extra recusado.';

  @override
  String get extensionRequestExpiredMessage =>
      'Janela de tempo extra terminou.';

  @override
  String get clientDebtLimitTitle => 'Não foi possível pedir a viagem';

  @override
  String get clientDebtLimitMessage =>
      'O seu saldo atingiu o limite de dívida. Recarregue para pedir uma nova viagem.';

  @override
  String get driverDetailsLoadingMessage =>
      'A carregar os detalhes do motorista.';

  @override
  String get driverDetailsFailedMessage =>
      'Não foi possível carregar os detalhes do motorista.';

  @override
  String get loadingAvailabilityTitle => 'A verificar disponibilidade';

  @override
  String get loadingAvailabilityMessage => 'A obter o seu estado atual.';

  @override
  String get errorAvailabilityTitle => 'Disponibilidade indisponível';

  @override
  String get emptyDriverProfileTitle => 'Perfil em falta';

  @override
  String get emptyDriverProfileMessage =>
      'Não foi possível carregar o seu perfil de motorista.';

  @override
  String get driverAvailabilityTitle => 'Disponibilidade';

  @override
  String get driverAvailabilityOnlineMessage =>
      'Está visível para clientes e pode receber viagens.';

  @override
  String get driverAvailabilityOfflineMessage =>
      'Está offline e não receberá viagens.';

  @override
  String get loadingTripsTitle => 'A carregar viagens';

  @override
  String get loadingTripsMessage => 'A obter atualizações das viagens.';

  @override
  String get errorTripsTitle => 'Viagens indisponíveis';

  @override
  String get errorTripsMessage => 'Não foi possível carregar as viagens.';

  @override
  String get emptyIncomingTripsTitle => 'Sem pedidos';

  @override
  String get emptyIncomingTripsMessage =>
      'Mantenha-se online para receber novos pedidos.';

  @override
  String get driverIncomingTripsTitle => 'Pedidos recebidos';

  @override
  String get driverTripRequestTitle => 'Novo pedido de viagem';

  @override
  String driverTripRequestRoute(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  ) {
    return 'Recolha $pickupLat, $pickupLng → Destino $dropoffLat, $dropoffLng';
  }

  @override
  String get driverNavigateToPickupTitle => 'Navegar para a recolha';

  @override
  String get driverMarkEnRouteCta => 'A caminho da recolha';

  @override
  String get driverMarkArrivedCta => 'Cheguei à recolha';

  @override
  String get driverMarkNoShowCta => 'Marcar não comparência';

  @override
  String get driverStartTripCta => 'Iniciar viagem';

  @override
  String get driverArriveDestinationCta => 'Chegar ao destino';

  @override
  String get driverStartExtensionWindowCta => 'Iniciar janela de extensão';

  @override
  String get driverFinalizeTripCta => 'Finalizar viagem';

  @override
  String get loadingReservationsTitle => 'A carregar reservas';

  @override
  String get loadingReservationsMessage => 'A obter as suas reservas.';

  @override
  String get errorReservationsTitle => 'Reservas indisponíveis';

  @override
  String get errorReservationsMessage =>
      'Não foi possível carregar as reservas.';

  @override
  String get emptyReservationsTitle => 'Sem reservas';

  @override
  String get emptyReservationsMessage => 'Não existem reservas futuras.';

  @override
  String get createReservationCta => 'Criar reserva';

  @override
  String get createReservationTitle => 'Nova reserva';

  @override
  String get createReservationSubmitCta => 'Confirmar reserva';

  @override
  String get createReservationErrorTitle => 'Não foi possível criar a reserva';

  @override
  String get reservationDateLabel => 'Data da reserva';

  @override
  String get reservationDatePlaceholder => 'Selecione uma data.';

  @override
  String get reservationDateRequiredError => 'Selecione uma data.';

  @override
  String get reservationTimeLabel => 'Hora da reserva';

  @override
  String get reservationTimePlaceholder => 'Selecione uma hora.';

  @override
  String get reservationTimeRequiredError => 'Selecione uma hora.';

  @override
  String get selectDateCta => 'Escolher data';

  @override
  String get selectTimeCta => 'Escolher hora';

  @override
  String get reservationPickupSectionTitle => 'Local de recolha';

  @override
  String get reservationPickupLatitudeLabel => 'Latitude da recolha';

  @override
  String get reservationPickupLongitudeLabel => 'Longitude da recolha';

  @override
  String get reservationDestinationSectionTitle => 'Destino';

  @override
  String get reservationDestinationLatitudeLabel => 'Latitude do destino';

  @override
  String get reservationDestinationLongitudeLabel => 'Longitude do destino';

  @override
  String get reservationPastTimeError =>
      'A hora selecionada já passou. Escolha outro horário.';

  @override
  String get reservationDriverUnavailableError =>
      'Não há motoristas disponíveis para esse horário.';

  @override
  String get reservationVehicleUnavailableError =>
      'Não há veículos disponíveis para esse horário.';

  @override
  String get reservationCoordinateInvalidError =>
      'Introduza uma coordenada válida.';

  @override
  String get genericErrorMessage =>
      'Ocorreu um erro inesperado. Tente novamente.';

  @override
  String get reservationStatusScheduled => 'Estado: agendada';

  @override
  String get reservationStatusDispatched => 'Estado: em despacho';

  @override
  String get reservationStatusCompleted => 'Estado: concluída';

  @override
  String get reservationStatusFailed => 'Estado: não atendida';

  @override
  String get reservationFailedMessage =>
      'Não foi possível atribuir um motorista a tempo.';

  @override
  String reservationScheduledLabel(Object date, Object time) {
    return 'Agendada para $date às $time';
  }

  @override
  String reservationRouteLabel(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  ) {
    return 'Recolha $pickupLat, $pickupLng → Destino $dropoffLat, $dropoffLng';
  }

  @override
  String get emptyTripsTitle => 'Sem viagens';

  @override
  String get emptyTripsMessage =>
      'O histórico de viagens será apresentado aqui.';

  @override
  String get tripStatusAssigned => 'Motorista atribuído';

  @override
  String get tripStatusArriving => 'A caminho';

  @override
  String get tripStatusCancelledClient => 'Cancelada pelo cliente';

  @override
  String get tripStatusCancelledDriver => 'Cancelada pelo motorista';

  @override
  String get tripStatusNoShow => 'Cliente ausente';

  @override
  String get tripStatusFinalized => 'Finalizada';

  @override
  String get tripStatusCharged => 'Cobrança concluída';

  @override
  String get tripStatusDeclined => 'Recusada';

  @override
  String tripDateLabel(Object date) {
    return 'Data $date';
  }

  @override
  String get accountTitle => 'Conta';

  @override
  String get loadingAccountTitle => 'A carregar conta';

  @override
  String get loadingAccountMessage => 'A obter o seu perfil.';

  @override
  String get errorAccountTitle => 'Conta indisponível';

  @override
  String get errorAccountMessage => 'Não foi possível carregar a conta.';

  @override
  String get emptyAccountTitle => 'Conta em falta';

  @override
  String get emptyAccountMessage => 'Não foi possível encontrar os seus dados.';

  @override
  String accountBalanceLabel(Object amount) {
    return 'Saldo $amount €';
  }

  @override
  String get driverProfileTitle => 'Perfil de motorista';

  @override
  String driverProfileStatus(Object status) {
    return 'Estado: $status';
  }

  @override
  String driverProfileVehicle(Object id) {
    return 'Veículo $id';
  }

  @override
  String get driverStatusBusy => 'Ocupado';

  @override
  String get loadingDashboardTitle => 'A carregar painel';

  @override
  String get loadingDashboardMessage => 'A obter os indicadores.';

  @override
  String get errorDashboardTitle => 'Painel indisponível';

  @override
  String get errorDashboardMessage =>
      'Não foi possível carregar os indicadores.';

  @override
  String get emptyDashboardTitle => 'Sem atividade';

  @override
  String get emptyDashboardMessage =>
      'Os indicadores surgirão quando houver viagens.';

  @override
  String dashboardRidesTodayLabel(Object count) {
    return 'Viagens hoje: $count';
  }

  @override
  String dashboardActiveDriversLabel(Object count) {
    return 'Motoristas ativos: $count';
  }

  @override
  String dashboardRevenueLabel(Object amount) {
    return 'Receita hoje: $amount €';
  }

  @override
  String get loadingUsersTitle => 'A carregar utilizadores';

  @override
  String get loadingUsersMessage => 'A obter a lista de utilizadores.';

  @override
  String get errorUsersTitle => 'Utilizadores indisponíveis';

  @override
  String get errorUsersMessage => 'Não foi possível carregar os utilizadores.';

  @override
  String get emptyUsersTitle => 'Sem utilizadores';

  @override
  String get emptyUsersMessage => 'Não existem utilizadores para mostrar.';

  @override
  String get adminUserDetailsTitle => 'Detalhes do utilizador';

  @override
  String adminUserBalanceLabel(Object amount) {
    return 'Saldo $amount';
  }

  @override
  String adminUserDebtLimitLabel(Object amount) {
    return 'Limite de dívida $amount';
  }

  @override
  String adminUserAvailabilityLabel(Object status) {
    return 'Disponibilidade $status';
  }

  @override
  String get adminUserAvailabilityOnline => 'Online';

  @override
  String get adminUserAvailabilityOffline => 'Offline';

  @override
  String get adminUserAvailabilityBusy => 'Ocupado';

  @override
  String get adminUserAvailabilityUnknown => 'Indisponível';

  @override
  String get adminAdjustBalanceTitle => 'Ajustar saldo';

  @override
  String get adminAdjustBalanceSubtitle =>
      'Aplique um ajuste positivo ou negativo com uma justificação.';

  @override
  String get adminBalanceDeltaLabel => 'Montante do ajuste';

  @override
  String get adminBalanceDeltaHint => 'ex.: -5,00';

  @override
  String get adminBalanceDeltaHelper =>
      'Use valores negativos para reduzir o saldo.';

  @override
  String get adminBalanceReasonLabel => 'Motivo';

  @override
  String get adminBalanceReasonHint => 'ex.: Correção manual';

  @override
  String get adminBalanceApplyCta => 'Aplicar ajuste';

  @override
  String get adminBalanceUpdateSuccessMessage => 'Saldo atualizado.';

  @override
  String get adminBalanceUpdateFailedMessage =>
      'Não foi possível atualizar o saldo.';

  @override
  String get adminBalanceDeltaInvalidMessage => 'Introduza um valor válido.';

  @override
  String get adminBalanceReasonRequiredMessage => 'O motivo é obrigatório.';

  @override
  String get roleClientLabel => 'Cliente';

  @override
  String get roleDriverLabel => 'Motorista';

  @override
  String get roleAdminLabel => 'Admin';

  @override
  String get loadingFleetTitle => 'A carregar frota';

  @override
  String get loadingFleetMessage => 'A obter veículos.';

  @override
  String get errorFleetTitle => 'Frota indisponível';

  @override
  String get errorFleetMessage => 'Não foi possível carregar a frota.';

  @override
  String get emptyFleetTitle => 'Sem veículos';

  @override
  String get emptyFleetMessage => 'Não existem veículos para mostrar.';

  @override
  String fleetVehicleTitle(Object plate) {
    return 'Veículo $plate';
  }

  @override
  String fleetVehicleDetails(
    Object make,
    Object model,
    Object color,
    Object capacity,
  ) {
    return '$make $model · $color · $capacity lugares';
  }

  @override
  String adminFleetAssignedDriverLabel(Object name) {
    return 'Motorista $name';
  }

  @override
  String adminFleetAvailabilityLabel(Object status) {
    return 'Disponibilidade $status';
  }

  @override
  String get adminFleetDriverUnassignedLabel => 'Sem motorista atribuído';

  @override
  String get adminFleetAssignDriverCta => 'Atribuir motorista';

  @override
  String get adminFleetAssignDriverTitle => 'Atribuir motorista';

  @override
  String get adminFleetAssignDriverSubtitle =>
      'Escolha um motorista para este veículo.';

  @override
  String get adminFleetAssignDriverLabel => 'Motorista';

  @override
  String get adminFleetAssignDriverUnassigned => 'Sem atribuição';

  @override
  String adminFleetAssignDriverOption(Object name, Object status) {
    return '$name · $status';
  }

  @override
  String get adminFleetAssignDriverConfirmCta => 'Confirmar atribuição';

  @override
  String get adminFleetAssignDriverSuccessMessage => 'Atribuição atualizada.';

  @override
  String get adminFleetAssignDriverFailedMessage =>
      'Não foi possível atualizar a atribuição.';

  @override
  String get adminFleetAssignDriverBlockedMessage =>
      'O motorista está numa viagem ativa.';

  @override
  String get loadingTariffsTitle => 'A carregar tarifas';

  @override
  String get loadingTariffsMessage => 'A obter configuração de preços.';

  @override
  String get errorTariffsTitle => 'Tarifas indisponíveis';

  @override
  String get errorTariffsMessage => 'Não foi possível carregar as tarifas.';

  @override
  String get emptyTariffsTitle => 'Sem tarifas';

  @override
  String get emptyTariffsMessage =>
      'Não existe configuração tarifária para mostrar.';

  @override
  String get adminTariffSaveSuccessMessage =>
      'Configuração tarifária atualizada.';

  @override
  String get adminTariffSaveFailedMessage =>
      'Não foi possível atualizar a configuração tarifária.';

  @override
  String get adminTariffInvalidMessage =>
      'Verifique os valores e tente novamente.';

  @override
  String get adminTariffCurrencyHint => 'ex.: 3,50';

  @override
  String get adminTariffMinutesHint => 'ex.: 5';

  @override
  String get adminTariffMultiplierHint => 'ex.: 1,25';

  @override
  String get adminTariffBaseFareFieldLabel => 'Tarifa base (€)';

  @override
  String get adminTariffPerKmFieldLabel => 'Por km (€)';

  @override
  String get adminTariffPerMinuteFieldLabel => 'Por minuto (€)';

  @override
  String get adminTariffWaitingPerMinuteFieldLabel => 'Espera por minuto (€)';

  @override
  String get adminTariffPenaltyFieldLabel => 'Penalização (€)';

  @override
  String get adminTariffMinimumFareFieldLabel => 'Tarifa mínima (€)';

  @override
  String get adminTariffCancelBeforeFieldLabel =>
      'Cancelamento antes da chegada (€)';

  @override
  String get adminTariffCancelAfterFieldLabel =>
      'Cancelamento após a chegada (€)';

  @override
  String get adminTariffNoShowThresholdFieldLabel =>
      'Limite de não comparência (minutos)';

  @override
  String get adminTariffNoShowFeeFieldLabel => 'Taxa de não comparência (€)';

  @override
  String get adminTariffSaveConfigCta => 'Guardar configuração tarifária';

  @override
  String get adminTariffHolidayMultiplierFieldLabel =>
      'Multiplicador de feriado';

  @override
  String get adminTariffTimeBandMultiplierFieldLabel =>
      'Multiplicador de faixa horária';

  @override
  String get adminTariffWeekdayMultiplierFieldLabel =>
      'Multiplicador de dia útil';

  @override
  String get adminTariffSaveMultipliersCta => 'Guardar multiplicadores';

  @override
  String get tariffConfigTitle => 'Configuração tarifária';

  @override
  String tariffBaseFareLabel(Object amount) {
    return 'Tarifa base $amount €';
  }

  @override
  String tariffPerKmLabel(Object amount) {
    return 'Por km $amount €';
  }

  @override
  String tariffPerMinuteLabel(Object amount) {
    return 'Por minuto $amount €';
  }

  @override
  String tariffWaitingPerMinuteLabel(Object amount) {
    return 'Espera por minuto $amount €';
  }

  @override
  String tariffPenaltyLabel(Object amount) {
    return 'Penalização $amount €';
  }

  @override
  String tariffMinimumFareLabel(Object amount) {
    return 'Tarifa mínima $amount €';
  }

  @override
  String tariffNoShowThresholdLabel(Object value) {
    return 'Limite de não comparência $value';
  }

  @override
  String tariffNoShowFeeLabel(Object amount) {
    return 'Taxa de não comparência $amount €';
  }

  @override
  String get tariffMultipliersTitle => 'Multiplicadores';

  @override
  String tariffHolidayMultiplierLabel(Object multiplier) {
    return 'Feriado $multiplier×';
  }

  @override
  String tariffTimeBandMultiplierLabel(Object multiplier) {
    return 'Faixa horária $multiplier×';
  }

  @override
  String tariffWeekdayMultiplierLabel(Object multiplier) {
    return 'Dia útil $multiplier×';
  }

  @override
  String tariffPeakMultiplierLabel(Object multiplier) {
    return 'Pico $multiplier×';
  }

  @override
  String tariffNightMultiplierLabel(Object multiplier) {
    return 'Noite $multiplier×';
  }

  @override
  String get loadingReportsTitle => 'A carregar relatórios';

  @override
  String get loadingReportsMessage => 'A obter relatórios de viagens.';

  @override
  String get errorReportsTitle => 'Relatórios indisponíveis';

  @override
  String get errorReportsMessage => 'Não foi possível carregar relatórios.';

  @override
  String get emptyReportsTitle => 'Sem relatórios';

  @override
  String get emptyReportsMessage =>
      'Não existem viagens no período selecionado.';

  @override
  String get adminReportsFiltersTitle => 'Filtros';

  @override
  String get adminReportsDateRangeLabel => 'Período';

  @override
  String adminReportsDateRangeValue(Object start, Object end) {
    return '$start - $end';
  }

  @override
  String get adminReportsDateRangeCta => 'Alterar';

  @override
  String get adminReportsDateRangePickerTitle => 'Selecionar período';

  @override
  String get adminReportsGroupingLabel => 'Agrupar por';

  @override
  String get adminReportsGroupingClient => 'Cliente';

  @override
  String get adminReportsGroupingDriver => 'Motorista';

  @override
  String get adminReportsGroupingVehicle => 'Veículo';

  @override
  String get adminReportsSummaryTitle => 'Resumo';

  @override
  String get adminReportsMetricTripsLabel => 'Viagens';

  @override
  String get adminReportsMetricDurationLabel => 'Tempo total';

  @override
  String get adminReportsMetricDistanceLabel => 'Distância';

  @override
  String get adminReportsMetricCostLabel => 'Custos';

  @override
  String get adminReportsMetricDebtLabel => 'Dívida';

  @override
  String get adminReportsExportCta => 'Exportar CSV';

  @override
  String get adminReportsExportCopiedMessage =>
      'CSV copiado para a área de transferência.';

  @override
  String get adminReportsTableTitle => 'Detalhe';

  @override
  String adminReportsRowMetrics(
    Object trips,
    Object duration,
    Object distance,
    Object cost,
    Object debt,
  ) {
    return 'Viagens $trips • Tempo $duration • Distância $distance • Custos $cost • Dívida $debt';
  }

  @override
  String get adminReportsUnassignedDriverLabel => 'Motorista não atribuído';

  @override
  String get adminReportsUnassignedVehicleLabel => 'Veículo não atribuído';

  @override
  String get adminReportsUnknownClientLabel => 'Cliente desconhecido';

  @override
  String get adminReportsUnknownDriverLabel => 'Motorista desconhecido';

  @override
  String get adminReportsUnknownVehicleLabel => 'Veículo desconhecido';

  @override
  String get adminReportsCsvSummaryLabel => 'Resumo';

  @override
  String reportTripTitle(Object id) {
    return 'Viagem $id';
  }

  @override
  String reportTripDate(Object date) {
    return 'Pedido em $date';
  }

  @override
  String reportTripFare(Object amount) {
    return 'Tarifa $amount €';
  }

  @override
  String get loadingAuditTitle => 'A carregar auditoria';

  @override
  String get loadingAuditMessage => 'A obter atividade recente.';

  @override
  String get errorAuditTitle => 'Auditoria indisponível';

  @override
  String get errorAuditMessage => 'Não foi possível carregar a auditoria.';

  @override
  String get emptyAuditTitle => 'Sem registos';

  @override
  String get emptyAuditMessage => 'Ainda não existem ações registadas.';

  @override
  String get adminAuditFiltersTitle => 'Filtros';

  @override
  String get adminAuditDateRangeLabel => 'Período';

  @override
  String adminAuditDateRangeValue(Object start, Object end) {
    return '$start - $end';
  }

  @override
  String get adminAuditDateRangeCta => 'Alterar';

  @override
  String get adminAuditDateRangePickerTitle => 'Selecionar período';

  @override
  String get adminAuditActionLabel => 'Ação';

  @override
  String get adminAuditActionAll => 'Todas as ações';

  @override
  String get adminAuditActionBalance => 'Ajustes de saldo';

  @override
  String get adminAuditActionTariff => 'Alterações de tarifa';

  @override
  String get adminAuditBalanceAdjustmentTitle => 'Ajuste de saldo';

  @override
  String adminAuditBalanceAdjustmentDetail(Object amount, Object reason) {
    return 'Montante $amount • Motivo $reason';
  }

  @override
  String get adminAuditTariffUpdateTitle => 'Atualização de tarifa';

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
      'Multiplicadores de tarifa atualizados';

  @override
  String adminAuditTariffMultiplierUpdateDetail(
    Object holiday,
    Object timeBand,
    Object weekday,
  ) {
    return 'Feriado $holiday× • Faixa horária $timeBand× • Dias úteis $weekday×';
  }

  @override
  String auditEntryTitle(Object action) {
    return 'Ação $action';
  }

  @override
  String auditEntryMeta(Object actor, Object target) {
    return 'Autor $actor · Alvo $target';
  }

  @override
  String auditEntryTimestamp(Object date, Object time) {
    return '$date às $time';
  }

  @override
  String accountDebtLimitLabel(Object amount) {
    return 'Limite de dívida $amount €';
  }

  @override
  String get accountSuspendedLabel => 'Conta suspensa';

  @override
  String get accountRoleSectionTitle => 'Função';

  @override
  String accountRoleSectionSubtitle(Object role) {
    return 'Função atual: $role';
  }

  @override
  String get accountRoleSwitchCta => 'Mudar função';

  @override
  String get accountRoleSwitchTitle => 'Mudar função';

  @override
  String get accountRoleSwitchMessage =>
      'Escolha a experiência que pretende abrir.';

  @override
  String get accountClientSectionTitle => 'Detalhes do cliente';

  @override
  String get accountDriverMissingMessage =>
      'Os detalhes do motorista ainda não estão disponíveis.';

  @override
  String get accountAdminSectionTitle => 'Visão geral de administração';

  @override
  String get accountAdminSectionMessage =>
      'Faça a gestão da frota, utilizadores e relatórios na área de administração.';

  @override
  String get tripTimelineTitle => 'Linha temporal da viagem';

  @override
  String get tripTimelineOverviewTitle => 'Resumo da viagem';

  @override
  String get tripDateFieldLabel => 'Data';

  @override
  String get tripTimeFieldLabel => 'Hora';

  @override
  String get tripRouteLabel => 'Percurso';

  @override
  String get tripMapTitle => 'Mapa do percurso';

  @override
  String get reservationSelectPickupCta => 'Selecionar recolha';

  @override
  String get reservationSelectDestinationCta => 'Selecionar destino';

  @override
  String get reservationLocationPlaceholder => 'Selecionar localização';

  @override
  String get editPickupAction => 'Editar recolha';

  @override
  String get editDestinationAction => 'Editar destino';

  @override
  String get editAction => 'Editar';

  @override
  String get editReservationTitle => 'Editar reserva';

  @override
  String get updateReservationSubmitCta => 'Guardar alterações';

  @override
  String get editReservationCta => 'Editar reserva';

  @override
  String get updateReservationErrorTitle =>
      'Não foi possível atualizar a reserva';

  @override
  String get offlineModeTitle => 'Modo offline';

  @override
  String get offlineSearchCachedMessage =>
      'Mostrando localizações pesquisadas recentemente. Ligue-se para procurar novas localizações.';

  @override
  String get offlineEstimatesMessage =>
      'As estimativas não estão disponíveis offline. Ligue-se para ver preços.';

  @override
  String get offlineRecoveryTitle => 'Sincronização em progresso';

  @override
  String get offlineRecoveryMessage =>
      'Sincronizando dados da sua localização...';

  @override
  String get useCurrentLocationLabel => 'Usar localização atual';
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
  String get clientHomeFavoriteLocationsTitle => 'Favoritos';

  @override
  String get clientHomeFavoriteLocationsEmptyMessage =>
      'Ainda não existem favoritos.';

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
  String get clientHomeUpdatingLocationLabel => 'A atualizar localização…';

  @override
  String get clientHomeLocatingPickupLabel => 'A localizar…';

  @override
  String get pickupLocationStatusLocating => 'A localizar…';

  @override
  String get pickupLocationStatusFailed =>
      'Não foi possível obter a localização. Pesquise ou arraste o mapa.';

  @override
  String get clientHomeStartTypingMessage =>
      'Comece a escrever para ver sugestões.';

  @override
  String get clientHomeSearchDestinationCta => 'Pesquisar destino';

  @override
  String get clientHomeRecenterAction => 'Centrar mapa';

  @override
  String get clientHomeSelectedLocationLabel => 'Local selecionado';

  @override
  String get clientHomePinnedLocationLabel => 'Local fixado';

  @override
  String get clientHomePlanRideTitle => 'Planear a viagem';

  @override
  String dashboardGreeting(Object name) {
    return 'Boa tarde, $name';
  }

  @override
  String get dashboardGuestName => 'Convidado';

  @override
  String get dashboardSubtitle => 'Pronto quando estiver.';

  @override
  String get dashboardWhereToPlaceholder => 'Para onde?';

  @override
  String get dashboardQuickActionsTitle => 'Ações rápidas';

  @override
  String get dashboardQuickHomeTitle => 'Casa';

  @override
  String get dashboardQuickHomeSubtitle => 'Rua da Liberdade 210';

  @override
  String get dashboardQuickWorkTitle => 'Trabalho';

  @override
  String get dashboardQuickWorkSubtitle => 'Avenida do Comércio 45';

  @override
  String get dashboardQuickSavedTitle => 'Locais guardados';

  @override
  String get dashboardQuickSavedSubtitle => 'A sua lista de favoritos';

  @override
  String get dashboardQuickRecentTitle => 'Recente';

  @override
  String get dashboardQuickRecentSubtitle => 'Último local visitado';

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
  String get pickupInputHint => 'Localização atual';

  @override
  String get destinationPromptPlaceholder => 'Para onde?';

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
  String get locationEnableHintMessage =>
      'Ative a localização para recolha mais rápida.';

  @override
  String get locationEnableHintAction => 'Ativar';

  @override
  String get searchOfflineMessage =>
      'Sem ligação — escolha entre recentes ou favoritos.';

  @override
  String get searchNoResultsTitle => 'Sem resultados.';

  @override
  String get searchNoResultsHint => 'Experimente uma morada mais específica.';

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
  String get tripWaitingLabel => 'Tempo de espera';

  @override
  String get tripDurationLabel => 'Duração da viagem';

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
  String get tripStatusAtDestination => 'Chegou ao destino';

  @override
  String get tripStatusExtensionWindow => 'Janela de extensão (1 min)';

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
  String get confirmDestinationCta => 'Continuar';

  @override
  String get confirmRequestCta => 'Confirmar pedido';

  @override
  String get cancelRequestCta => 'Cancelar pedido';

  @override
  String get cancelRequestConfirmTitle => 'Cancelar pedido?';

  @override
  String get cancelRequestConfirmMessage =>
      'O cancelamento remove o pedido imediatamente.';

  @override
  String cancelRequestPolicyWindowMessage(Object duration) {
    return 'Cancelamento gratuito durante $duration.';
  }

  @override
  String get cancelRequestPolicyUnavailableMessage =>
      'Não foi possível obter a política de cancelamento de momento.';

  @override
  String get cancelRequestKeepCta => 'Manter pedido';

  @override
  String get cancelRequestConfirmCta => 'Confirmar cancelamento';

  @override
  String get cancelTripTitle => 'Cancelar viagem?';

  @override
  String get cancelTripMessage =>
      'O cancelamento termina a viagem imediatamente.';

  @override
  String get cancelTripKeepCta => 'Manter viagem';

  @override
  String get cancelTripConfirmCta => 'Confirmar cancelamento';

  @override
  String cancelTripBeforeArrivalFeeMessage(Object amount) {
    return 'Taxa de cancelamento antes da chegada: $amount';
  }

  @override
  String cancelTripAfterArrivalFeeMessage(Object amount) {
    return 'Taxa de cancelamento após a chegada: $amount';
  }

  @override
  String get cancelTripNoFeeMessage => 'Sem taxa de cancelamento.';

  @override
  String get cancelTripFeeUnavailableMessage =>
      'Não foi possível calcular a taxa de cancelamento.';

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
  String get clearDestinationLabel => 'Limpar destino';

  @override
  String get estimatedFareTitle => 'Estimativa da viagem';

  @override
  String get selectPickupTitle => 'Confirmar recolha';

  @override
  String get selectPickupDescription =>
      'Desloque o mapa até ao ponto de recolha e confirme.';

  @override
  String get selectDestinationTitle => 'Para onde?';

  @override
  String get confirmDestinationTitle => 'Confirmar destino';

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
  String get tripInTripTitle => 'Viagem em curso';

  @override
  String get tripInTripEtaLabel => 'ETA até ao destino';

  @override
  String get tripInTripDistanceLabel => 'Distância restante';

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
  String get driverNameLabel => 'Motorista';

  @override
  String get vehicleInfoLabel => 'Veículo';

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
  String get tripIdTitle => 'ID da viagem';

  @override
  String get tripReceiptTitle => 'Recibo da viagem';

  @override
  String get tripReceiptBreakdownTitle => 'Detalhe da tarifa';

  @override
  String get totalFareLabel => 'Valor total';

  @override
  String get fareMultiplierLabel => 'Multiplicador da tarifa';

  @override
  String get doneCta => 'Concluir';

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
  String get tripPreviewRouteDetailsTitle => 'Detalhes do percurso';

  @override
  String get tripPreviewFareBreakdownTitle => 'Detalhe da tarifa';

  @override
  String get tripPreviewDisclaimerTitle => 'Aviso';

  @override
  String get tripPreviewEstimatedFareLabel => 'Tarifa estimada';

  @override
  String get tripPreviewEstimatedEtaLabel => 'ETA para recolha';

  @override
  String get tripPreviewDriversAvailableLabel => 'Motoristas disponíveis';

  @override
  String get tripPreviewAvailabilityLabel => 'Disponibilidade';

  @override
  String get tripPreviewAvailabilityHigh => 'Alta disponibilidade';

  @override
  String get tripPreviewAvailabilityLimited => 'Disponibilidade limitada';

  @override
  String get tripPreviewAvailabilityNone => 'Sem disponibilidade';

  @override
  String get tripPreviewCancellationSectionTitle => 'Cancelamento';

  @override
  String get tripPreviewCancellationPolicyLabel => 'Política de cancelamento';

  @override
  String tripPreviewCancellationPolicySummary(Object minutes) {
    return 'Cancelamento gratuito até $minutes minutos';
  }

  @override
  String get tripPreviewCancellationPolicyDetails =>
      'Após a janela de cancelamento gratuito, aplicam-se taxas de cancelamento padrão.';

  @override
  String get tripPreviewMockDataDisclaimer =>
      'As estimativas são calculadas com base nos dados atuais e podem variar após a confirmação do pedido.';

  @override
  String get tripPreviewLearnMoreCta => 'Saber mais';

  @override
  String get tripPreviewCalculatingMessage => 'A calcular…';

  @override
  String get tripPreviewEstimateFailedTitle => 'Estimativas indisponíveis';

  @override
  String get tripPreviewEstimateFailedMessage =>
      'Não foi possível calcular estimativas agora.';

  @override
  String get estimatingMessage => 'Calculando estimativa...';

  @override
  String get unavailableMessage => 'Indisponível';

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

  @override
  String get routePreviewTitle => 'Pré-visualização do trajeto';

  @override
  String get routePreviewMessage => 'A mostrar um resumo simples do trajeto.';

  @override
  String get expandAction => 'Expandir';

  @override
  String get collapseAction => 'Recolher';

  @override
  String clientDriversAvailableCount(Object count) {
    return '$count motoristas próximos';
  }

  @override
  String driverIncomingTripsCount(Object count) {
    return '$count pedidos pendentes';
  }

  @override
  String get routeAdminHomeTitle => 'Início da administração';

  @override
  String get clientTabHome => 'Início';

  @override
  String get clientTabReservations => 'Reservas';

  @override
  String get clientTabTrips => 'Viagens';

  @override
  String get clientTabAccount => 'Conta';

  @override
  String get driverTabAvailability => 'Disponibilidade';

  @override
  String get driverTabTrips => 'Pedidos';

  @override
  String get driverTabHistory => 'Viagens';

  @override
  String get driverTabAccount => 'Conta';

  @override
  String get adminTabDashboard => 'Painel';

  @override
  String get adminTabUsers => 'Utilizadores';

  @override
  String get adminTabFleet => 'Frota';

  @override
  String get adminTabTariffs => 'Tarifas';

  @override
  String get adminTabReports => 'Relatórios';

  @override
  String get adminTabAudit => 'Auditoria';

  @override
  String get retryAction => 'Tentar novamente';

  @override
  String get ctaRequestRide => 'Confirmar e pedir';

  @override
  String get ctaGoOnline => 'Ficar online';

  @override
  String get ctaGoOffline => 'Ficar offline';

  @override
  String get ctaAcceptTrip => 'Aceitar viagem';

  @override
  String get ctaDeclineTrip => 'Recusar';

  @override
  String get ctaSignOut => 'Terminar sessão';

  @override
  String get loadingMapTitle => 'A carregar mapa';

  @override
  String get loadingMapMessage => 'A preparar o mapa.';

  @override
  String get errorMapTitle => 'Mapa indisponível';

  @override
  String get emptyDriversTitle => 'Sem motoristas disponíveis';

  @override
  String get emptyDriversMessage =>
      'Não existem motoristas próximos de momento.';

  @override
  String get clientRideReadyTitle => 'Pronto para pedir';

  @override
  String get clientRideReadyMessage =>
      'Defina recolha e destino para continuar.';

  @override
  String get clientRequestingRideTitle => 'A pedir viagem';

  @override
  String get clientRequestingRideMessage => 'A procurar um motorista próximo.';

  @override
  String get clientRequestSubmittingTitle => 'A pedir…';

  @override
  String get clientRequestSubmittingMessage => 'A enviar o seu pedido.';

  @override
  String get clientSearchingDriverTitle => 'À procura de motorista…';

  @override
  String get clientSearchingDriverMessage =>
      'A procurar disponibilidade próxima.';

  @override
  String get clientDriverAssignedTitle => 'Motorista atribuído';

  @override
  String get clientDriverAssignedMessage =>
      'O motorista está a rever o pedido.';

  @override
  String get clientDriverAcceptedTitle => 'Motorista confirmado';

  @override
  String get clientDriverAcceptedMessage => 'O motorista aceitou a viagem.';

  @override
  String get clientDriverOnTheWayStatus => 'Motorista a caminho';

  @override
  String get clientDriverArrivedStatus => 'Motorista chegou à recolha';

  @override
  String get clientNotAttendedTitle => 'Motorista indisponível';

  @override
  String get clientNotAttendedMessage =>
      'O motorista não conseguiu aceitar. Tente novamente.';

  @override
  String get clientNoShowTitle => 'Não comparência registada';

  @override
  String get clientNoShowMessage => 'O motorista marcou uma não comparência.';

  @override
  String clientNoShowFeeMessage(Object fee) {
    return 'O motorista marcou uma não comparência. Taxa aplicada: $fee €.';
  }

  @override
  String get clientRequestFailedTitle => 'Pedido falhou';

  @override
  String get clientRequestFailedMessage =>
      'Não foi possível pedir a viagem agora.';

  @override
  String get clientBackToHomeCta => 'Voltar ao início';

  @override
  String get clientRequestAgainCta => 'Pedir novamente';

  @override
  String get clientCloseCta => 'Fechar';

  @override
  String get recoveryRequiredTitle => 'Não foi possível recuperar a sua viagem';

  @override
  String get recoveryRequiredMessage => 'Tente novamente ou volte ao início.';

  @override
  String get clientCancelTripCta => 'Cancelar viagem';

  @override
  String get clientCancelTripConfirmTitle => 'Cancelar viagem?';

  @override
  String get clientCancelTripConfirmMessage =>
      'O cancelamento termina a viagem imediatamente.';

  @override
  String get clientCancelTripConfirmCta => 'Confirmar cancelamento';

  @override
  String get clientCancelTripFeeHint =>
      'Poderá ser aplicada uma taxa de cancelamento dependendo do estado atual.';

  @override
  String get clientCancelTripFailedMessage =>
      'Não foi possível cancelar a viagem.';

  @override
  String get clientCancelTripNoFeeMessage => 'Cancelamento sem custos.';

  @override
  String clientCancelTripFeeMessage(Object amount) {
    return 'Taxa de cancelamento aplicada: $amount €.';
  }

  @override
  String get clientCancelTripResetCta => 'Pedir nova viagem';

  @override
  String get clientTripCancelledTitle => 'Viagem cancelada';

  @override
  String get clientTripCancelledMessage => 'A viagem foi cancelada.';

  @override
  String get clientTripCancelledByDriverTitle => 'Motorista cancelou';

  @override
  String get clientTripCancelledByDriverMessage =>
      'O motorista cancelou a viagem.';

  @override
  String get keepTripCta => 'Manter viagem';

  @override
  String get driverCancelTripCta => 'Cancelar viagem';

  @override
  String get driverCancelTripTitle => 'Cancelar viagem';

  @override
  String get driverCancelTripSubtitle => 'Selecione um motivo para registo.';

  @override
  String get driverCancelTripReasonLabel => 'Motivo';

  @override
  String get driverCancelTripNoteLabel => 'Nota adicional (opcional)';

  @override
  String get driverCancelTripNoteHint => 'Escreva um detalhe, se necessário.';

  @override
  String get driverCancelTripConfirmCta => 'Confirmar cancelamento';

  @override
  String get driverCancelTripFailedMessage =>
      'Não foi possível cancelar a viagem.';

  @override
  String get driverNoShowFailedMessage =>
      'Não foi possível marcar a não comparência.';

  @override
  String get driverCancelReasonVehicleIssue => 'Problema no veículo';

  @override
  String get driverCancelReasonUnsafeConditions => 'Condições inseguras';

  @override
  String get driverCancelReasonDelayedTooLong => 'Atraso demasiado longo';

  @override
  String get driverCancelReasonOther => 'Outro motivo';

  @override
  String get requestExtraTimeCta => 'Pedir tempo extra';

  @override
  String get extensionAcceptCta => 'Aceitar tempo extra';

  @override
  String get extensionDeclineCta => 'Recusar tempo extra';

  @override
  String get extensionRequestPendingMessage => 'Pedido de tempo extra enviado.';

  @override
  String get extensionRequestAcceptedMessage => 'Tempo extra aprovado.';

  @override
  String get extensionRequestDeclinedMessage => 'Tempo extra recusado.';

  @override
  String get extensionRequestExpiredMessage =>
      'Janela de tempo extra terminou.';

  @override
  String get clientDebtLimitTitle => 'Não foi possível pedir a viagem';

  @override
  String get clientDebtLimitMessage =>
      'O seu saldo atingiu o limite de dívida. Recarregue para pedir uma nova viagem.';

  @override
  String get driverDetailsLoadingMessage =>
      'A carregar os detalhes do motorista.';

  @override
  String get driverDetailsFailedMessage =>
      'Não foi possível carregar os detalhes do motorista.';

  @override
  String get loadingAvailabilityTitle => 'A verificar disponibilidade';

  @override
  String get loadingAvailabilityMessage => 'A obter o seu estado atual.';

  @override
  String get errorAvailabilityTitle => 'Disponibilidade indisponível';

  @override
  String get emptyDriverProfileTitle => 'Perfil em falta';

  @override
  String get emptyDriverProfileMessage =>
      'Não foi possível carregar o seu perfil de motorista.';

  @override
  String get driverAvailabilityTitle => 'Disponibilidade';

  @override
  String get driverAvailabilityOnlineMessage =>
      'Está visível para clientes e pode receber viagens.';

  @override
  String get driverAvailabilityOfflineMessage =>
      'Está offline e não receberá viagens.';

  @override
  String get loadingTripsTitle => 'A carregar viagens';

  @override
  String get loadingTripsMessage => 'A obter atualizações das viagens.';

  @override
  String get errorTripsTitle => 'Viagens indisponíveis';

  @override
  String get errorTripsMessage => 'Não foi possível carregar as viagens.';

  @override
  String get emptyIncomingTripsTitle => 'Sem pedidos';

  @override
  String get emptyIncomingTripsMessage =>
      'Mantenha-se online para receber novos pedidos.';

  @override
  String get driverIncomingTripsTitle => 'Pedidos recebidos';

  @override
  String get driverTripRequestTitle => 'Novo pedido de viagem';

  @override
  String driverTripRequestRoute(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  ) {
    return 'Recolha $pickupLat, $pickupLng → Destino $dropoffLat, $dropoffLng';
  }

  @override
  String get driverNavigateToPickupTitle => 'Navegar para a recolha';

  @override
  String get driverMarkEnRouteCta => 'A caminho da recolha';

  @override
  String get driverMarkArrivedCta => 'Cheguei à recolha';

  @override
  String get driverMarkNoShowCta => 'Marcar não comparência';

  @override
  String get driverStartTripCta => 'Iniciar viagem';

  @override
  String get driverArriveDestinationCta => 'Chegar ao destino';

  @override
  String get driverStartExtensionWindowCta => 'Iniciar janela de extensão';

  @override
  String get driverFinalizeTripCta => 'Finalizar viagem';

  @override
  String get loadingReservationsTitle => 'A carregar reservas';

  @override
  String get loadingReservationsMessage => 'A obter as suas reservas.';

  @override
  String get errorReservationsTitle => 'Reservas indisponíveis';

  @override
  String get errorReservationsMessage =>
      'Não foi possível carregar as reservas.';

  @override
  String get emptyReservationsTitle => 'Sem reservas';

  @override
  String get emptyReservationsMessage => 'Não existem reservas futuras.';

  @override
  String get createReservationCta => 'Criar reserva';

  @override
  String get createReservationTitle => 'Nova reserva';

  @override
  String get createReservationSubmitCta => 'Confirmar reserva';

  @override
  String get createReservationErrorTitle => 'Não foi possível criar a reserva';

  @override
  String get reservationDateLabel => 'Data da reserva';

  @override
  String get reservationDatePlaceholder => 'Selecione uma data.';

  @override
  String get reservationDateRequiredError => 'Selecione uma data.';

  @override
  String get reservationTimeLabel => 'Hora da reserva';

  @override
  String get reservationTimePlaceholder => 'Selecione uma hora.';

  @override
  String get reservationTimeRequiredError => 'Selecione uma hora.';

  @override
  String get selectDateCta => 'Escolher data';

  @override
  String get selectTimeCta => 'Escolher hora';

  @override
  String get reservationPickupSectionTitle => 'Local de recolha';

  @override
  String get reservationPickupLatitudeLabel => 'Latitude da recolha';

  @override
  String get reservationPickupLongitudeLabel => 'Longitude da recolha';

  @override
  String get reservationDestinationSectionTitle => 'Destino';

  @override
  String get reservationDestinationLatitudeLabel => 'Latitude do destino';

  @override
  String get reservationDestinationLongitudeLabel => 'Longitude do destino';

  @override
  String get reservationPastTimeError =>
      'A hora selecionada já passou. Escolha outro horário.';

  @override
  String get reservationDriverUnavailableError =>
      'Não há motoristas disponíveis para esse horário.';

  @override
  String get reservationVehicleUnavailableError =>
      'Não há veículos disponíveis para esse horário.';

  @override
  String get reservationCoordinateInvalidError =>
      'Introduza uma coordenada válida.';

  @override
  String get genericErrorMessage =>
      'Ocorreu um erro inesperado. Tente novamente.';

  @override
  String get reservationStatusScheduled => 'Estado: agendada';

  @override
  String get reservationStatusDispatched => 'Estado: em despacho';

  @override
  String get reservationStatusCompleted => 'Estado: concluída';

  @override
  String get reservationStatusFailed => 'Estado: não atendida';

  @override
  String get reservationFailedMessage =>
      'Não foi possível atribuir um motorista a tempo.';

  @override
  String reservationScheduledLabel(Object date, Object time) {
    return 'Agendada para $date às $time';
  }

  @override
  String reservationRouteLabel(
    Object pickupLat,
    Object pickupLng,
    Object dropoffLat,
    Object dropoffLng,
  ) {
    return 'Recolha $pickupLat, $pickupLng → Destino $dropoffLat, $dropoffLng';
  }

  @override
  String get emptyTripsTitle => 'Sem viagens';

  @override
  String get emptyTripsMessage =>
      'O histórico de viagens será apresentado aqui.';

  @override
  String get tripStatusAssigned => 'Motorista atribuído';

  @override
  String get tripStatusArriving => 'A caminho';

  @override
  String get tripStatusCancelledClient => 'Cancelada pelo cliente';

  @override
  String get tripStatusCancelledDriver => 'Cancelada pelo motorista';

  @override
  String get tripStatusNoShow => 'Cliente ausente';

  @override
  String get tripStatusFinalized => 'Finalizada';

  @override
  String get tripStatusCharged => 'Cobrança concluída';

  @override
  String get tripStatusDeclined => 'Recusada';

  @override
  String tripDateLabel(Object date) {
    return 'Data $date';
  }

  @override
  String get accountTitle => 'Conta';

  @override
  String get loadingAccountTitle => 'A carregar conta';

  @override
  String get loadingAccountMessage => 'A obter o seu perfil.';

  @override
  String get errorAccountTitle => 'Conta indisponível';

  @override
  String get errorAccountMessage => 'Não foi possível carregar a conta.';

  @override
  String get emptyAccountTitle => 'Conta em falta';

  @override
  String get emptyAccountMessage => 'Não foi possível encontrar os seus dados.';

  @override
  String accountBalanceLabel(Object amount) {
    return 'Saldo $amount €';
  }

  @override
  String get driverProfileTitle => 'Perfil de motorista';

  @override
  String driverProfileStatus(Object status) {
    return 'Estado: $status';
  }

  @override
  String driverProfileVehicle(Object id) {
    return 'Veículo $id';
  }

  @override
  String get driverStatusBusy => 'Ocupado';

  @override
  String get loadingDashboardTitle => 'A carregar painel';

  @override
  String get loadingDashboardMessage => 'A obter os indicadores.';

  @override
  String get errorDashboardTitle => 'Painel indisponível';

  @override
  String get errorDashboardMessage =>
      'Não foi possível carregar os indicadores.';

  @override
  String get emptyDashboardTitle => 'Sem atividade';

  @override
  String get emptyDashboardMessage =>
      'Os indicadores surgirão quando houver viagens.';

  @override
  String dashboardRidesTodayLabel(Object count) {
    return 'Viagens hoje: $count';
  }

  @override
  String dashboardActiveDriversLabel(Object count) {
    return 'Motoristas ativos: $count';
  }

  @override
  String dashboardRevenueLabel(Object amount) {
    return 'Receita hoje: $amount €';
  }

  @override
  String get loadingUsersTitle => 'A carregar utilizadores';

  @override
  String get loadingUsersMessage => 'A obter a lista de utilizadores.';

  @override
  String get errorUsersTitle => 'Utilizadores indisponíveis';

  @override
  String get errorUsersMessage => 'Não foi possível carregar os utilizadores.';

  @override
  String get emptyUsersTitle => 'Sem utilizadores';

  @override
  String get emptyUsersMessage => 'Não existem utilizadores para mostrar.';

  @override
  String get adminUserDetailsTitle => 'Detalhes do utilizador';

  @override
  String adminUserBalanceLabel(Object amount) {
    return 'Saldo $amount';
  }

  @override
  String adminUserDebtLimitLabel(Object amount) {
    return 'Limite de dívida $amount';
  }

  @override
  String adminUserAvailabilityLabel(Object status) {
    return 'Disponibilidade $status';
  }

  @override
  String get adminUserAvailabilityOnline => 'Online';

  @override
  String get adminUserAvailabilityOffline => 'Offline';

  @override
  String get adminUserAvailabilityBusy => 'Ocupado';

  @override
  String get adminUserAvailabilityUnknown => 'Indisponível';

  @override
  String get adminAdjustBalanceTitle => 'Ajustar saldo';

  @override
  String get adminAdjustBalanceSubtitle =>
      'Aplique um ajuste positivo ou negativo com uma justificação.';

  @override
  String get adminBalanceDeltaLabel => 'Montante do ajuste';

  @override
  String get adminBalanceDeltaHint => 'ex.: -5,00';

  @override
  String get adminBalanceDeltaHelper =>
      'Use valores negativos para reduzir o saldo.';

  @override
  String get adminBalanceReasonLabel => 'Motivo';

  @override
  String get adminBalanceReasonHint => 'ex.: Correção manual';

  @override
  String get adminBalanceApplyCta => 'Aplicar ajuste';

  @override
  String get adminBalanceUpdateSuccessMessage => 'Saldo atualizado.';

  @override
  String get adminBalanceUpdateFailedMessage =>
      'Não foi possível atualizar o saldo.';

  @override
  String get adminBalanceDeltaInvalidMessage => 'Introduza um valor válido.';

  @override
  String get adminBalanceReasonRequiredMessage => 'O motivo é obrigatório.';

  @override
  String get roleClientLabel => 'Cliente';

  @override
  String get roleDriverLabel => 'Motorista';

  @override
  String get roleAdminLabel => 'Admin';

  @override
  String get loadingFleetTitle => 'A carregar frota';

  @override
  String get loadingFleetMessage => 'A obter veículos.';

  @override
  String get errorFleetTitle => 'Frota indisponível';

  @override
  String get errorFleetMessage => 'Não foi possível carregar a frota.';

  @override
  String get emptyFleetTitle => 'Sem veículos';

  @override
  String get emptyFleetMessage => 'Não existem veículos para mostrar.';

  @override
  String fleetVehicleTitle(Object plate) {
    return 'Veículo $plate';
  }

  @override
  String fleetVehicleDetails(
    Object make,
    Object model,
    Object color,
    Object capacity,
  ) {
    return '$make $model · $color · $capacity lugares';
  }

  @override
  String adminFleetAssignedDriverLabel(Object name) {
    return 'Motorista $name';
  }

  @override
  String adminFleetAvailabilityLabel(Object status) {
    return 'Disponibilidade $status';
  }

  @override
  String get adminFleetDriverUnassignedLabel => 'Sem motorista atribuído';

  @override
  String get adminFleetAssignDriverCta => 'Atribuir motorista';

  @override
  String get adminFleetAssignDriverTitle => 'Atribuir motorista';

  @override
  String get adminFleetAssignDriverSubtitle =>
      'Escolha um motorista para este veículo.';

  @override
  String get adminFleetAssignDriverLabel => 'Motorista';

  @override
  String get adminFleetAssignDriverUnassigned => 'Sem atribuição';

  @override
  String adminFleetAssignDriverOption(Object name, Object status) {
    return '$name · $status';
  }

  @override
  String get adminFleetAssignDriverConfirmCta => 'Confirmar atribuição';

  @override
  String get adminFleetAssignDriverSuccessMessage => 'Atribuição atualizada.';

  @override
  String get adminFleetAssignDriverFailedMessage =>
      'Não foi possível atualizar a atribuição.';

  @override
  String get adminFleetAssignDriverBlockedMessage =>
      'O motorista está numa viagem ativa.';

  @override
  String get loadingTariffsTitle => 'A carregar tarifas';

  @override
  String get loadingTariffsMessage => 'A obter configuração de preços.';

  @override
  String get errorTariffsTitle => 'Tarifas indisponíveis';

  @override
  String get errorTariffsMessage => 'Não foi possível carregar as tarifas.';

  @override
  String get emptyTariffsTitle => 'Sem tarifas';

  @override
  String get emptyTariffsMessage =>
      'Não existe configuração tarifária para mostrar.';

  @override
  String get adminTariffSaveSuccessMessage =>
      'Configuração tarifária atualizada.';

  @override
  String get adminTariffSaveFailedMessage =>
      'Não foi possível atualizar a configuração tarifária.';

  @override
  String get adminTariffInvalidMessage =>
      'Verifique os valores e tente novamente.';

  @override
  String get adminTariffCurrencyHint => 'ex.: 3,50';

  @override
  String get adminTariffMinutesHint => 'ex.: 5';

  @override
  String get adminTariffMultiplierHint => 'ex.: 1,25';

  @override
  String get adminTariffBaseFareFieldLabel => 'Tarifa base (€)';

  @override
  String get adminTariffPerKmFieldLabel => 'Por km (€)';

  @override
  String get adminTariffPerMinuteFieldLabel => 'Por minuto (€)';

  @override
  String get adminTariffWaitingPerMinuteFieldLabel => 'Espera por minuto (€)';

  @override
  String get adminTariffPenaltyFieldLabel => 'Penalização (€)';

  @override
  String get adminTariffMinimumFareFieldLabel => 'Tarifa mínima (€)';

  @override
  String get adminTariffCancelBeforeFieldLabel =>
      'Cancelamento antes da chegada (€)';

  @override
  String get adminTariffCancelAfterFieldLabel =>
      'Cancelamento após a chegada (€)';

  @override
  String get adminTariffNoShowThresholdFieldLabel =>
      'Limite de não comparência (minutos)';

  @override
  String get adminTariffNoShowFeeFieldLabel => 'Taxa de não comparência (€)';

  @override
  String get adminTariffSaveConfigCta => 'Guardar configuração tarifária';

  @override
  String get adminTariffHolidayMultiplierFieldLabel =>
      'Multiplicador de feriado';

  @override
  String get adminTariffTimeBandMultiplierFieldLabel =>
      'Multiplicador de faixa horária';

  @override
  String get adminTariffWeekdayMultiplierFieldLabel =>
      'Multiplicador de dia útil';

  @override
  String get adminTariffSaveMultipliersCta => 'Guardar multiplicadores';

  @override
  String get tariffConfigTitle => 'Configuração tarifária';

  @override
  String tariffBaseFareLabel(Object amount) {
    return 'Tarifa base $amount €';
  }

  @override
  String tariffPerKmLabel(Object amount) {
    return 'Por km $amount €';
  }

  @override
  String tariffPerMinuteLabel(Object amount) {
    return 'Por minuto $amount €';
  }

  @override
  String tariffWaitingPerMinuteLabel(Object amount) {
    return 'Espera por minuto $amount €';
  }

  @override
  String tariffPenaltyLabel(Object amount) {
    return 'Penalização $amount €';
  }

  @override
  String tariffMinimumFareLabel(Object amount) {
    return 'Tarifa mínima $amount €';
  }

  @override
  String tariffNoShowThresholdLabel(Object value) {
    return 'Limite de não comparência $value';
  }

  @override
  String tariffNoShowFeeLabel(Object amount) {
    return 'Taxa de não comparência $amount €';
  }

  @override
  String get tariffMultipliersTitle => 'Multiplicadores';

  @override
  String tariffHolidayMultiplierLabel(Object multiplier) {
    return 'Feriado $multiplier×';
  }

  @override
  String tariffTimeBandMultiplierLabel(Object multiplier) {
    return 'Faixa horária $multiplier×';
  }

  @override
  String tariffWeekdayMultiplierLabel(Object multiplier) {
    return 'Dia útil $multiplier×';
  }

  @override
  String tariffPeakMultiplierLabel(Object multiplier) {
    return 'Pico $multiplier×';
  }

  @override
  String tariffNightMultiplierLabel(Object multiplier) {
    return 'Noite $multiplier×';
  }

  @override
  String get loadingReportsTitle => 'A carregar relatórios';

  @override
  String get loadingReportsMessage => 'A obter relatórios de viagens.';

  @override
  String get errorReportsTitle => 'Relatórios indisponíveis';

  @override
  String get errorReportsMessage => 'Não foi possível carregar relatórios.';

  @override
  String get emptyReportsTitle => 'Sem relatórios';

  @override
  String get emptyReportsMessage =>
      'Não existem viagens no período selecionado.';

  @override
  String get adminReportsFiltersTitle => 'Filtros';

  @override
  String get adminReportsDateRangeLabel => 'Período';

  @override
  String adminReportsDateRangeValue(Object start, Object end) {
    return '$start - $end';
  }

  @override
  String get adminReportsDateRangeCta => 'Alterar';

  @override
  String get adminReportsDateRangePickerTitle => 'Selecionar período';

  @override
  String get adminReportsGroupingLabel => 'Agrupar por';

  @override
  String get adminReportsGroupingClient => 'Cliente';

  @override
  String get adminReportsGroupingDriver => 'Motorista';

  @override
  String get adminReportsGroupingVehicle => 'Veículo';

  @override
  String get adminReportsSummaryTitle => 'Resumo';

  @override
  String get adminReportsMetricTripsLabel => 'Viagens';

  @override
  String get adminReportsMetricDurationLabel => 'Tempo total';

  @override
  String get adminReportsMetricDistanceLabel => 'Distância';

  @override
  String get adminReportsMetricCostLabel => 'Custos';

  @override
  String get adminReportsMetricDebtLabel => 'Dívida';

  @override
  String get adminReportsExportCta => 'Exportar CSV';

  @override
  String get adminReportsExportCopiedMessage =>
      'CSV copiado para a área de transferência.';

  @override
  String get adminReportsTableTitle => 'Detalhe';

  @override
  String adminReportsRowMetrics(
    Object trips,
    Object duration,
    Object distance,
    Object cost,
    Object debt,
  ) {
    return 'Viagens $trips • Tempo $duration • Distância $distance • Custos $cost • Dívida $debt';
  }

  @override
  String get adminReportsUnassignedDriverLabel => 'Motorista não atribuído';

  @override
  String get adminReportsUnassignedVehicleLabel => 'Veículo não atribuído';

  @override
  String get adminReportsUnknownClientLabel => 'Cliente desconhecido';

  @override
  String get adminReportsUnknownDriverLabel => 'Motorista desconhecido';

  @override
  String get adminReportsUnknownVehicleLabel => 'Veículo desconhecido';

  @override
  String get adminReportsCsvSummaryLabel => 'Resumo';

  @override
  String reportTripTitle(Object id) {
    return 'Viagem $id';
  }

  @override
  String reportTripDate(Object date) {
    return 'Pedido em $date';
  }

  @override
  String reportTripFare(Object amount) {
    return 'Tarifa $amount €';
  }

  @override
  String get loadingAuditTitle => 'A carregar auditoria';

  @override
  String get loadingAuditMessage => 'A obter atividade recente.';

  @override
  String get errorAuditTitle => 'Auditoria indisponível';

  @override
  String get errorAuditMessage => 'Não foi possível carregar a auditoria.';

  @override
  String get emptyAuditTitle => 'Sem registos';

  @override
  String get emptyAuditMessage => 'Ainda não existem ações registadas.';

  @override
  String get adminAuditFiltersTitle => 'Filtros';

  @override
  String get adminAuditDateRangeLabel => 'Período';

  @override
  String adminAuditDateRangeValue(Object start, Object end) {
    return '$start - $end';
  }

  @override
  String get adminAuditDateRangeCta => 'Alterar';

  @override
  String get adminAuditDateRangePickerTitle => 'Selecionar período';

  @override
  String get adminAuditActionLabel => 'Ação';

  @override
  String get adminAuditActionAll => 'Todas as ações';

  @override
  String get adminAuditActionBalance => 'Ajustes de saldo';

  @override
  String get adminAuditActionTariff => 'Alterações de tarifa';

  @override
  String get adminAuditBalanceAdjustmentTitle => 'Ajuste de saldo';

  @override
  String adminAuditBalanceAdjustmentDetail(Object amount, Object reason) {
    return 'Montante $amount • Motivo $reason';
  }

  @override
  String get adminAuditTariffUpdateTitle => 'Atualização de tarifa';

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
      'Multiplicadores de tarifa atualizados';

  @override
  String adminAuditTariffMultiplierUpdateDetail(
    Object holiday,
    Object timeBand,
    Object weekday,
  ) {
    return 'Feriado $holiday× • Faixa horária $timeBand× • Dias úteis $weekday×';
  }

  @override
  String auditEntryTitle(Object action) {
    return 'Ação $action';
  }

  @override
  String auditEntryMeta(Object actor, Object target) {
    return 'Autor $actor · Alvo $target';
  }

  @override
  String auditEntryTimestamp(Object date, Object time) {
    return '$date às $time';
  }

  @override
  String accountDebtLimitLabel(Object amount) {
    return 'Limite de dívida $amount €';
  }

  @override
  String get accountSuspendedLabel => 'Conta suspensa';

  @override
  String get accountRoleSectionTitle => 'Função';

  @override
  String accountRoleSectionSubtitle(Object role) {
    return 'Função atual: $role';
  }

  @override
  String get accountRoleSwitchCta => 'Mudar função';

  @override
  String get accountRoleSwitchTitle => 'Mudar função';

  @override
  String get accountRoleSwitchMessage =>
      'Escolha a experiência que pretende abrir.';

  @override
  String get accountClientSectionTitle => 'Detalhes do cliente';

  @override
  String get accountDriverMissingMessage =>
      'Os detalhes do motorista ainda não estão disponíveis.';

  @override
  String get accountAdminSectionTitle => 'Visão geral de administração';

  @override
  String get accountAdminSectionMessage =>
      'Faça a gestão da frota, utilizadores e relatórios na área de administração.';

  @override
  String get tripTimelineTitle => 'Linha temporal da viagem';

  @override
  String get tripTimelineOverviewTitle => 'Resumo da viagem';

  @override
  String get tripDateFieldLabel => 'Data';

  @override
  String get tripTimeFieldLabel => 'Hora';

  @override
  String get tripRouteLabel => 'Percurso';

  @override
  String get tripMapTitle => 'Mapa do percurso';

  @override
  String get reservationSelectPickupCta => 'Selecionar recolha';

  @override
  String get reservationSelectDestinationCta => 'Selecionar destino';

  @override
  String get reservationLocationPlaceholder => 'Selecionar localização';

  @override
  String get editPickupAction => 'Editar recolha';

  @override
  String get editDestinationAction => 'Editar destino';

  @override
  String get editAction => 'Editar';

  @override
  String get editReservationTitle => 'Editar reserva';

  @override
  String get updateReservationSubmitCta => 'Guardar alterações';

  @override
  String get editReservationCta => 'Editar reserva';

  @override
  String get updateReservationErrorTitle =>
      'Não foi possível atualizar a reserva';

  @override
  String get offlineModeTitle => 'Modo offline';

  @override
  String get offlineSearchCachedMessage =>
      'Mostrando localizações pesquisadas recentemente. Ligue-se para procurar novas localizações.';

  @override
  String get offlineEstimatesMessage =>
      'As estimativas não estão disponíveis offline. Ligue-se para ver preços.';

  @override
  String get offlineRecoveryTitle => 'Sincronização em progresso';

  @override
  String get offlineRecoveryMessage =>
      'Sincronizando dados da sua localização...';

  @override
  String get useCurrentLocationLabel => 'Usar localização atual';
}
