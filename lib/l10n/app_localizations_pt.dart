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
  String get appShellTitle => 'Local Transport';

  @override
  String get appShellSubtitle =>
      'O seu centro de mobilidade, simples e previsível.';

  @override
  String get appShellPrimaryAction => 'Abrir resumo';

  @override
  String get appShellSecondaryText =>
      'Sempre que precisar, use o resumo para seguir a próxima viagem.';

  @override
  String get welcomeSheetTitle => 'Bem-vindo à Local Transport';

  @override
  String get welcomeSheetDescription =>
      'Planeie viagens com confiança e acompanhe tudo num só lugar.';

  @override
  String get welcomeSheetPrimaryAction => 'Continuar';

  @override
  String get authLoadingMessage => 'A preparar a sua área...';

  @override
  String get authErrorTitle => 'Não foi possível continuar.';

  @override
  String get authErrorDescription =>
      'Verifique a ligação e tente novamente para carregar o perfil.';

  @override
  String get authErrorRetry => 'Tentar novamente';

  @override
  String get profileMissingTitle => 'Perfil em falta';

  @override
  String get profileMissingDescription =>
      'Não encontrámos o seu perfil. Sem ele não é possível continuar.';

  @override
  String get profileMissingStepOne =>
      'Confirme com o suporte que o seu perfil foi criado.';

  @override
  String get profileMissingStepTwo =>
      'Se acabou de criar a conta, aguarde alguns minutos e volte a tentar.';

  @override
  String get profileMissingStepThree =>
      'Se o problema persistir, termine sessão e entre novamente.';

  @override
  String get profileMissingPrimaryAction => 'Terminar sessão';

  @override
  String get profileMissingSecondaryAction => 'Tentar novamente';

  @override
  String get clientHomeTitle => 'Área do cliente';

  @override
  String get clientHomeHeadline => 'Bem-vindo de volta.';

  @override
  String get clientHomeBody =>
      'Aqui encontrará a sua viagem atual, o saldo e os atalhos principais.';

  @override
  String clientDashboardGreeting(Object clientName) {
    return 'Olá, $clientName.';
  }

  @override
  String get clientDashboardGreetingFallbackName => 'cliente';

  @override
  String get clientDashboardBalanceLabel => 'Saldo atual';

  @override
  String get clientDashboardBalanceLoading => 'A carregar saldo...';

  @override
  String get clientDashboardBalanceEmpty => 'Sem saldo registado.';

  @override
  String get clientDashboardBalanceError =>
      'Não foi possível carregar o saldo.';

  @override
  String get clientDashboardBalanceRetry => 'Tentar novamente';

  @override
  String get clientDashboardPrimaryCta => 'Para onde?';

  @override
  String get clientDashboardTripsCta => 'Minhas viagens';

  @override
  String get clientDashboardScheduleTitle => 'Reservar viagem';

  @override
  String get clientDashboardDebtWarningTitle => 'Limite de dívida atingido';

  @override
  String get clientDashboardDebtWarningDescription =>
      'Regularize o saldo para pedir uma nova viagem.';

  @override
  String get clientDashboardCurrentTripTitle => 'Viagem atual';

  @override
  String get clientDashboardCurrentTripEmpty => 'Sem viagem em curso.';

  @override
  String get clientDashboardCurrentTripPickupLabel => 'Recolha';

  @override
  String get clientDashboardCurrentTripDestinationLabel => 'Destino';

  @override
  String get clientDashboardCurrentTripStatusRequested => 'Pedido criado';

  @override
  String get clientDashboardCurrentTripStatusDriverAssigned =>
      'Motorista atribuído';

  @override
  String get clientDashboardCurrentTripStatusDriverAccepted =>
      'Motorista aceitou';

  @override
  String get clientDashboardCurrentTripStatusDriverDeclined =>
      'Motorista recusou';

  @override
  String get clientDashboardCurrentTripStatusDriverEnRoute =>
      'Motorista a caminho';

  @override
  String get clientDashboardCurrentTripStatusDriverArrived =>
      'Motorista chegou';

  @override
  String get clientDashboardCurrentTripStatusInTrip => 'Viagem em curso';

  @override
  String get clientDashboardCurrentTripStatusArrivedDestination =>
      'Chegaste ao destino';

  @override
  String get clientDashboardCurrentTripStatusExtensionWindow =>
      'Janela de extensão ativa';

  @override
  String get clientDashboardCurrentTripStatusCancelledByClient =>
      'Cancelado pelo cliente';

  @override
  String get clientDashboardCurrentTripStatusCancelledByDriver =>
      'Cancelado pelo motorista';

  @override
  String get clientDashboardCurrentTripStatusNoShow => 'Cliente não compareceu';

  @override
  String get clientDashboardCurrentTripStatusCompleted => 'Viagem concluída';

  @override
  String get clientDashboardCurrentTripStatusChargeApplied =>
      'Cobrança aplicada';

  @override
  String get clientDashboardCurrentTripStatusNoDriversAvailable =>
      'Sem motoristas disponíveis';

  @override
  String get clientTripsTitle => 'Viagens';

  @override
  String get clientTripsFiltersTitle => 'Filtros';

  @override
  String get clientTripsFilterAll => 'Todas';

  @override
  String get clientTripsFilterUpcoming => 'Próximas';

  @override
  String get clientTripsFilterCurrent => 'Em curso';

  @override
  String get clientTripsFilterCompleted => 'Concluídas';

  @override
  String get clientTripsFilterDateRange => 'Selecionar datas';

  @override
  String get clientTripsFilterClearDates => 'Limpar';

  @override
  String get clientTripsSectionUpcoming => 'Próximas';

  @override
  String get clientTripsSectionCurrent => 'Em curso';

  @override
  String get clientTripsSectionCompleted => 'Concluídas';

  @override
  String get clientTripsFinalCostLabel => 'Custo final';

  @override
  String get clientTripsDateUnknown => 'Data indisponível';

  @override
  String get clientTripsEmptyTitle => 'Ainda não existem viagens';

  @override
  String get clientTripsEmptyBody =>
      'Assim que existirem viagens, verá aqui o histórico.';

  @override
  String get clientTripsPickupLabel => 'Recolha';

  @override
  String get clientTripsDestinationLabel => 'Destino';

  @override
  String get clientTripPickupTitle => 'Local de recolha';

  @override
  String get clientTripPickupBackToMapTooltip => 'Voltar ao mapa';

  @override
  String get clientTripPickupEditManuallyTooltip =>
      'Editar recolha manualmente';

  @override
  String get clientTripPickupPreparingTitle => 'A preparar a recolha';

  @override
  String get clientTripPickupPreparingMessage =>
      'A obter a sua localização atual para sugerir um ponto.';

  @override
  String get clientTripPickupRetry => 'Tentar novamente';

  @override
  String get clientTripPickupSearchLabel => 'Onde é a recolha?';

  @override
  String get clientTripLocationSearchHint => 'Escreve a morada ou local';

  @override
  String get clientTripPickupEmptyMessage => 'Introduz a recolha para começar.';

  @override
  String get clientTripLocationPermissionDenied =>
      'Permissão de localização negada.';

  @override
  String get clientTripPickupConfirmLabel => 'Confirmar recolha';

  @override
  String get clientTripPickupCurrentLocationLabel => 'A sua posição atual';

  @override
  String get clientTripDestinationTitle => 'Destino';

  @override
  String get clientTripDestinationSearchLabel => 'Para onde vamos?';

  @override
  String get clientTripRecentDestinationsTitle => 'Sugestões de destino';

  @override
  String get clientTripDestinationEmptyMessage =>
      'Introduz um destino para começar.';

  @override
  String get clientTripDestinationConfirmLabel => 'Confirmar destino';

  @override
  String get clientTripTransportTitle => 'Tipo de transporte';

  @override
  String get clientTripTransportSelectionTitle =>
      'Escolhe o tipo de transporte';

  @override
  String get clientTripTransportSelectionDescription =>
      'O preço será ajustado com base no tipo selecionado.';

  @override
  String get clientTripTransportContinue => 'Continuar';

  @override
  String get clientTripPreviewTitle => 'Pré-visualização da viagem';

  @override
  String get clientTripPreviewSummaryTitle => 'Resumo da viagem';

  @override
  String get clientTripPreviewCalculating => 'A calcular';

  @override
  String get clientTripPreviewPriceLabel => 'Preço estimado total';

  @override
  String get clientTripPreviewTransportTypeLabel => 'Tipo de transporte';

  @override
  String get clientTripPreviewDistanceLabel => 'Distância estimada';

  @override
  String get clientTripPreviewEtaLabel => 'Duração estimada';

  @override
  String get clientTripPreviewTransportTypeUnset => 'Tipo por definir';

  @override
  String get clientTripPreviewPickupUnset => 'Recolha por definir';

  @override
  String get clientTripPreviewDestinationUnset => 'Destino por definir';

  @override
  String get clientTripPreviewEstimationContext =>
      'Estimativa baseada na rota sugerida.';

  @override
  String get clientTripPreviewRequestTimeLabel => 'Horário do pedido';

  @override
  String get clientTripPreviewRecalculate => 'Recalcular';

  @override
  String get clientTripPreviewConfirm => 'Confirmar pedido de viagem';

  @override
  String get clientTripPreviewMapLoading => 'A carregar rota…';

  @override
  String get clientTripPreviewMapMissingData =>
      'Confirma a recolha e o destino para ver o mapa.';

  @override
  String get clientTripPreviewMapNoKey =>
      'Mapa indisponível sem chave Google Maps.';

  @override
  String get clientTripPreviewMultiplierFallback => 'Ajuste dinâmico';

  @override
  String get clientTripPreviewMultiplierHoliday => 'Feriado';

  @override
  String get clientTripPreviewMultiplierTimeRange => 'Faixa horária';

  @override
  String clientTripPreviewMultiplierBadge(Object reason, Object multiplier) {
    return 'Preço ajustado por $reason (×$multiplier)';
  }

  @override
  String get clientTripPreviewPriceDetailsToggle => 'Ver detalhe do preço';

  @override
  String get clientTripPreviewPriceBase => 'Tarifa base do tipo selecionado';

  @override
  String get clientTripPreviewPriceSubtotal => 'Subtotal';

  @override
  String clientTripPreviewPriceMultiplierAdjustment(
    Object reason,
    Object multiplier,
  ) {
    return 'Ajuste ao preço por $reason (×$multiplier)';
  }

  @override
  String get clientTripPreviewPriceTotal => 'Total estimado';

  @override
  String get clientTripPreviewPriceWaitingHint =>
      'Espera: 0 min (não incluído na estimativa).';

  @override
  String get clientTripPreviewPricePenaltiesHint =>
      'Penalizações: 0 (aplicadas só em casos específicos).';

  @override
  String get clientTripPreviewPriceFooterDisclaimer =>
      'O preço final pode variar consoante trânsito, percurso e tempo de espera.';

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
    return 'Hoje, $time';
  }

  @override
  String clientTripPreviewRequestTimeDate(Object time) {
    return '$time';
  }

  @override
  String clientTripPreviewUpdatedAgo(int minutes) {
    return 'Atualizado há $minutes min';
  }

  @override
  String clientTripPreviewPriceDistanceWithKm(Object distanceKm) {
    return 'Distância ($distanceKm km)';
  }

  @override
  String clientTripPreviewPriceDistanceFormula(
    Object distanceKm,
    Object perKm,
  ) {
    return 'Distância ($distanceKm km × $perKm/km)';
  }

  @override
  String get clientTripDetailTitle => 'Detalhe da viagem';

  @override
  String get clientTripDetailMissingTitle => 'Viagem indisponível';

  @override
  String get clientTripDetailMissingBody =>
      'Não foi possível encontrar esta viagem.';

  @override
  String get clientTripDetailError => 'Não foi possível carregar a viagem.';

  @override
  String get clientTripDetailMapTitle => 'Mapa da viagem';

  @override
  String get clientTripDetailMapUnavailable =>
      'Mapa indisponível sem chave Google Maps.';

  @override
  String get clientTripDetailMapLoading => 'A carregar rota…';

  @override
  String get clientTripDetailMapEmpty => 'Rota indisponível para esta viagem.';

  @override
  String get clientTripDetailMapError => 'Não foi possível carregar o mapa.';

  @override
  String get clientTripDetailTimelineTitle => 'Linha temporal';

  @override
  String get clientTripDetailTimelineLoading => 'A carregar eventos…';

  @override
  String get clientTripDetailTimelineEmpty => 'Sem eventos registados.';

  @override
  String get clientTripDetailTimelineError =>
      'Não foi possível carregar a linha temporal.';

  @override
  String get clientTripDetailReceiptTitle => 'Recibo';

  @override
  String get clientTripDetailReceiptNoMetering =>
      'Detalhes de medição indisponíveis.';

  @override
  String get clientTripDetailReceiptBase => 'Base';

  @override
  String get clientTripDetailReceiptDistance => 'Distância';

  @override
  String get clientTripDetailReceiptTime => 'Tempo';

  @override
  String get clientTripDetailReceiptWaiting => 'Espera';

  @override
  String get clientTripDetailReceiptPenalties => 'Penalizações';

  @override
  String get clientTripDetailReceiptSurcharge => 'Sobretaxa manual';

  @override
  String get clientTripDetailReceiptMultiplier => 'Ajuste dinâmico';

  @override
  String get clientTripDetailReceiptSubtotal => 'Subtotal';

  @override
  String get clientTripDetailReceiptDiscount => 'Desconto';

  @override
  String get clientTripDetailReceiptTotal => 'Total';

  @override
  String get clientTripDetailReceiptExportAction => 'Exportar PDF';

  @override
  String get clientTripDetailReceiptExportError =>
      'Não foi possível exportar o recibo.';

  @override
  String get clientTripDetailReceiptReferenceLabel => 'Referência da viagem';

  @override
  String get clientTripDetailChargedTitle => 'Cobrança';

  @override
  String get clientTripDetailChargedAmountLabel => 'Total cobrado';

  @override
  String get clientTripDetailBalanceUpdatedLabel => 'Saldo após cobrança';

  @override
  String get clientTripDetailBalanceLoading => 'A calcular saldo…';

  @override
  String get clientTripDetailBalanceUnavailable => 'Saldo indisponível';

  @override
  String get clientTripDriverInfoTitle => 'Informações do motorista';

  @override
  String get clientTripDriverInfoUnavailable => 'Indisponível';

  @override
  String clientTripDriverName(Object name) {
    return 'Motorista: $name';
  }

  @override
  String clientTripDriverVehicle(Object vehicle) {
    return 'Viatura: $vehicle';
  }

  @override
  String clientTripDriverPlate(Object plate) {
    return 'Matrícula: $plate';
  }

  @override
  String clientTripDriverPhone(Object phone) {
    return 'Contacto: $phone';
  }

  @override
  String get clientTripCurrentDriverInfoAction => 'Ver detalhes do motorista';

  @override
  String get clientTripRatingTitle => 'Avaliar viagem';

  @override
  String get clientTripRatingDescription =>
      'Como foi a tua experiência com o motorista?';

  @override
  String get clientTripRatingFeedbackLabel => 'Comentário (opcional)';

  @override
  String get clientTripRatingFeedbackHint =>
      'Partilha o que correu bem ou o que podemos melhorar.';

  @override
  String get clientTripRatingSubmit => 'Enviar avaliação';

  @override
  String get clientTripRatingSubmitting => 'A enviar avaliação...';

  @override
  String get clientTripRatingSuccess => 'Avaliação enviada. Obrigado!';

  @override
  String get clientTripRatingMissing =>
      'Seleciona uma classificação antes de enviar.';

  @override
  String get clientTripRatingInvalid =>
      'A avaliação deve ter entre 1 e 5 estrelas.';

  @override
  String get clientTripRatingClientMissing =>
      'Não foi possível associar o cliente à avaliação.';

  @override
  String get clientTripRatingError =>
      'Não foi possível enviar a avaliação. Tenta novamente.';

  @override
  String get clientTripRatingSummaryTitle => 'Avaliação enviada';

  @override
  String get adminDriverRatingsTitle => 'Avaliações do motorista';

  @override
  String adminDriverRatingsSubtitle(Object driverName) {
    return 'Resumo para $driverName';
  }

  @override
  String get adminDriverRatingsLoading => 'A carregar avaliações...';

  @override
  String get adminDriverRatingsError =>
      'Não foi possível carregar as avaliações.';

  @override
  String get adminDriverRatingsEmpty => 'Sem avaliações registadas.';

  @override
  String adminDriverRatingsAverage(Object average) {
    return 'Média: $average ★';
  }

  @override
  String adminDriverRatingsCount(Object count) {
    return '$count avaliações';
  }

  @override
  String get adminDriverRatingsDateUnavailable => 'Data indisponível';

  @override
  String adminDriverRatingsClient(Object clientName) {
    return 'Cliente: $clientName';
  }

  @override
  String get adminDriverRatingsClientUnknown => 'Cliente indisponível';

  @override
  String get adminDriverRatingsTripDetailUnavailable =>
      'Detalhe indisponível para esta avaliação.';

  @override
  String get adminDriverRatingsAction => 'Ver avaliações';

  @override
  String get tripPaymentPendingTitle => 'Pagamento pendente';

  @override
  String get tripPaymentPendingMessage =>
      'Estamos a processar o pagamento. Assim que estiver concluído, o recibo estará disponível.';

  @override
  String get tripPaymentFailedTitle => 'Pagamento falhou';

  @override
  String get tripPaymentFailedMessage =>
      'Não foi possível concluir o pagamento desta viagem. Tente novamente ou contacte o apoio.';

  @override
  String get tripPaymentRetryAction => 'Tentar novamente';

  @override
  String get tripPaymentRetryFailed =>
      'Não foi possível reenviar o pagamento. Tente novamente.';

  @override
  String get tripRequestTitle => 'Pedido de viagem';

  @override
  String get tripRequestLoading => 'A criar pedido de viagem...';

  @override
  String get tripRequestPendingDriver => 'A procurar o seu motorista...';

  @override
  String get tripRequestWaitingTitle => 'Atribuição do motorista';

  @override
  String get tripRequestDriverAssigned =>
      'Motorista atribuído. A aguardar confirmação.';

  @override
  String get tripRequestDriverDeclined =>
      'O motorista recusou o pedido. A procurar outro motorista...';

  @override
  String get tripRequestNoDriversAvailable =>
      'Pedido recusado — sem motoristas disponíveis.';

  @override
  String get tripRequestWaitingUpdate => 'A atualizar estado do pedido...';

  @override
  String get tripRequestWaitingDriverInfoTitle =>
      'Motorista atribuído (pendente)';

  @override
  String get tripRequestWaitingDriverNameLabel => 'Motorista:';

  @override
  String get tripRequestWaitingVehicleLabel => 'Viatura:';

  @override
  String get tripRequestWaitingDriverPhoneLabel => 'Contacto:';

  @override
  String get tripRequestCancelSearch => 'Cancelar pedido';

  @override
  String get tripRequestCancelHint =>
      'Pode cancelar sem custos enquanto o pedido não for aceite.';

  @override
  String get tripRequestCancelTitle => 'Cancelar pedido de viagem?';

  @override
  String get tripRequestCancelDescription =>
      'Vamos parar a procura de motorista e regressar à pré-visualização.';

  @override
  String get tripRequestCancelKeep => 'Manter pedido';

  @override
  String get tripRequestCancelConfirm => 'Cancelar';

  @override
  String get tripRequestCancelError =>
      'Não foi possível cancelar o pedido. Tenta novamente.';

  @override
  String get tripRequestSuccess =>
      'A ligar ao condutor. Já podes acompanhar a viagem.';

  @override
  String get tripRequestError =>
      'Não foi possível criar o pedido. Tenta novamente.';

  @override
  String get tripRequestMissingData =>
      'Confirma os detalhes da viagem para continuar.';

  @override
  String get tripRequestInsufficientFunds =>
      'Saldo insuficiente para pedir esta viagem.';

  @override
  String tripRequestLimitExceededDetailed(
    Object balanceBefore,
    Object debitAmount,
    Object creditLimit,
    Object balanceAfter,
  ) {
    return 'Saldo insuficiente para concluir o pedido. Saldo atual: $balanceBefore. Estimativa: $debitAmount. Limite de crédito: $creditLimit. Saldo após débito: $balanceAfter.';
  }

  @override
  String get tripRequestFailureDialogTitle => 'Não foi possível pedir a viagem';

  @override
  String tripRequestFailureDialogBody(Object reason) {
    return '$reason\n\nSe precisar de ajuda, contacte o suporte.';
  }

  @override
  String tripRequestFailureDialogBodyWithPhone(Object reason, Object phone) {
    return '$reason\n\nSe precisar de ajuda, contacte o suporte em $phone.';
  }

  @override
  String get tripRequestNoDrivers =>
      'Não há motoristas disponíveis neste momento.';

  @override
  String get tripRequestRetry => 'Tentar novamente';

  @override
  String get tripRequestTrackTrip => 'Acompanhar viagem';

  @override
  String get driverHomeTitle => 'Área do motorista';

  @override
  String get driverHomeHeadline => 'Pronto para começar?';

  @override
  String get driverHomeBody =>
      'Consulte as próximas rotas e o estado das recolhas.';

  @override
  String get driverHomeGoToDashboard => 'Ir para o painel';

  @override
  String get driverHomeGoToActiveTrip => 'Voltar à viagem ativa';

  @override
  String get driverAvailabilityTitle => 'Disponibilidade';

  @override
  String get driverAvailabilityAvailable => 'Disponível';

  @override
  String get driverAvailabilityOffline => 'Offline';

  @override
  String get driverAvailabilityActiveHint =>
      'A localização será partilhada com a central.';

  @override
  String get driverAvailabilityInactiveHint =>
      'Ative para receber novas viagens.';

  @override
  String get driverAvailabilityUpdating => 'A atualizar disponibilidade...';

  @override
  String get driverAvailabilityMissingDriverId =>
      'Inicie sessão para ativar a disponibilidade.';

  @override
  String get driverAvailabilityLoadError =>
      'Não foi possível carregar o estado do motorista.';

  @override
  String get driverAvailabilityUpdateError =>
      'Não foi possível atualizar a disponibilidade.';

  @override
  String get driverAvailabilityLocationError =>
      'Não foi possível iniciar a partilha de localização.';

  @override
  String get driverNoActiveTripTitle => 'Sem viagem ativa';

  @override
  String get driverNoActiveTripBody =>
      'Assim que existir uma viagem atribuída, aparecerá aqui.';

  @override
  String get driverIncomingRequestTitle => 'Pedido de recolha';

  @override
  String get driverIncomingRequestPickupLabel => 'Local de recolha';

  @override
  String get driverIncomingRequestDestinationLabel => 'Destino';

  @override
  String get driverIncomingRequestRouteLabel => 'Estimativa de rota';

  @override
  String get driverIncomingRequestRouteLoading => 'A calcular estimativa...';

  @override
  String driverIncomingRequestRouteEstimate(Object distance, Object duration) {
    return '$distance km · $duration min';
  }

  @override
  String get driverIncomingRequestAccept => 'Aceitar';

  @override
  String get driverIncomingRequestDecline => 'Recusar';

  @override
  String get driverIncomingRequestUpdating => 'A atualizar pedido...';

  @override
  String get driverIncomingRequestMissingDriverId =>
      'Inicie sessão para ver pedidos.';

  @override
  String get driverIncomingRequestLoadError =>
      'Não foi possível carregar pedidos atribuídos.';

  @override
  String get driverIncomingRequestRouteError =>
      'Não foi possível calcular a estimativa.';

  @override
  String get driverIncomingRequestActionError =>
      'Não foi possível atualizar o pedido.';

  @override
  String get driverIncomingRequestExpired => 'Este pedido já expirou.';

  @override
  String get driverActiveTripPickupLabel => 'Local de recolha';

  @override
  String get driverActiveTripRouteLabel => 'Rota até à recolha';

  @override
  String get driverActiveTripRouteToDestinationLabel => 'Rota até ao destino';

  @override
  String get driverActiveTripRouteLoading => 'A calcular rota...';

  @override
  String driverActiveTripRouteEstimate(Object distance, Object duration) {
    return '$distance km · $duration min';
  }

  @override
  String get driverActiveTripMarkArrived => 'Marcar chegada';

  @override
  String get driverActiveTripActions => 'Ações';

  @override
  String get driverActiveTripOpenNavigation => 'Abrir navegação';

  @override
  String get driverActiveTripOpeningNavigation => 'A abrir navegação...';

  @override
  String get driverActiveTripStartTrip => 'Iniciar viagem';

  @override
  String get driverActiveTripCancelButton => 'Cancelar viagem';

  @override
  String get driverActiveTripCancelTitle => 'Cancelar viagem';

  @override
  String get driverActiveTripCancelHint =>
      'Indica o motivo do cancelamento para registo.';

  @override
  String get driverActiveTripCancelReasonLabel => 'Motivo';

  @override
  String get driverActiveTripCancelReasonError =>
      'Indica o motivo para continuar.';

  @override
  String get driverActiveTripCancelConfirm => 'Confirmar cancelamento';

  @override
  String get driverActiveTripCancelDismiss => 'Manter viagem';

  @override
  String get driverActiveTripSurchargeAction => 'Adicionar sobretaxa';

  @override
  String get driverActiveTripSurchargeTitle => 'Adicionar sobretaxa';

  @override
  String get driverActiveTripSurchargeHint =>
      'Indica o valor e o motivo para pedir aprovação ao cliente.';

  @override
  String driverActiveTripSurchargeAmountLabel(Object currencySymbol) {
    return 'Valor ($currencySymbol)';
  }

  @override
  String get driverActiveTripSurchargeReasonLabel => 'Motivo';

  @override
  String get driverActiveTripSurchargeAmountError =>
      'Introduz um valor válido.';

  @override
  String get driverActiveTripSurchargeReasonError =>
      'Indica o motivo da sobretaxa.';

  @override
  String get driverActiveTripSurchargeSubmit => 'Enviar para aprovação';

  @override
  String get driverActiveTripSurchargeDismiss => 'Cancelar';

  @override
  String get driverActiveTripSurchargeSubmitting => 'A enviar sobretaxa...';

  @override
  String get driverActiveTripArrivedDestination => 'Cheguei ao destino';

  @override
  String get driverActiveTripStepCancel => 'Voltar';

  @override
  String get driverActiveTripMarkArrivedTitle => 'Confirmar chegada à recolha';

  @override
  String get driverActiveTripMarkArrivedMessage =>
      'Confirme apenas quando estiver no local de recolha e pronto para receber o cliente.';

  @override
  String get driverActiveTripMarkArrivedConfirm => 'Confirmar chegada';

  @override
  String get driverActiveTripStartTripTitle => 'Iniciar viagem';

  @override
  String get driverActiveTripStartTripMessage =>
      'Confirme apenas quando o cliente estiver na viatura.';

  @override
  String get driverActiveTripStartTripConfirm => 'Iniciar viagem';

  @override
  String get driverActiveTripArrivedDestinationTitle =>
      'Confirmar chegada ao destino';

  @override
  String get driverActiveTripArrivedDestinationMessage =>
      'Esta ação termina a viagem e inicia a cobrança ao cliente.';

  @override
  String get driverActiveTripArrivedDestinationConfirm => 'Terminar viagem';

  @override
  String get driverActiveTripUpdating => 'A atualizar viagem...';

  @override
  String get driverActiveTripMapLoading => 'A carregar rota...';

  @override
  String get driverActiveTripMapMissingKey => 'Ative o mapa para ver a rota.';

  @override
  String get driverActiveTripCenterMap => 'Centrar mapa';

  @override
  String get driverActiveTripPickupMarker => 'Recolha';

  @override
  String get driverActiveTripDriverMarker => 'Motorista';

  @override
  String get driverActiveTripStatusEnRoute => 'A caminho da recolha';

  @override
  String get driverActiveTripStatusArrived => 'Chegou ao local de recolha';

  @override
  String get driverActiveTripStatusInTrip => 'Viagem iniciada';

  @override
  String get driverActiveTripStatusArrivedDestination => 'Chegada ao destino';

  @override
  String get driverActiveTripStatusExtensionWindow => 'Janela de extensão';

  @override
  String get driverActiveTripStatusCancelledByClient =>
      'Cancelada pelo cliente';

  @override
  String get driverActiveTripStatusCancelledByDriver =>
      'Cancelada pelo motorista';

  @override
  String get driverActiveTripStatusNoShow => 'Cliente não compareceu';

  @override
  String get driverActiveTripMissingDriverId =>
      'Inicie sessão para ver a viagem ativa.';

  @override
  String get driverActiveTripLoadError =>
      'Não foi possível carregar a viagem ativa.';

  @override
  String get driverActiveTripRouteError => 'Não foi possível calcular a rota.';

  @override
  String get driverActiveTripActionError =>
      'Não foi possível atualizar a viagem.';

  @override
  String get driverActiveTripLocationError =>
      'Não foi possível atualizar a localização.';

  @override
  String get driverExtensionRequestTitle => 'Tempo extra';

  @override
  String get driverExtensionRequestWaiting => 'A aguardar pedido do cliente.';

  @override
  String get driverExtensionRequestPending =>
      'O cliente pediu mais tempo. Pode aceitar ou recusar.';

  @override
  String get driverExtensionRequestAccepted =>
      'Tempo extra aceite. A contagem de espera continua.';

  @override
  String get driverExtensionRequestDeclined =>
      'Pedido de tempo extra recusado.';

  @override
  String get driverExtensionRequestAccept => 'Aceitar';

  @override
  String get driverExtensionRequestDecline => 'Recusar';

  @override
  String get adminHomeTitle => 'Área de administração';

  @override
  String get adminHomeHeadline => 'Visão geral da operação.';

  @override
  String get adminHomeBody =>
      'Acompanhe indicadores, equipas e alertas críticos.';

  @override
  String get adminHomeModulesTitle => 'Módulos de gestão';

  @override
  String get adminStatusMissingConfigTitle => 'Configurações críticas em falta';

  @override
  String get adminStatusMissingConfigBody =>
      'Antes de continuar, conclua as configurações essenciais para garantir a operação.';

  @override
  String get adminStatusMissingConfigCtaTariffs => 'Abrir tarifários';

  @override
  String get adminStatusMissingConfigCancellationPolicy =>
      'Política de cancelamento';

  @override
  String get adminStatusMissingConfigDefaultTariff => 'Tarifário base';

  @override
  String get adminStatusMissingConfigCurrency => 'Configuração cambial (FX)';

  @override
  String get adminStatusMissingConfigUnknown => 'Configuração por definir';

  @override
  String get adminStatusMissingConfigCtaCurrency => 'Abrir câmbio';

  @override
  String get adminStatusMissingConfigOperationalMonitoring =>
      'Configuração de monitorização operacional';

  @override
  String get adminStatusMissingConfigCtaOperationalMonitoring =>
      'Configurar monitorização operacional';

  @override
  String get adminUsersTitle => 'Utilizadores';

  @override
  String get adminUsersDescription =>
      'Gira perfis, funções e acessos da equipa.';

  @override
  String get adminUsersHeadline => 'Gestão de contas e permissões.';

  @override
  String get adminUsersPrimaryAction => 'Adicionar utilizador';

  @override
  String get adminUsersListTitle => 'Equipa';

  @override
  String get adminUsersEmptyTitle => 'Sem utilizadores ainda.';

  @override
  String get adminUsersEmptyDescription =>
      'Crie o primeiro utilizador para começar.';

  @override
  String get adminUsersLoadingMessage => 'A carregar utilizadores...';

  @override
  String get adminUsersLoadErrorTitle =>
      'Não foi possível carregar os utilizadores.';

  @override
  String get adminUsersLoadErrorAction => 'Tentar novamente';

  @override
  String get adminUsersCreateTitle => 'Novo utilizador';

  @override
  String get adminUsersEditTitle => 'Editar utilizador';

  @override
  String get adminUsersNameLabel => 'Nome';

  @override
  String get adminUsersEmailLabel => 'Email';

  @override
  String get adminUsersPhoneLabel => 'Telefone';

  @override
  String get adminUsersPasswordLabel => 'Palavra-passe temporária';

  @override
  String get adminUsersRoleLabel => 'Função';

  @override
  String get adminUsersActiveToggle => 'Conta ativa';

  @override
  String get adminUsersDriverAvailabilityToggle =>
      'Disponibilidade do motorista';

  @override
  String get adminUsersPhotoLabel => 'Fotografia do utilizador';

  @override
  String get adminUsersPhotoHelper =>
      'Adicione uma fotografia para identificar rapidamente o utilizador.';

  @override
  String get adminUsersPhotoAddAction => 'Adicionar fotografia';

  @override
  String get adminUsersPhotoChangeAction => 'Alterar fotografia';

  @override
  String get adminUsersCreateAction => 'Criar utilizador';

  @override
  String get adminUsersSaveAction => 'Guardar alterações';

  @override
  String get adminUsersMissingFieldsError => 'Preencha os campos obrigatórios.';

  @override
  String get adminUsersEmailInUseError =>
      'Este email já está associado a uma conta.';

  @override
  String get adminUsersWeakPasswordError =>
      'A palavra-passe deve ter pelo menos 6 caracteres.';

  @override
  String get adminUsersInvalidEmailError => 'O email introduzido não é válido.';

  @override
  String get adminUsersOperationNotAllowedError =>
      'Não é possível criar contas neste momento. Contacte o suporte.';

  @override
  String get adminUsersRequestFailedError =>
      'Não foi possível guardar. Tente novamente.';

  @override
  String get adminUsersCreateSuccess => 'Utilizador criado.';

  @override
  String get adminUsersUpdateSuccess => 'Utilizador atualizado.';

  @override
  String get adminUsersRoleClient => 'Cliente';

  @override
  String get adminUsersRoleDriver => 'Motorista';

  @override
  String get adminUsersRoleManager => 'Gestor';

  @override
  String get adminUsersRoleAdmin => 'Administrador';

  @override
  String get adminUsersActiveLabel => 'Ativo';

  @override
  String get adminUsersInactiveLabel => 'Inativo';

  @override
  String get adminUsersDriverAvailableLabel => 'Disponível';

  @override
  String get adminUsersDriverUnavailableLabel => 'Indisponível';

  @override
  String get adminFleetTitle => 'Frota';

  @override
  String get adminFleetDescription =>
      'Acompanhe veículos, estado e disponibilidade.';

  @override
  String get adminFleetHeadline => 'Gestão de viaturas e capacidade.';

  @override
  String get adminFleetPrimaryAction => 'Adicionar viatura';

  @override
  String get adminFleetListTitle => 'Viaturas registadas';

  @override
  String get adminFleetEmptyTitle => 'Sem viaturas registadas.';

  @override
  String get adminFleetEmptyDescription =>
      'Adicione a primeira viatura para começar.';

  @override
  String get adminFleetLoadingMessage => 'A carregar viaturas...';

  @override
  String get adminFleetLoadErrorTitle =>
      'Não foi possível carregar as viaturas.';

  @override
  String get adminFleetLoadErrorAction => 'Tentar novamente';

  @override
  String get adminFleetCreateTitle => 'Nova viatura';

  @override
  String get adminFleetEditTitle => 'Editar viatura';

  @override
  String get adminFleetPlateLabel => 'Matrícula';

  @override
  String get adminFleetModelLabel => 'Modelo';

  @override
  String get adminFleetCapacityLabel => 'Capacidade';

  @override
  String get adminFleetDefaultTransportLabel =>
      'Tipo de transporte predefinido';

  @override
  String get adminFleetDefaultTransportPlaceholder => 'Sem preferência';

  @override
  String get adminFleetNotesLabel => 'Notas';

  @override
  String get adminFleetActiveToggle => 'Viatura ativa';

  @override
  String get adminFleetPhotoLabel => 'Fotografia da viatura';

  @override
  String get adminFleetPhotoHelper =>
      'Carregue uma imagem para facilitar a identificação.';

  @override
  String get adminFleetPhotoAddAction => 'Adicionar fotografia';

  @override
  String get adminFleetPhotoChangeAction => 'Alterar fotografia';

  @override
  String get adminFleetCreateAction => 'Criar viatura';

  @override
  String get adminFleetSaveAction => 'Guardar alterações';

  @override
  String get adminFleetMissingFieldsError =>
      'Preencha matrícula, modelo e capacidade.';

  @override
  String get adminFleetRequestFailedError =>
      'Não foi possível guardar. Tente novamente.';

  @override
  String get adminFleetCreateSuccess => 'Viatura criada.';

  @override
  String get adminFleetUpdateSuccess => 'Viatura atualizada.';

  @override
  String get adminFleetDeleteSuccess => 'Viatura removida.';

  @override
  String get adminFleetDeleteAction => 'Apagar viatura';

  @override
  String get adminFleetDeleteTitle => 'Remover viatura';

  @override
  String get adminFleetDeleteDescription =>
      'Tem a certeza de que pretende remover esta viatura?';

  @override
  String get adminFleetDeleteCancel => 'Cancelar';

  @override
  String get adminFleetDeleteConfirm => 'Remover';

  @override
  String get adminFleetActiveLabel => 'Ativa';

  @override
  String get adminFleetInactiveLabel => 'Inativa';

  @override
  String get adminTariffsTitle => 'Tarifários';

  @override
  String get adminTariffsDescription =>
      'Defina preços, regras e ajustes sazonais.';

  @override
  String get adminTariffsBaseSectionTitle => 'Tarifas base';

  @override
  String get adminTariffsBaseSectionDescription =>
      'Defina os valores base cobrados na viagem.';

  @override
  String get adminTariffsBaseFeeLabel => 'Preço mínimo da viagem';

  @override
  String get adminTariffsDistanceTiersSectionTitle => 'Faixas de preço por km';

  @override
  String get adminTariffsDistanceTiersSectionDescription =>
      'Configure entre 1 e 5 faixas contínuas. O fim da última faixa é aberto.';

  @override
  String get adminTariffsDistanceTierCountLabel => 'Número de faixas';

  @override
  String get adminTariffsDistanceTierEndKmLabel => 'Fim da faixa (km)';

  @override
  String adminTariffsDistanceTierLabel(Object index) {
    return 'Faixa $index';
  }

  @override
  String adminTariffsDistanceTierStartHint(Object startKm) {
    return 'Início da faixa: $startKm km';
  }

  @override
  String adminTariffsDistanceTierOpenRange(Object startKm) {
    return 'Faixa aberta a partir de $startKm km';
  }

  @override
  String get adminTariffsDistanceTierLockedNote =>
      'Preencha primeiro a faixa anterior.';

  @override
  String get adminTariffsDistanceTierLockedSemantics =>
      'Faixa bloqueada. Preencha primeiro a faixa anterior.';

  @override
  String adminTariffsDistanceTierBlockedMissingSingle(Object fields) {
    return 'Falta: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedMissingMultiple(Object fields) {
    return 'Faltam: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedInvalid(Object fields) {
    return 'Corrija: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedMixed(Object fields) {
    return 'Complete/corrija: $fields';
  }

  @override
  String get adminTariffsDistanceTierBlockedTapError =>
      'Complete a faixa anterior para continuar.';

  @override
  String get adminTariffsPerKmFeeLabel => 'Preço por km';

  @override
  String get adminTariffsPerWaitMinFeeLabel => 'Preço por minuto de espera';

  @override
  String get adminTariffsPenaltySectionTitle => 'Taxas de penalização';

  @override
  String get adminTariffsPenaltySectionDescription =>
      'Configure taxas para cancelamentos e faltas.';

  @override
  String get adminTariffsPenaltyLateCancellationLabel => 'Cancelamento tardio';

  @override
  String get adminTariffsPenaltyNoShowLabel => 'Não comparência';

  @override
  String get adminTariffsCurrencyMismatchError =>
      'Tarifário com moedas inconsistentes. Sem conversão cambial, a edição requer moeda única.';

  @override
  String get adminTariffsMultiplierSectionTitle => 'Multiplicadores dinâmicos';

  @override
  String get adminTariffsMultiplierSectionDescription =>
      'No início da viagem, o multiplicador do transporte acumula com a faixa horária e com o feriado quando ambos coincidirem. Na faixa horária pode definir até 5 períodos sem sobreposição.';

  @override
  String get adminTariffsTimeRangeMultiplierTitle => 'Por faixa horária';

  @override
  String get adminTariffsTimeRangeStartLabel => 'Hora de início';

  @override
  String get adminTariffsTimeRangeEndLabel => 'Hora de fim';

  @override
  String get adminTariffsTimeRangeMultiplierLabel => 'Multiplicador';

  @override
  String get adminTariffsTimeRangeEmpty => 'Sem períodos horários definidos.';

  @override
  String get adminTariffsTimeRangeAddPeriod => 'Adicionar período';

  @override
  String get adminTariffsTimeRangeRemovePeriod => 'Remover';

  @override
  String adminTariffsTimeRangePeriodLabel(Object index) {
    return 'Período $index';
  }

  @override
  String get adminTariffsTimeRangeMaxPeriodsError =>
      'Só pode definir até 5 períodos horários.';

  @override
  String adminTariffsTimeRangeLegacyOverflowError(Object maxPeriods) {
    return 'Existem mais de $maxPeriods períodos guardados. Remova períodos para guardar.';
  }

  @override
  String get adminTariffsTimeRangeMissingPeriodsError =>
      'Adicione pelo menos um período horário.';

  @override
  String get adminTariffsTimeRangeInvalidPeriodError =>
      'Defina horas válidas (início e fim diferentes).';

  @override
  String get adminTariffsTimeRangeInvalidMultiplierError =>
      'Multiplicador inválido. Use um valor entre 0,50 e 3,00.';

  @override
  String get adminTariffsTimeRangeOverlapError =>
      'Os períodos horários não podem sobrepor-se.';

  @override
  String get adminTariffsHolidayMultiplierTitle => 'Feriados';

  @override
  String get adminTariffsHolidayMultiplierLabel => 'Multiplicador';

  @override
  String get adminTariffsHolidayEmpty => 'Sem feriados definidos.';

  @override
  String get adminTariffsHolidayAddDate => 'Adicionar data';

  @override
  String get adminTariffsSaveAction => 'Guardar tarifário';

  @override
  String get adminTariffsSaveSuccess => 'Tarifário atualizado.';

  @override
  String get adminTariffsSaveError =>
      'Não foi possível guardar. Tente novamente.';

  @override
  String get adminTariffsLoadError => 'Não foi possível carregar o tarifário.';

  @override
  String get adminTariffsInvalidSchemaError =>
      'O tarifário guardado tem um formato antigo. Atualize o documento Firestore de tarifas para continuar.';

  @override
  String get adminTariffsMissingFieldsError =>
      'Preencha todos os valores numéricos.';

  @override
  String get adminBalancesTitle => 'Saldos';

  @override
  String get adminBalancesHeadline => 'Saldos de clientes';

  @override
  String get adminBalancesDescription =>
      'Controle saldos, limites e operações pendentes.';

  @override
  String get adminBalancesListTitle => 'Clientes';

  @override
  String get adminBalancesLoadingMessage => 'A carregar saldos...';

  @override
  String get adminBalancesEmptyTitle => 'Sem saldos disponíveis';

  @override
  String get adminBalancesEmptyDescription =>
      'Ainda não existem clientes com saldo registado.';

  @override
  String get adminBalancesLoadErrorTitle =>
      'Não foi possível carregar os saldos.';

  @override
  String get adminBalancesLoadErrorAction => 'Tentar novamente';

  @override
  String get adminBalancesCurrentBalance => 'Saldo atual';

  @override
  String get adminBalancesDebtLimit => 'Limite de dívida';

  @override
  String get adminBalancesAdjustAction => 'Ajustar saldo';

  @override
  String get adminBalancesAdjustTitle => 'Ajuste manual de saldo';

  @override
  String get adminBalancesAdjustAmountLabel => 'Valor';

  @override
  String get adminBalancesAdjustAmountHint => 'Ex.: 25,00';

  @override
  String get adminBalancesAdjustReasonLabel => 'Motivo';

  @override
  String get adminBalancesAdjustReasonHint => 'Indique o motivo do ajuste';

  @override
  String get adminBalancesAdjustSubmitting => 'A registar...';

  @override
  String get adminBalancesAdjustConfirm => 'Confirmar ajuste';

  @override
  String get adminBalancesAdjustCredit => 'Crédito';

  @override
  String get adminBalancesAdjustDebit => 'Débito';

  @override
  String get adminBalancesAnonymousClient => 'Cliente sem nome';

  @override
  String get adminBalancesAdjustSuccess => 'Ajuste registado.';

  @override
  String get adminBalancesAdjustMissingFields =>
      'Indique o valor e o motivo do ajuste.';

  @override
  String get adminBalancesAdjustInvalidAmount => 'Introduza um valor válido.';

  @override
  String get adminBalancesAdjustMissingFx =>
      'Configuração cambial indisponível para converter para EUR.';

  @override
  String get adminBalancesAdjustMissingAdmin =>
      'Sessão de administrador indisponível.';

  @override
  String get adminBalancesAdjustRequestFailed =>
      'Não foi possível registar o ajuste.';

  @override
  String get adminBalancesAdjustEurEquivalentUnknown => '≈ EUR indisponível';

  @override
  String adminBalancesAdjustEurEquivalentValue(Object equivalent) {
    return '≈ $equivalent';
  }

  @override
  String get adminCurrencySettingsTitle => 'Configuração cambial';

  @override
  String get adminCurrencySettingsDescription =>
      'Defina as taxas FX usadas pela visualização em CVE e USD.';

  @override
  String get adminCurrencySettingsHeadline => 'Taxas de conversão';

  @override
  String get adminCurrencySettingsLoadError =>
      'Não foi possível carregar a configuração cambial.';

  @override
  String get adminCurrencySettingsMissingConfigWarning =>
      'Configuração cambial em falta. A app usa EUR como fallback até guardar taxas válidas.';

  @override
  String get adminCurrencySettingsInvalidConfigWarning =>
      'Configuração cambial inválida. A app usa EUR como fallback até corrigir as taxas.';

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
      'Última atualização indisponível.';

  @override
  String adminCurrencySettingsLastUpdated(Object dateLabel, Object updatedBy) {
    return 'Última atualização: $dateLabel por $updatedBy';
  }

  @override
  String get adminCurrencySettingsValidationInvalid =>
      'Preencha valores numéricos válidos para as taxas.';

  @override
  String get adminCurrencySettingsValidationRange =>
      'As taxas devem ser positivas e menores que 1.';

  @override
  String get adminCurrencySettingsValidationMissingAdmin =>
      'Não foi possível identificar o administrador autenticado.';

  @override
  String get adminCurrencySettingsSaveAction => 'Guardar taxas';

  @override
  String get adminCurrencySettingsSaving => 'A guardar...';

  @override
  String get adminCurrencySettingsSaveSuccess =>
      'Taxas cambiais guardadas com sucesso.';

  @override
  String get adminCurrencySettingsSaveError =>
      'Não foi possível guardar as taxas cambiais.';

  @override
  String get adminReportsTitle => 'Relatórios';

  @override
  String get adminReportsDescription =>
      'Analise métricas de operação e desempenho.';

  @override
  String get adminReportsTabSummary => 'Resumo';

  @override
  String get adminReportsTabTripExplorer => 'Explorador de viagens';

  @override
  String get adminReportsTabClientStatement => 'Extrato do cliente';

  @override
  String get adminAuditLogTitle => 'Registo de auditoria';

  @override
  String get adminAuditLogHeadline => 'Histórico de ajustes';

  @override
  String get adminAuditLogDescription =>
      'Consulte eventos críticos e histórico de ações.';

  @override
  String get adminAuditLogLoadingMessage => 'A carregar registos...';

  @override
  String get adminAuditLogEmptyTitle => 'Sem registos';

  @override
  String get adminAuditLogEmptyDescription =>
      'Ainda não existem ajustes registados.';

  @override
  String get adminAuditLogLoadErrorTitle =>
      'Não foi possível carregar a auditoria.';

  @override
  String get adminAuditLogLoadErrorAction => 'Tentar novamente';

  @override
  String get adminAuditLogCreditLabel => 'Crédito';

  @override
  String get adminAuditLogDebitLabel => 'Débito';

  @override
  String get adminAuditLogAdminLabel => 'Administrador';

  @override
  String get adminAuditLogTimestampUnavailable => 'Hora indisponível';

  @override
  String get adminAuditTitle => 'Auditoria';

  @override
  String get adminAuditHeadline => 'Auditoria de ações';

  @override
  String get adminAuditDescription =>
      'Veja quem ajustou saldos e tarifas, com detalhe antes e depois.';

  @override
  String get adminAuditFiltersTitle => 'Filtros';

  @override
  String get adminAuditFiltersActionTypeLabel => 'Tipo de ação';

  @override
  String get adminAuditFiltersActionTypeAll => 'Todas as ações';

  @override
  String get adminAuditFiltersActionTypeBalance => 'Ajustes de saldo';

  @override
  String get adminAuditFiltersActionTypeTariff => 'Edições de tarifa';

  @override
  String get adminAuditFiltersActionTypeSurcharge => 'Sobretaxas de viagem';

  @override
  String get adminAuditFiltersDateLabel => 'Intervalo de datas';

  @override
  String get adminAuditFiltersDateConfirm => 'Aplicar';

  @override
  String get adminAuditFiltersDateCancel => 'Cancelar';

  @override
  String get adminAuditFiltersAdminLabel => 'Email do administrador';

  @override
  String get adminAuditFiltersAdminHint => 'Email do administrador';

  @override
  String get adminAuditResultsTitle => 'Registos';

  @override
  String get adminAuditLoadingMessage => 'A carregar auditoria...';

  @override
  String get adminAuditEmptyTitle => 'Sem registos';

  @override
  String get adminAuditEmptyDescription =>
      'Não existem ações no período selecionado.';

  @override
  String get adminAuditErrorTitle => 'Não foi possível carregar a auditoria.';

  @override
  String get adminAuditErrorAction => 'Tentar novamente';

  @override
  String get adminAuditActionBalanceAdjustment => 'Ajuste de saldo';

  @override
  String get adminAuditActionTariffEdit => 'Edição de tarifa';

  @override
  String get adminAuditActionTripSurcharge => 'Sobretaxa de viagem';

  @override
  String get adminAuditDetailTitle => 'Detalhe de auditoria';

  @override
  String get adminAuditDetailSectionAction => 'Resumo da ação';

  @override
  String get adminAuditDetailSectionReason => 'Motivo';

  @override
  String get adminAuditDetailSectionValues => 'Antes e depois';

  @override
  String get adminAuditDetailFieldLabel => 'Campo';

  @override
  String get adminAuditDetailBeforeLabel => 'Antes';

  @override
  String get adminAuditDetailAfterLabel => 'Depois';

  @override
  String get adminAuditDetailNoValues => 'Sem valores para apresentar.';

  @override
  String get adminAuditDetailAdminLabel => 'Administrador';

  @override
  String get adminAuditDetailDateLabel => 'Data';

  @override
  String get adminAuditDetailSubjectLabel => 'Alvo';

  @override
  String get adminAuditDetailReasonUnavailable => 'Motivo não indicado.';

  @override
  String get adminAuditAdminLabel => 'Administrador';

  @override
  String get adminAuditSubjectLabel => 'Alvo';

  @override
  String get adminAuditTimestampUnavailable => 'Hora indisponível';

  @override
  String get adminAuditFieldBalance => 'Saldo';

  @override
  String get adminAuditFieldDebtLimit => 'Limite de dívida';

  @override
  String get adminAuditFieldBaseFare => 'Tarifa base';

  @override
  String get adminAuditFieldPerKm => 'Preço por km';

  @override
  String get adminAuditFieldPerWaitMinute => 'Preço por minuto de espera';

  @override
  String get adminAuditFieldDistanceTiers => 'Faixas de preço por km';

  @override
  String get adminAuditFieldLateCancellation =>
      'Penalização por cancelamento tardio';

  @override
  String get adminAuditFieldNoShow => 'Penalização por não comparência';

  @override
  String get adminAuditFieldMultiplierRules => 'Regras de multiplicador';

  @override
  String get adminAuditFieldTripSurchargeStatus => 'Estado da sobretaxa';

  @override
  String get adminAuditFieldTripSurchargeAmount => 'Valor da sobretaxa';

  @override
  String get adminAuditTripSurchargeStatusRequested => 'Pendente';

  @override
  String get adminAuditTripSurchargeStatusApproved => 'Aprovada';

  @override
  String get adminAuditTripSurchargeStatusRejected => 'Rejeitada';

  @override
  String get adminAuditTripSurchargeStatusNone => 'Sem sobretaxa';

  @override
  String get welcomeTitle => 'Bem-vindo.';

  @override
  String get welcomeSubtitle =>
      'Faça login para continuar a planear as suas viagens.';

  @override
  String get welcomeLoginCta => 'Entrar';

  @override
  String get onboardingRequestTripsTitle => 'Peça viagens em segundos.';

  @override
  String get onboardingRequestTripsDescription =>
      'Solicite deslocações com detalhes claros e veja o estado de cada pedido.';

  @override
  String get onboardingTrackDriverTitle => 'Acompanhe o motorista.';

  @override
  String get onboardingTrackDriverDescription =>
      'Siga o percurso em tempo real para saber quando o motorista chega.';

  @override
  String get onboardingBalanceTitle => 'Saldo interno sempre visível.';

  @override
  String get onboardingBalanceDescription =>
      'Controle o saldo disponível e prepare-se para as próximas viagens.';

  @override
  String get onboardingBackCta => 'Voltar';

  @override
  String get onboardingNextCta => 'Seguinte';

  @override
  String get onboardingFinishCta => 'Começar';

  @override
  String get onboardingLoadingMessage => 'A preparar o onboarding...';

  @override
  String get onboardingErrorTitle => 'Não foi possível abrir o onboarding.';

  @override
  String get onboardingErrorDescription =>
      'Verifique a ligação e tente novamente.';

  @override
  String get onboardingErrorRetry => 'Tentar novamente';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get settingsDescription =>
      'Ajuste preferências e mantenha a app pronta para si.';

  @override
  String get settingsCurrencySectionTitle => 'Moeda de visualização';

  @override
  String get settingsCurrencySectionDescription =>
      'Escolha em que moeda pretende ver os valores na app.';

  @override
  String get settingsCurrencyCve => 'Escudo cabo-verdiano (CVE)';

  @override
  String get settingsCurrencyEur => 'Euro (€)';

  @override
  String get settingsCurrencyUsd => 'Dólar dos EUA (US\$)';

  @override
  String get settingsLanguageSectionTitle => 'Idioma';

  @override
  String get settingsLanguageSectionDescription =>
      'Escolha o idioma da aplicação. Pode repor para o idioma do dispositivo a qualquer momento.';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguagePortuguesePortugal => 'Português (Portugal)';

  @override
  String get settingsLanguageSpanish => 'Español';

  @override
  String settingsLanguageFollowingDevice(Object language) {
    return 'A seguir o idioma do dispositivo: $language.';
  }

  @override
  String settingsLanguageManualOverride(Object language) {
    return 'Idioma definido manualmente: $language.';
  }

  @override
  String get settingsLanguageResetToDeviceAction =>
      'Repor para idioma do dispositivo';

  @override
  String get settingsLanguageResetToDeviceDone =>
      'Idioma reposto para o do dispositivo.';

  @override
  String get settingsAccountSection => 'Conta';

  @override
  String get settingsSignOutTitle => 'Terminar sessão';

  @override
  String get settingsSignOutDescription =>
      'Tem a certeza de que pretende terminar sessão?';

  @override
  String get settingsSignOutCancel => 'Cancelar';

  @override
  String get settingsSignOutAction => 'Terminar sessão';

  @override
  String get settingsSignOutLoading => 'A terminar sessão...';

  @override
  String get settingsSignOutError =>
      'Não foi possível terminar sessão. Tente novamente.';

  @override
  String get settingsDeveloperSection => 'Ferramentas de desenvolvimento';

  @override
  String get settingsDriverLocationSimulationTitle =>
      'Simulação de localização (demo)';

  @override
  String get settingsDriverLocationSimulationDescription =>
      'Disponível apenas em ambiente de desenvolvimento. No dispositivo do motorista, publica movimento simulado em direção à recolha na viagem ativa, sem marcar chegada automaticamente.';

  @override
  String get settingsDriverLocationSimulationSwitchLabel =>
      'Simular movimento do motorista';

  @override
  String get settingsResetOnboarding => 'Repor onboarding';

  @override
  String get settingsResetDone => 'Onboarding reposto.';

  @override
  String get loginTitle => 'Iniciar sessão';

  @override
  String get loginSubtitle => 'Aceda à sua conta para continuar.';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Palavra-passe';

  @override
  String get loginSubmit => 'Entrar';

  @override
  String get loginLoading => 'A iniciar sessão...';

  @override
  String get loginForgotPassword => 'Esqueceu-se da palavra-passe?';

  @override
  String get loginErrorMissingFields =>
      'Preencha o email e a palavra-passe para continuar.';

  @override
  String get loginErrorGeneric =>
      'Não foi possível iniciar sessão. Tente novamente.';

  @override
  String get forgotPasswordTitle => 'Recuperar palavra-passe';

  @override
  String get forgotPasswordSubtitle =>
      'Introduza o seu email para receber o link de reposição.';

  @override
  String get forgotPasswordEmailLabel => 'Email';

  @override
  String get forgotPasswordSubmit => 'Enviar link de reposição';

  @override
  String get forgotPasswordLoading => 'A enviar pedido de reposição...';

  @override
  String get forgotPasswordErrorMissingEmail =>
      'Indique o seu email para continuar.';

  @override
  String get forgotPasswordErrorGeneric =>
      'Não foi possível enviar o pedido. Tente novamente.';

  @override
  String get chatSendMessageFailedError =>
      'Não foi possível enviar a mensagem.';

  @override
  String get forgotPasswordRequestSentNotice =>
      'Se o email existir, enviámos um link para repor a palavra-passe.';

  @override
  String get clientTripCurrentTitle => 'Viagem em curso';

  @override
  String get clientTripCurrentEmptyTitle => 'Sem viagem ativa';

  @override
  String get clientTripCurrentEmptyDescription =>
      'Assim que iniciares uma viagem, vais poder acompanhá-la aqui.';

  @override
  String get clientTripCurrentContactDriverButton => 'Contactar motorista';

  @override
  String get clientTripCurrentDetailsAction => 'Detalhes da viagem';

  @override
  String get clientTripCurrentContactDriverTitle => 'Contacto do motorista';

  @override
  String clientTripCurrentContactDriverPhone(Object phone) {
    return 'Podes ligar para $phone.';
  }

  @override
  String get clientTripCurrentContactDriverUnavailable =>
      'Telefone não disponível.';

  @override
  String get clientTripCurrentContactDriverClose => 'Fechar';

  @override
  String get clientTripCurrentPickupRouteTitle => 'Rota até à recolha';

  @override
  String get clientTripCurrentDestinationRouteTitle => 'Rota até ao destino';

  @override
  String get clientTripCurrentPickupEtaLabel => 'ETA';

  @override
  String get clientTripCurrentPickupDistanceLabel => 'Distância restante';

  @override
  String get clientTripCurrentRouteLoading => 'A calcular';

  @override
  String get clientTripCurrentRouteUnavailable => 'Indisponível';

  @override
  String clientTripEtaPickupReady(Object minutes) {
    return 'Chega em $minutes min';
  }

  @override
  String get clientTripEtaPickupLoading => 'A calcular chegada…';

  @override
  String get clientTripEtaPickupUnavailable => 'Chegada indisponível';

  @override
  String clientTripEtaDestinationReady(Object minutes) {
    return 'Destino em $minutes min';
  }

  @override
  String get clientTripEtaDestinationLoading =>
      'A calcular chegada ao destino…';

  @override
  String get clientTripEtaDestinationUnavailable =>
      'Chegada ao destino indisponível';

  @override
  String get clientTripCurrentDriverInfoTitle => 'Motorista e viatura';

  @override
  String get clientTripCurrentDriverInfoUnavailable => 'Por confirmar';

  @override
  String clientTripCurrentDriverName(Object name) {
    return 'Motorista: $name';
  }

  @override
  String clientTripCurrentVehicleName(Object vehicle) {
    return 'Veículo: $vehicle';
  }

  @override
  String clientTripCurrentVehiclePlate(Object plate) {
    return 'Matrícula: $plate';
  }

  @override
  String get clientTripCurrentCancelButton => 'Cancelar viagem';

  @override
  String get clientTripCurrentCancelUnavailable =>
      'O cancelamento só é possível antes do início da viagem. Podem aplicar-se taxas.';

  @override
  String get clientTripCurrentCancelConfirmTitle => 'Cancelar viagem';

  @override
  String get clientTripCurrentCancelConfirmDescription =>
      'Queres mesmo cancelar esta viagem? Pode aplicar-se uma taxa.';

  @override
  String get clientTripCurrentCancelFeeLoading =>
      'A calcular taxa de cancelamento...';

  @override
  String get clientTripCurrentCancelFeeFree => 'Sem taxa de cancelamento.';

  @override
  String clientTripCurrentCancelFeeLabel(Object fee) {
    return 'Taxa de cancelamento: $fee';
  }

  @override
  String clientTripCurrentCancelNoShowFeeLabel(Object fee) {
    return 'Taxa de não comparência: $fee';
  }

  @override
  String get clientTripCurrentCancelConfirmDismiss => 'Manter viagem';

  @override
  String get clientTripCurrentCancelConfirmAction => 'Cancelar';

  @override
  String get clientTripCurrentCancelSuccess => 'Viagem cancelada.';

  @override
  String get clientTripCurrentMapMissingKey =>
      'Mapa indisponível sem chave Google Maps.';

  @override
  String get clientTripCurrentMapLoadingMessage => 'A carregar rota…';

  @override
  String get clientTripCurrentMapError => 'Não foi possível carregar o mapa.';

  @override
  String get clientTripCurrentDriverLabel => 'Motorista';

  @override
  String get clientTripExtensionTitle => 'Tempo extra no destino';

  @override
  String get clientTripExtensionAvailable =>
      'Podes pedir mais tempo durante a janela ativa.';

  @override
  String get clientTripExtensionRequested => 'Pedido enviado ao motorista.';

  @override
  String get clientTripExtensionAccepted =>
      'Pedido aceite. O motorista vai aguardar.';

  @override
  String get clientTripExtensionDeclined =>
      'Pedido recusado. A viagem será concluída.';

  @override
  String get clientTripExtensionExpired =>
      'A janela terminou. A viagem será concluída.';

  @override
  String clientTripExtensionCountdown(Object time) {
    return 'Tempo restante: $time';
  }

  @override
  String get clientTripExtensionRequestButton => 'Pedir mais tempo';

  @override
  String get clientTripExtensionRequesting => 'A enviar pedido...';

  @override
  String get clientTripExtensionRequestSuccess =>
      'Pedido de tempo extra enviado.';

  @override
  String get clientTripExtensionRequestError =>
      'Não foi possível pedir tempo extra.';

  @override
  String get clientTripSurchargeApprovalTitle => 'Sobretaxa proposta';

  @override
  String clientTripSurchargeApprovalDescription(Object amount, Object reason) {
    return 'O motorista propôs uma sobretaxa de $amount por: $reason.';
  }

  @override
  String get clientTripSurchargeApprove => 'Aprovar';

  @override
  String get clientTripSurchargeReject => 'Rejeitar';

  @override
  String get clientTripSurchargeApprovedSuccess => 'Sobretaxa aprovada.';

  @override
  String get clientTripSurchargeRejectedSuccess => 'Sobretaxa rejeitada.';

  @override
  String get clientTripSurchargeResponseError =>
      'Não foi possível responder à sobretaxa.';

  @override
  String get clientTripSurchargeReasonUnavailable => 'Motivo não indicado.';

  @override
  String get clientTripSurchargeSubmitting => 'A enviar resposta...';

  @override
  String get settingsAction => 'Configurações';

  @override
  String get adminReportsHeadline => 'Relatórios operacionais';

  @override
  String get adminReportsFiltersTitle => 'Filtros';

  @override
  String get adminReportsSearchHint => 'Pesquisar nos resultados carregados';

  @override
  String get adminReportsTypeLabel => 'Tipo de relatório';

  @override
  String get adminReportsTypeClient => 'Por cliente';

  @override
  String get adminReportsTypeDriver => 'Por motorista';

  @override
  String get adminReportsTypeVehicle => 'Por veículo';

  @override
  String get adminReportsTypePeriod => 'Por período';

  @override
  String get adminReportsDebtFilterLabel => 'Estado de dívida';

  @override
  String get adminReportsDebtFilterAll => 'Todos';

  @override
  String get adminReportsDebtFilterWithDebt => 'Com dívida';

  @override
  String get adminReportsDebtFilterWithoutDebt => 'Sem dívida';

  @override
  String get adminReportsDateRangeLabel => 'Intervalo de datas';

  @override
  String get adminReportsDateRangeConfirm => 'Aplicar';

  @override
  String get adminReportsDateRangeCancel => 'Cancelar';

  @override
  String get adminReportsClientSearchLabel => 'Filtrar por cliente';

  @override
  String get adminReportsClientSearchHint => 'Nome ou identificador do cliente';

  @override
  String get adminReportsDriverSearchLabel => 'Filtrar por motorista';

  @override
  String get adminReportsDriverSearchHint => 'Nome do motorista';

  @override
  String get adminReportsVehicleSearchLabel => 'Filtrar por viatura';

  @override
  String get adminReportsVehicleSearchHint => 'Modelo ou matrícula';

  @override
  String get adminReportsContextualFiltersHint =>
      'Alguns filtros são ocultados consoante o tipo de relatório selecionado.';

  @override
  String get adminReportsResultsTitle => 'Resultados';

  @override
  String get adminReportsExportAction => 'Exportar CSV';

  @override
  String get adminReportsExportLoadedAction => 'Exportar resultados carregados';

  @override
  String get adminReportsLoadedResultsExportNote =>
      'Na fase atual, a exportação inclui apenas os resultados já carregados neste ecrã.';

  @override
  String get adminReportsExportDialogTitle => 'Exportação CSV';

  @override
  String get adminReportsExportDismissAction => 'Fechar';

  @override
  String get adminReportsExportCopyAction => 'Copiar';

  @override
  String get adminReportsExportCopiedMessage => 'CSV copiado.';

  @override
  String get adminReportsExportError =>
      'Não foi possível exportar o relatório.';

  @override
  String get adminReportsLoadingMessage => 'A carregar relatório...';

  @override
  String get adminReportsEmptyTitle => 'Sem dados';

  @override
  String get adminReportsEmptyDescription =>
      'Não existem viagens no período selecionado.';

  @override
  String get adminReportsErrorTitle => 'Não foi possível carregar o relatório.';

  @override
  String get adminReportsErrorAction => 'Tentar novamente';

  @override
  String get adminReportsColumnTrips => 'Viagens';

  @override
  String get adminReportsColumnDuration => 'Tempo total';

  @override
  String get adminReportsColumnDistance => 'Km';

  @override
  String get adminReportsColumnCost => 'Custos';

  @override
  String get adminReportsColumnDebt => 'Dívida';

  @override
  String get adminReportsColumnClient => 'Cliente';

  @override
  String get adminReportsColumnDriver => 'Motorista';

  @override
  String get adminReportsColumnVehicle => 'Veículo';

  @override
  String get adminReportsColumnPeriod => 'Período';

  @override
  String get adminReportsTripExplorerTitle => 'Explorador de viagens';

  @override
  String get adminReportsTripExplorerResultsTitle => 'Viagens carregadas';

  @override
  String get adminReportsTripExplorerErrorTitle =>
      'Não foi possível carregar o explorador.';

  @override
  String get adminReportsTripExplorerEmptyTitle => 'Sem viagens carregadas';

  @override
  String get adminReportsTripExplorerEmptyDescription =>
      'Não existem viagens nos resultados carregados para estes filtros.';

  @override
  String get adminReportsTripExplorerSearchHint =>
      'Pesquisar por viagem, cliente, motorista, carro ou morada';

  @override
  String get adminReportsTripExplorerStatusLabel => 'Estado da viagem';

  @override
  String get adminReportsTripExplorerClientHint => 'Nome ou ID do cliente';

  @override
  String get adminReportsTripExplorerDriverHint => 'Nome ou ID do motorista';

  @override
  String get adminReportsTripExplorerVehicleHint =>
      'Modelo, matrícula ou ID do veículo';

  @override
  String get adminReportsTripExplorerNoTimestamp => 'Sem data';

  @override
  String get adminReportsTripExplorerNoDriver => 'Sem motorista';

  @override
  String get adminReportsTripExplorerNoVehicle => 'Sem veículo';

  @override
  String get adminReportsTripExplorerWaitLabel => 'Espera';

  @override
  String get adminReportsLoadedRelationshipsScope =>
      'Relações nos resultados carregados';

  @override
  String get adminReportsGlobalRelationshipsScope => 'Relações globais';

  @override
  String get adminReportsRelatedClientsTitle => 'Clientes relacionados';

  @override
  String get adminReportsRelatedDriversTitle => 'Motoristas relacionados';

  @override
  String get adminReportsRelatedVehiclesTitle => 'Carros relacionados';

  @override
  String get adminReportsRelatedRoutesTitle => 'Origens e destinos frequentes';

  @override
  String get adminReportsClientStatementTitle => 'Extrato do cliente';

  @override
  String get adminReportsClientStatementResultsTitle => 'Movimentos carregados';

  @override
  String get adminReportsClientStatementSelectClientTitle =>
      'Selecione um cliente';

  @override
  String get adminReportsClientStatementSelectClientDescription =>
      'Escolha um cliente para carregar o extrato e a reconciliação do período.';

  @override
  String get adminReportsClientStatementErrorTitle =>
      'Não foi possível carregar o extrato.';

  @override
  String get adminReportsClientStatementEmptyTitle =>
      'Sem movimentos carregados';

  @override
  String get adminReportsClientStatementEmptyDescription =>
      'Não existem movimentos nos resultados carregados para estes filtros.';

  @override
  String get adminReportsClientStatementMovementLabel => 'Tipo de movimento';

  @override
  String get adminReportsClientStatementFilterCredit => 'Crédito';

  @override
  String get adminReportsClientStatementFilterDebit => 'Débito';

  @override
  String get adminReportsClientStatementFilterTripCharge =>
      'Cobrança de viagem';

  @override
  String get adminReportsClientStatementFilterExtension =>
      'Cobrança de extensão';

  @override
  String get adminReportsClientStatementFilterManual => 'Ajuste manual';

  @override
  String get adminReportsClientStatementClientLabel => 'Cliente selecionado';

  @override
  String get adminReportsClientStatementNoClientSelected =>
      'Nenhum cliente selecionado';

  @override
  String get adminReportsClientStatementChooseClientAction =>
      'Escolher cliente';

  @override
  String get adminReportsClientStatementSearchHint =>
      'Pesquisar nos movimentos carregados';

  @override
  String get adminReportsClientStatementOpeningBalance => 'Saldo inicial';

  @override
  String get adminReportsClientStatementCreditsTotal => 'Créditos';

  @override
  String get adminReportsClientStatementDebitsTotal => 'Débitos';

  @override
  String get adminReportsClientStatementClosingBalance => 'Saldo final';

  @override
  String get adminReportsClientStatementDebtAtEnd => 'Dívida no fim do período';

  @override
  String get adminReportsClientStatementNoContext => 'Sem contexto relacional';

  @override
  String get adminReportsClientStatementClientSearchHint => 'Pesquisar cliente';

  @override
  String get adminReportsClientStatementNoClientResults =>
      'Nenhum cliente encontrado';

  @override
  String get notificationDriverNewTripTitle => 'Nova viagem atribuída';

  @override
  String get notificationDriverNewTripBody =>
      'Foi-lhe atribuída uma nova viagem.';

  @override
  String get notificationDriverExtensionTitle => 'Pedido de extensão recebido';

  @override
  String get notificationDriverExtensionBody =>
      'O cliente pediu mais tempo para a viagem.';

  @override
  String get notificationClientDriverAssignedTitle => 'Motorista atribuído';

  @override
  String get notificationClientDriverAssignedBody =>
      'Um motorista aceitou a sua viagem.';

  @override
  String get notificationClientDriverArrivedTitle => 'Motorista chegou';

  @override
  String get notificationClientDriverArrivedBody =>
      'O motorista chegou ao ponto de recolha.';

  @override
  String get notificationClientTripUnfulfilledTitle => 'Viagem não concluída';

  @override
  String get notificationClientTripUnfulfilledBody =>
      'Não foi possível concluir a viagem.';

  @override
  String get notificationClientTripUnfulfilledNoDriversTitle =>
      'Sem motoristas disponíveis';

  @override
  String get notificationClientTripUnfulfilledNoDriversBody =>
      'Não havia motoristas disponíveis para aceitar a sua viagem. Tenta novamente mais tarde.';

  @override
  String get notificationClientTripCompletedTitle => 'Viagem concluída';

  @override
  String get notificationClientTripCompletedBody =>
      'A viagem foi concluída e o pagamento foi efetuado.';

  @override
  String get notificationGenericTitle => 'Atualização da viagem';

  @override
  String get notificationGenericBody => 'Existe uma atualização na sua viagem.';

  @override
  String get connectivityOfflineTitle => 'Sem ligação à internet.';

  @override
  String get connectivityOfflineMessage =>
      'Vamos retomar automaticamente quando a ligação voltar.';

  @override
  String get driverTripsTitle => 'Viagens do motorista';

  @override
  String get driverTripsAction => 'Ver viagens';

  @override
  String get driverTripsFiltersTitle => 'Filtros';

  @override
  String get driverTripsFilterToday => 'Hoje';

  @override
  String get driverTripsFilterResetToday => 'Voltar a hoje';

  @override
  String get driverTripsEmptyTitle => 'Sem viagens atribuídas';

  @override
  String get driverTripsEmptyBody =>
      'As viagens atribuídas aparecerão aqui assim que estiverem disponíveis.';

  @override
  String get driverTripsRetry => 'Tentar novamente';

  @override
  String get driverTripsDateUnavailable => 'Data indisponível';

  @override
  String get driverTripsStatusRequested => 'Pedido recebido';

  @override
  String get driverTripsStatusAssigned => 'Atribuída';

  @override
  String get driverTripsStatusAccepted => 'Aceite';

  @override
  String get driverTripsStatusDeclined => 'Recusada';

  @override
  String get driverTripsStatusEnRoute => 'A caminho';

  @override
  String get driverTripsStatusArrived => 'Chegada ao local';

  @override
  String get driverTripsStatusInTrip => 'Em viagem';

  @override
  String get driverTripsStatusArrivedDestination => 'Chegada ao destino';

  @override
  String get driverTripsStatusExtensionWindow => 'Janela de extensão';

  @override
  String get driverTripsStatusCancelledByClient => 'Cancelada pelo cliente';

  @override
  String get driverTripsStatusCancelledByDriver => 'Cancelada pelo motorista';

  @override
  String get driverTripsStatusNoShow => 'Cliente não compareceu';

  @override
  String get driverTripsStatusCompleted => 'Concluída';

  @override
  String get driverTripsStatusChargeApplied => 'Pagamento concluído';

  @override
  String get driverTripsStatusCancelled => 'Cancelada';

  @override
  String get driverTripsLoadingMessage =>
      'A reunir as viagens do período selecionado.';

  @override
  String get driverTripsViewAvailableRequestsAction =>
      'Ver pedidos disponíveis';

  @override
  String get driverTripsLoadingMore => 'A carregar mais viagens...';

  @override
  String get driverTripsFilterAll => 'Todas';

  @override
  String get driverTripsFilterCompleted => 'Finalizadas';

  @override
  String get driverTripsFilterCancelled => 'Canceladas';

  @override
  String get driverTripDetailTitle => 'Detalhe da viagem';

  @override
  String get driverTripDetailLoadError =>
      'Não foi possível carregar o detalhe da viagem.';

  @override
  String get driverTripDetailMissingTitle => 'Viagem indisponível';

  @override
  String get driverTripDetailMissingBody =>
      'Não foi possível obter os dados desta viagem.';

  @override
  String get driverTripDetailRouteTitle => 'Percurso';

  @override
  String get driverTripDetailTotalsTitle => 'Totais';

  @override
  String get driverTripDetailTotalsTime => 'Tempo total';

  @override
  String get driverTripDetailTotalsDistance => 'Distância';

  @override
  String driverTripDetailTotalsDistanceValue(Object distance) {
    return '$distance km';
  }

  @override
  String get driverTripDetailTotalsWaiting => 'Tempo de espera';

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
    return '$hours h';
  }

  @override
  String get driverTripDetailTimelineTitle => 'Linha do tempo';

  @override
  String get driverTripDetailTimelineEmpty => 'Sem eventos registados.';

  @override
  String get driverDailyEventsTitle => 'Eventos do dia';

  @override
  String get driverDailyEventsHeadline => 'Agenda de hoje';

  @override
  String get driverDailyEventsSortLabel => 'Ordenar por';

  @override
  String get driverDailyEventsSortNewest => 'Mais recentes primeiro';

  @override
  String get driverDailyEventsSortOldest => 'Mais antigos primeiro';

  @override
  String get driverDailyEventsEmptyTitle => 'Sem eventos para hoje';

  @override
  String get driverDailyEventsEmptyBody =>
      'Assim que existirem eventos ou reservas atribuídas, aparecem aqui.';

  @override
  String get driverDailyEventsSectionEvents => 'Eventos';

  @override
  String get driverDailyEventsSectionReservations => 'Reservas';

  @override
  String get driverDailyEventsAction => 'Ver eventos do dia';

  @override
  String get driverDailyEventsActionPendingSemantics =>
      'Ver eventos do dia, com pendentes';

  @override
  String get adminEventsTitle => 'Eventos e alertas';

  @override
  String get adminEventsDescription =>
      'Envie lembretes e avisos para motoristas.';

  @override
  String get adminEventsHeadline => 'Criar evento';

  @override
  String get adminEventsTargetLabel => 'Destino do alerta';

  @override
  String get adminEventsTargetBroadcast => 'Todos os motoristas';

  @override
  String get adminEventsTargetDriver => 'Motoristas específicos';

  @override
  String get adminEventsDriverLabel => 'Selecionar motoristas';

  @override
  String get adminEventsDriverPickerOpenAction => 'Escolher motoristas';

  @override
  String get adminEventsDriverPickerTitle => 'Selecionar motoristas';

  @override
  String get adminEventsDriverPickerSearchLabel => 'Pesquisar motorista';

  @override
  String adminEventsDriverPickerSelectedCount(Object selected, Object max) {
    return 'Selecionados: $selected/$max';
  }

  @override
  String get adminEventsDriverPickerNoResults => 'Sem motoristas encontrados.';

  @override
  String get adminEventsDriverPickerEmptyDrivers =>
      'Sem motoristas disponíveis.';

  @override
  String get adminEventsDriverPickerClearAction => 'Limpar';

  @override
  String get adminEventsDriverPickerApplyAction => 'Aplicar';

  @override
  String adminEventsDriverPickerLimitExceeded(Object count) {
    return 'Pode selecionar no máximo $count motoristas.';
  }

  @override
  String get adminEventsTitleLabel => 'Título';

  @override
  String get adminEventsMessageLabel => 'Mensagem';

  @override
  String get adminEventsScheduleLabel => 'Agendar envio';

  @override
  String get adminEventsRemindersLabel => 'Lembretes antes do evento';

  @override
  String get adminEventsRemindersHint =>
      'Adicione entre 1 e 5 tempos (minutos) antes da hora agendada.';

  @override
  String get adminEventsReminderInputLabel => 'Minutos antes';

  @override
  String get adminEventsReminderAddAction => 'Adicionar';

  @override
  String get adminEventsReminderDuplicateOffset =>
      'Este tempo já foi adicionado.';

  @override
  String adminEventsReminderMaxOffsets(Object count) {
    return 'Pode definir no máximo $count lembretes por evento.';
  }

  @override
  String adminEventsReminderInvalidRange(Object min, Object max) {
    return 'Introduza um valor entre $min e $max minutos.';
  }

  @override
  String adminEventsReminderOffsetChip(Object minutes) {
    return '$minutes min';
  }

  @override
  String get adminEventsSubmitLabel => 'Enviar alerta';

  @override
  String get adminEventsLoadingDrivers => 'A carregar motoristas...';

  @override
  String get adminEventsDriversLoadError =>
      'Não foi possível carregar os motoristas.';

  @override
  String get adminEventsSuccess => 'Evento agendado com sucesso.';

  @override
  String get adminDriverVehicleAssignAction => 'Atribuir viatura';

  @override
  String get adminDriverVehicleAssignTitle => 'Atribuir viatura';

  @override
  String get adminDriverVehicleAssignDescription =>
      'Escolha uma viatura ativa para este motorista.';

  @override
  String get adminDriverVehicleAssignDriverAction => 'Atribuir motorista';

  @override
  String get adminDriverVehicleAssignDriverTitle => 'Atribuir motorista';

  @override
  String get adminDriverVehicleAssignDriverDescription =>
      'Escolha um motorista para esta viatura.';

  @override
  String get adminDriverVehicleSelectVehicleEmpty => 'Sem viaturas ativas.';

  @override
  String get adminDriverVehicleSelectDriverEmpty =>
      'Sem motoristas disponíveis.';

  @override
  String adminDriverVehicleAssignedVehicle(Object vehicleId) {
    return 'Viatura atribuída';
  }

  @override
  String get adminDriverVehicleAssignedVehicleEmpty => 'Sem viatura atribuída';

  @override
  String adminDriverVehicleAssignedDriver(Object driverName) {
    return 'Motorista: $driverName';
  }

  @override
  String get adminDriverVehicleAssignedDriverEmpty => 'Sem motorista atribuído';

  @override
  String get adminDriverVehicleAssignSuccess => 'Atribuição guardada.';

  @override
  String get adminDriverVehicleAssignError =>
      'Não foi possível guardar a atribuição.';

  @override
  String get closeActionLabel => 'Fechar';

  @override
  String get adminUsersDeleteAction => 'Apagar utilizador';

  @override
  String get adminUsersDeleteTitle => 'Apagar utilizador';

  @override
  String get adminUsersDeleteDescription =>
      'Este utilizador será removido da autenticação e do Firestore. Esta ação não pode ser revertida.';

  @override
  String get adminUsersDeleteCancel => 'Cancelar';

  @override
  String get adminUsersDeleteConfirm => 'Apagar';

  @override
  String get adminUsersDeleteSuccess => 'Utilizador apagado.';

  @override
  String get adminTransportTypesTitle => 'Tipos de transporte';

  @override
  String get adminTransportTypesDescription =>
      'Crie e faça gestão dos tipos disponíveis.';

  @override
  String get adminTransportTypesHeadline => 'Tipos de transporte';

  @override
  String get adminTransportTypesPrimaryAction => 'Adicionar tipo';

  @override
  String get adminTransportTypesListTitle => 'Tipos registados';

  @override
  String get adminTransportTypesEmptyTitle => 'Sem tipos registados.';

  @override
  String get adminTransportTypesEmptyDescription =>
      'Adicione o primeiro tipo de transporte.';

  @override
  String get adminTransportTypesLoadingMessage => 'A carregar tipos...';

  @override
  String get adminTransportTypesLoadErrorTitle =>
      'Não foi possível carregar os tipos.';

  @override
  String get adminTransportTypesLoadErrorAction => 'Tentar novamente';

  @override
  String get adminTransportTypesCreateTitle => 'Novo tipo de transporte';

  @override
  String get adminTransportTypesEditTitle => 'Editar tipo de transporte';

  @override
  String get adminTransportTypesIdLabel => 'Identificador';

  @override
  String get adminTransportTypesNameLabel => 'Nome';

  @override
  String get adminTransportTypesDescriptionLabel => 'Descrição';

  @override
  String get adminTransportTypesMultiplierLabel => 'Tarifa base inicial';

  @override
  String get adminTransportTypesBaseFareLabel => 'Tarifa base';

  @override
  String get adminTransportTypesCreateAction => 'Criar tipo';

  @override
  String get adminTransportTypesEditAction => 'Guardar alterações';

  @override
  String get adminTransportTypesEditCardAction => 'Editar';

  @override
  String get adminTransportTypesRetryAction => 'Tentar novamente';

  @override
  String get adminTransportTypesMissingFieldsError =>
      'Preencha os campos obrigatórios.';

  @override
  String get adminTransportTypesRequestFailedError =>
      'Não foi possível guardar. Tente novamente.';

  @override
  String get adminTransportTypesCreateSuccess => 'Tipo criado com sucesso.';

  @override
  String get adminTransportTypesUpdateSuccess => 'Tipo atualizado com sucesso.';

  @override
  String adminTransportTypesUpdateBackfillPartial(
    Object updatedVehicles,
    Object matchedVehicles,
  ) {
    return 'Tipo atualizado. Viaturas atualizadas: $updatedVehicles/$matchedVehicles.';
  }

  @override
  String get clientPostChargeExtensionActionErrorSnack =>
      'Não foi possível atualizar o prolongamento. Tenta novamente.';

  @override
  String get clientPostChargeExtensionRequestSubmittedSnack =>
      'Pedido de prolongamento enviado ao motorista.';

  @override
  String get clientPostChargeExtensionClosedSnack => 'Prolongamento encerrado.';

  @override
  String get clientPostChargeExtensionEndEarlySubmittedSnack =>
      'Pedido de término enviado. A aplicar cobrança.';

  @override
  String get clientPostChargeExtensionCardTitle =>
      'Prolongamento após cobrança';

  @override
  String get clientPostChargeExtensionSyncErrorDescription =>
      'Não foi possível sincronizar o estado do prolongamento.';

  @override
  String get clientPostChargeExtensionUpdating => 'A atualizar prolongamento…';

  @override
  String get clientPostChargeExtensionClientPromptDescription =>
      'A viagem já foi cobrada. Queres prolongar por mais tempo?';

  @override
  String clientPostChargeExtensionPresetMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String get clientPostChargeExtensionOneHourLabel => '1 h';

  @override
  String clientPostChargeExtensionEstimateForDuration(
    Object durationLabel,
    Object amountLabel,
  ) {
    return 'Estimativa para $durationLabel: $amountLabel';
  }

  @override
  String get clientPostChargeExtensionEstimateDisclaimer =>
      'A cobrança final depende do tempo efetivamente utilizado.';

  @override
  String get clientPostChargeExtensionCustomDurationAction => 'Outro tempo';

  @override
  String get clientPostChargeExtensionCloseAction => 'Não prolongar';

  @override
  String get clientPostChargeExtensionDriverPendingRequested =>
      'Pedido enviado ao motorista.';

  @override
  String clientPostChargeExtensionDriverPendingRequestedWithMinutes(
    Object minutes,
  ) {
    return 'Pedido enviado ao motorista para $minutes minutos.';
  }

  @override
  String get clientPostChargeExtensionDriverPendingCountdownPrefix =>
      'Resposta em';

  @override
  String get clientPostChargeExtensionCountdownExpiring => 'A expirar…';

  @override
  String get clientPostChargeExtensionCancelRequestAction => 'Cancelar pedido';

  @override
  String get clientPostChargeExtensionActiveDescription =>
      'Prolongamento ativo.';

  @override
  String clientPostChargeExtensionActiveDescriptionWithMinutes(Object minutes) {
    return 'Prolongamento ativo ($minutes min).';
  }

  @override
  String get clientPostChargeExtensionDriverBusyHint =>
      'O motorista fica indisponível para novas viagens durante este ciclo.';

  @override
  String get clientPostChargeExtensionActiveCountdownPrefix => 'Termina em';

  @override
  String get clientPostChargeExtensionCountdownClosingCycle =>
      'A fechar ciclo…';

  @override
  String get clientPostChargeExtensionEndNowAction => 'Terminar agora';

  @override
  String get clientPostChargeExtensionChargeApplyingDescription =>
      'A aplicar cobrança do prolongamento. Aguarda um momento.';

  @override
  String get clientPostChargeExtensionClosedDescription =>
      'O prolongamento foi encerrado.';

  @override
  String get clientPostChargeExtensionStatusClientPrompt =>
      'Escolha do cliente';

  @override
  String get clientPostChargeExtensionStatusDriverPending =>
      'À espera do motorista';

  @override
  String get clientPostChargeExtensionStatusActive => 'Ativo';

  @override
  String get clientPostChargeExtensionStatusChargeApplying => 'A cobrar';

  @override
  String get clientPostChargeExtensionStatusClosed => 'Encerrado';

  @override
  String get clientPostChargeExtensionCustomDialogTitle => 'Outro tempo';

  @override
  String get clientPostChargeExtensionCustomDialogFieldLabel => 'Minutos';

  @override
  String get clientPostChargeExtensionCustomDialogFieldHint => 'Entre 15 e 60';

  @override
  String get clientPostChargeExtensionCustomDialogCancel => 'Cancelar';

  @override
  String get clientPostChargeExtensionCustomDialogSubmit => 'Pedir';

  @override
  String get clientPostChargeExtensionInvalidDurationRange =>
      'Indica um valor entre 15 e 60 minutos.';

  @override
  String clientPostChargeExtensionLastChargeSummary(
    Object amountLabel,
    Object billedMinutes,
  ) {
    return 'Último ciclo cobrado: $amountLabel · $billedMinutes min faturados.';
  }

  @override
  String get driverPostChargeExtensionActionErrorSnack =>
      'Não foi possível responder ao prolongamento. Tenta novamente.';

  @override
  String get driverPostChargeExtensionAcceptedSnack => 'Prolongamento aceite.';

  @override
  String get driverPostChargeExtensionDeclinedSnack =>
      'Prolongamento recusado.';

  @override
  String get driverPostChargeExtensionSyncError =>
      'Não foi possível sincronizar o prolongamento pós-cobrança.';

  @override
  String get driverPostChargeExtensionCardTitle => 'Prolongamento pós-cobrança';

  @override
  String get driverPostChargeExtensionUpdating => 'A atualizar resposta…';

  @override
  String get driverPostChargeExtensionPendingDescription =>
      'O cliente pediu prolongamento.';

  @override
  String driverPostChargeExtensionPendingDescriptionWithMinutes(
    Object minutes,
  ) {
    return 'O cliente pediu prolongamento por $minutes minutos.';
  }

  @override
  String get driverPostChargeExtensionPendingCountdownPrefix => 'Responder em';

  @override
  String get driverPostChargeExtensionCountdownExpiring => 'A expirar…';

  @override
  String get driverPostChargeExtensionDeclineAction => 'Recusar';

  @override
  String get driverPostChargeExtensionAcceptAction => 'Aceitar';

  @override
  String get driverPostChargeExtensionActiveDescription =>
      'Prolongamento ativo. Continuas indisponível para novas viagens.';

  @override
  String driverPostChargeExtensionActiveDescriptionWithMinutes(Object minutes) {
    return 'Prolongamento ativo por $minutes minutos. Continuas indisponível para novas viagens.';
  }

  @override
  String get driverPostChargeExtensionActiveCountdownPrefix => 'Termina em';

  @override
  String get driverPostChargeExtensionCountdownClosingCycle =>
      'A fechar ciclo…';

  @override
  String get driverPostChargeExtensionChargeApplyingDescription =>
      'A finalizar o ciclo e a aplicar cobrança ao cliente.';

  @override
  String get driverPostChargeExtensionClientPromptDescription =>
      'À espera da decisão do cliente para novo prolongamento.';

  @override
  String get driverPostChargeExtensionClosedDescription =>
      'Prolongamento encerrado.';

  @override
  String get driverPostChargeExtensionStatusClientPrompt => 'Cliente';

  @override
  String get driverPostChargeExtensionStatusDriverPending => 'Pedido pendente';

  @override
  String get driverPostChargeExtensionStatusActive => 'Ativo';

  @override
  String get driverPostChargeExtensionStatusChargeApplying => 'A cobrar';

  @override
  String get driverPostChargeExtensionStatusClosed => 'Encerrado';

  @override
  String get clientPostChargeExtensionClosedFallback =>
      'O prolongamento foi atualizado.';

  @override
  String get driverPostChargeExtensionClosedFallback =>
      'O prolongamento pós-cobrança foi atualizado.';

  @override
  String get clientPostChargeExtensionTerminalSyncFallback =>
      'O prolongamento foi encerrado ou atualizado. Verifica o estado mais recente.';

  @override
  String get driverPostChargeExtensionTerminalSyncFallback =>
      'O prolongamento pós-cobrança foi encerrado ou atualizado. Verifica o estado mais recente.';

  @override
  String get clientPostChargeExtensionClosedReasonClientClosed =>
      'Prolongamento encerrado a teu pedido.';

  @override
  String get clientPostChargeExtensionClosedReasonDeclinedByDriver =>
      'O motorista recusou o prolongamento.';

  @override
  String get clientPostChargeExtensionClosedReasonDriverUnavailable =>
      'O motorista ficou indisponível para prolongar a viagem.';

  @override
  String get clientPostChargeExtensionClosedReasonDriverNoResponseTimeout =>
      'O motorista não respondeu a tempo ao pedido de prolongamento.';

  @override
  String get clientPostChargeExtensionClosedReasonChargeFailed =>
      'Não foi possível cobrar o prolongamento.';

  @override
  String get clientPostChargeExtensionClosedReasonMaxCycles =>
      'Atingiste o número máximo de prolongamentos para esta viagem.';

  @override
  String get driverPostChargeExtensionClosedReasonClientClosed =>
      'O cliente decidiu não continuar com o prolongamento.';

  @override
  String get driverPostChargeExtensionClosedReasonDeclinedByDriver =>
      'Recusaste o pedido de prolongamento.';

  @override
  String get driverPostChargeExtensionClosedReasonDriverUnavailable =>
      'O prolongamento foi encerrado porque o motorista estava indisponível.';

  @override
  String get driverPostChargeExtensionClosedReasonDriverNoResponseTimeout =>
      'O pedido de prolongamento expirou por falta de resposta do motorista.';

  @override
  String get driverPostChargeExtensionClosedReasonChargeFailed =>
      'O prolongamento foi encerrado porque a cobrança falhou.';

  @override
  String get driverPostChargeExtensionClosedReasonMaxCycles =>
      'O prolongamento foi encerrado por atingir o limite de ciclos.';

  @override
  String get postChargeExtensionErrorCodeCreditLimit =>
      'Limite de crédito excedido para cobrar o prolongamento.';

  @override
  String get postChargeExtensionErrorCodeInvalidState =>
      'O prolongamento já não estava num estado válido.';

  @override
  String get postChargeExtensionErrorCodeNotOwner =>
      'A ação não pertence ao utilizador autenticado.';

  @override
  String get postChargeExtensionErrorCodeRoleMismatch =>
      'O perfil autenticado não tem permissão para esta ação.';

  @override
  String get postChargeExtensionErrorCodeAlreadyProcessed =>
      'A ação já tinha sido processada.';

  @override
  String get postChargeExtensionErrorCodeDurationOutOfRange =>
      'A duração pedida está fora do intervalo permitido.';

  @override
  String get postChargeExtensionErrorCodeDriverUnavailable =>
      'O motorista ficou indisponível.';

  @override
  String get postChargeExtensionErrorCodeDriverNoResponseTimeout =>
      'O tempo para resposta do motorista expirou.';

  @override
  String get postChargeExtensionErrorCodePaymentInternal =>
      'Ocorreu um erro interno ao aplicar a cobrança.';

  @override
  String get postChargeExtensionErrorCodeValidationFailed =>
      'Os dados do prolongamento falharam validação.';

  @override
  String get driverPostChargeExtensionDriverStatusLoading =>
      'A sincronizar estado do motorista…';

  @override
  String get driverPostChargeExtensionDriverStatusError =>
      'Estado do motorista indisponível.';

  @override
  String get driverPostChargeExtensionDriverStatusAvailable =>
      'Estado do motorista: disponível.';

  @override
  String get driverPostChargeExtensionDriverStatusBusyThisTrip =>
      'Estado do motorista: ocupado neste prolongamento.';

  @override
  String get driverPostChargeExtensionDriverStatusBusyOtherTrip =>
      'Estado do motorista: ocupado noutro serviço.';

  @override
  String get driverPostChargeExtensionAcceptBlockedBusyOtherTripHint =>
      'Atualiza o estado antes de aceitar. Se continuar ocupado noutro serviço, o pedido será recusado.';

  @override
  String get driverPostChargeExtensionRefreshDriverStatusAction =>
      'Atualizar estado';

  @override
  String get placeSelectionRecentFilter => 'Recentes';

  @override
  String get placeSelectionFavoritesFilter => 'Favoritos';

  @override
  String get placeSelectionFavoritesEmptyMessage =>
      'Sem favoritos. Toque na estrela para guardar destinos.';

  @override
  String get placeSelectionFavoriteAddAction => 'Adicionar aos favoritos';

  @override
  String get placeSelectionFavoriteRemoveAction => 'Remover dos favoritos';

  @override
  String get listFiltersMoreAction => 'Mais filtros';

  @override
  String get listFiltersClearAction => 'Limpar';

  @override
  String get listFiltersResetAction => 'Repor filtros';

  @override
  String get listFiltersAdjustAction => 'Ajustar filtros';

  @override
  String get listFiltersApplyAction => 'Aplicar';

  @override
  String get listFiltersSortNewest => 'Mais recentes';

  @override
  String get listFiltersSortOldest => 'Mais antigas';

  @override
  String get listFiltersSortNearest => 'Mais próximas';

  @override
  String get listFiltersSortAlphabetical => 'A-Z';

  @override
  String get listFiltersSortReverseAlphabetical => 'Z-A';

  @override
  String get listFiltersSortHighestBalance => 'Maior saldo';

  @override
  String get listFiltersSortLowestBalance => 'Menor saldo';

  @override
  String get listFiltersDateRange => 'Intervalo de datas';

  @override
  String get listFiltersNoResultsTitle => 'Sem resultados';

  @override
  String get listFiltersNoResultsDescription =>
      'Ajuste os filtros para encontrar resultados.';

  @override
  String get listFiltersNoAdvancedFilters => 'Sem filtros avançados ativos.';

  @override
  String get listFiltersLoadMoreAction => 'Carregar mais';

  @override
  String get listFiltersSearchClientTripsHint =>
      'Pesquisar por viagem, destino ou motorista';

  @override
  String get listFiltersSearchDriverTripsHint =>
      'Pesquisar por viagem, cliente ou percurso';

  @override
  String get listFiltersSearchManagerTripsHint =>
      'Pesquisar por viagem, cliente, motorista ou percurso';

  @override
  String get listFiltersSearchReservationsHint =>
      'Pesquisar por reserva, destino ou série';

  @override
  String get listFiltersSearchAdminUsersHint =>
      'Pesquisar por nome, email, telefone ou ID';

  @override
  String get listFiltersSearchAdminFleetHint =>
      'Pesquisar por matrícula, modelo ou motorista';

  @override
  String get listFiltersSearchAdminBalancesHint =>
      'Pesquisar por cliente, telefone, email ou ID';

  @override
  String get listFiltersScopeAll => 'Todas';

  @override
  String get listFiltersScopeUpcoming => 'Próximas';

  @override
  String get listFiltersScopePast => 'Passadas';

  @override
  String get listFiltersClearDateRangeAction => 'Limpar intervalo';

  @override
  String get listFiltersStatusLabel => 'Estado';

  @override
  String get listFiltersAssignmentLabel => 'Atribuição';

  @override
  String get listFiltersAssignmentAssigned => 'Com atribuição';

  @override
  String get listFiltersAssignmentUnassigned => 'Sem atribuição';

  @override
  String get listFiltersDebtNegative => 'Saldo negativo';

  @override
  String get listFiltersDebtOverLimit => 'No limite';

  @override
  String get listFiltersWeekdayLabel => 'Dia da semana';

  @override
  String get adminReportsSortHighestCost => 'Maior custo';

  @override
  String get adminReportsSortMostTrips => 'Mais viagens';

  @override
  String get adminReportsSortLongestDuration => 'Maior duração';

  @override
  String get adminReportsSortAlphabetical => 'Ordem alfabética';

  @override
  String get identityReferenceLabel => 'Referência';

  @override
  String get tripParticipantUnavailable => 'Indisponível';

  @override
  String get tripParticipantsSectionTitle => 'Participantes';

  @override
  String get tripParticipantClientLabel => 'Cliente';

  @override
  String get tripParticipantDriverLabel => 'Motorista';

  @override
  String get tripParticipantVehicleLabel => 'Viatura';

  @override
  String get technicalDetailsTitle => 'Detalhes técnicos';

  @override
  String get technicalDetailsCopyTooltip => 'Copiar';

  @override
  String get technicalDetailsCopiedMessage => 'Valor copiado.';

  @override
  String get technicalDetailsTripIdLabel => 'Trip ID';

  @override
  String get technicalDetailsClientIdLabel => 'Client ID';

  @override
  String get technicalDetailsDriverIdLabel => 'Driver ID';

  @override
  String get technicalDetailsVehicleIdLabel => 'Vehicle ID';

  @override
  String get technicalDetailsUpdatedByLabel => 'Atualizado por';

  @override
  String get technicalDetailsAuditEntryIdLabel => 'Audit ID';

  @override
  String get technicalDetailsAdminIdLabel => 'Admin ID';

  @override
  String get technicalDetailsAuditSubjectRawLabel => 'Subject bruto';

  @override
  String get managerTripDetailTitle => 'Detalhe operacional';

  @override
  String get managerTripTitleFallback => 'Viagem';

  @override
  String get managerTripStatusUpdatedAtLabel => 'Estado atualizado';

  @override
  String get managerSupportStatusFieldLabel => 'Estado de suporte';

  @override
  String get managerSupportStatusFieldRequired =>
      'Selecione um estado de suporte.';

  @override
  String get managerSupportStatusOpen => 'Aberto';

  @override
  String get managerSupportStatusInAnalysis => 'Em análise';

  @override
  String get managerSupportStatusWaitingClient => 'A aguardar cliente';

  @override
  String get managerSupportStatusResolved => 'Resolvido';

  @override
  String get managerSupportStatusEscalated => 'Escalado';

  @override
  String get managerSupportStatusNotDefined => 'Não definido';

  @override
  String managerSupportStatusLegacy(Object rawValue) {
    return 'Legacy: $rawValue';
  }

  @override
  String managerSupportStatusLegacyNeedsSelection(Object rawValue) {
    return 'Valor legado \"$rawValue\" fora da política. Selecione um estado válido para guardar.';
  }

  @override
  String get managerSupportCancelNotAvailableInCurrentState =>
      'Cancelamento indisponível no estado atual.';

  @override
  String get adminAuditSubjectTripLabel => 'Viagem';

  @override
  String get adminAuditSubjectClientLabel => 'Cliente';

  @override
  String get adminAuditSubjectTariffLabel => 'Tarifário';

  @override
  String get settingsChangePasswordAction => 'Mudar palavra-passe';

  @override
  String get changePasswordSubtitle =>
      'Confirme a palavra-passe atual e defina uma nova palavra-passe segura.';

  @override
  String get changePasswordCurrentPasswordLabel => 'Palavra-passe atual';

  @override
  String get changePasswordNewPasswordLabel => 'Nova palavra-passe';

  @override
  String get changePasswordConfirmPasswordLabel =>
      'Confirmar nova palavra-passe';

  @override
  String get changePasswordSubmitAction => 'Guardar nova palavra-passe';

  @override
  String get changePasswordLoading => 'A guardar…';

  @override
  String get changePasswordSuccessMessage =>
      'Palavra-passe atualizada com sucesso.';

  @override
  String get changePasswordMissingFieldsError =>
      'Preencha todos os campos obrigatórios.';

  @override
  String changePasswordMinLengthError(int minLength) {
    return 'A nova palavra-passe deve ter pelo menos $minLength caracteres.';
  }

  @override
  String get changePasswordMismatchError =>
      'A confirmação da palavra-passe não coincide.';

  @override
  String get changePasswordWrongCurrentPasswordError =>
      'A palavra-passe atual está incorreta.';

  @override
  String get changePasswordWeakPasswordError =>
      'A nova palavra-passe não cumpre a política de segurança.';

  @override
  String get changePasswordRequiresRecentLoginError =>
      'Para continuar, confirme novamente a palavra-passe atual.';

  @override
  String get changePasswordProviderUnsupportedError =>
      'Esta conta não suporta alteração de palavra-passe neste fluxo.';

  @override
  String get changePasswordGenericError =>
      'Não foi possível alterar a palavra-passe. Tente novamente.';

  @override
  String get forgotPasswordConfirmTitle => 'Confirmar pedido de ajuda';

  @override
  String get forgotPasswordConfirmMessage =>
      'Tem a certeza? Vamos notificar a equipa operacional.';

  @override
  String get forgotPasswordConfirmAction => 'Pedir ajuda';

  @override
  String get forgotPasswordSubmitHelp => 'Pedir ajuda';

  @override
  String get forgotPasswordLoadingHelp => 'A enviar pedido…';

  @override
  String get forgotPasswordRequestSentSupportNoticeWithoutPhone =>
      'Pedido enviado. Dirija-se ao balcão para recuperar o acesso.';

  @override
  String forgotPasswordRequestSentSupportNoticeWithPhone(Object supportPhone) {
    return 'Pedido enviado. Dirija-se ao balcão ou contacte o número $supportPhone.';
  }

  @override
  String get adminSupportRequestsTitle => 'Tickets de suporte';

  @override
  String get adminSupportRequestsDescription =>
      'Acompanhar pedidos de suporte abertos pelos utilizadores.';

  @override
  String get adminSupportSettingsTitle => 'Contacto de suporte';

  @override
  String get adminSupportSettingsDescription =>
      'Definir o número oficial de contacto usado no fluxo de recuperação de palavra-passe.';

  @override
  String get adminSupportSettingsHeadline =>
      'Configuração de contacto de suporte';

  @override
  String get adminSupportSettingsLoadError =>
      'Não foi possível carregar a configuração de suporte.';

  @override
  String get adminSupportSettingsPhoneLabel => 'Número de suporte';

  @override
  String get adminSupportSettingsPhoneRequiredError =>
      'Introduza o número de suporte.';

  @override
  String get adminSupportSettingsPhoneInvalidError =>
      'Introduza um número de telefone válido.';

  @override
  String get adminSupportSettingsSaveAction => 'Guardar número';

  @override
  String get adminSupportSettingsSaving => 'A guardar…';

  @override
  String get adminSupportSettingsSaveSuccess =>
      'Número de suporte atualizado com sucesso.';

  @override
  String get adminSupportSettingsSaveError =>
      'Não foi possível guardar o número de suporte.';

  @override
  String get adminSupportSettingsMissingAdminError =>
      'Não foi possível identificar o utilizador autenticado para guardar a configuração.';

  @override
  String get adminSupportSettingsLastUpdatedUnknown =>
      'Última atualização indisponível.';

  @override
  String adminSupportSettingsLastUpdated(Object updatedAt, Object updatedBy) {
    return 'Última atualização: $updatedAt por $updatedBy.';
  }

  @override
  String get supportRequestsTitle => 'Tickets de suporte';

  @override
  String get supportRequestsEmptyState => 'Sem tickets de suporte pendentes.';

  @override
  String get supportRequestsLoadError =>
      'Não foi possível carregar os tickets de suporte.';

  @override
  String get supportRequestsResolveAction => 'Marcar como resolvido';

  @override
  String get supportRequestsResolving => 'A resolver…';

  @override
  String get supportRequestsResolveSuccess => 'Pedido marcado como resolvido.';

  @override
  String get supportRequestsResolveError =>
      'Não foi possível resolver o pedido.';

  @override
  String get supportRequestsStatusOpen => 'Aberto';

  @override
  String get supportRequestsStatusResolved => 'Resolvido';

  @override
  String get supportRequestsStatusUnknown => 'Estado desconhecido';

  @override
  String get supportRequestsUnknownUser => 'Utilizador sem identificação';

  @override
  String get supportRequestsUnknownRole => 'Papel desconhecido';

  @override
  String get supportRequestsUnknownDate => 'Data indisponível';

  @override
  String supportRequestsReference(Object value) {
    return 'Referência $value';
  }

  @override
  String supportRequestsCardSubtitle(Object role, Object requestedAt) {
    return '$role · pedido em $requestedAt';
  }

  @override
  String get adminUsersPasswordHelpOpenLabel => 'Pedido de password';

  @override
  String get adminUsersPasswordHelpResolvedLabel => 'Pedido resolvido';

  @override
  String get adminStatusMissingConfigSupportPhone =>
      'Número de suporte não configurado';

  @override
  String get adminStatusMissingConfigCtaSupportPhone =>
      'Configurar contacto de suporte';

  @override
  String get managerNoPermissionTitle => 'Sem acesso ao módulo';

  @override
  String get managerNoPermissionDescription =>
      'Não tem permissões para aceder a esta área. Atualize as permissões ou contacte um administrador.';

  @override
  String get managerPermissionsRefreshAction => 'Atualizar permissões';

  @override
  String get managerPermissionsUnconfiguredDescription =>
      'As permissões deste manager ainda não foram configuradas. Peça ao administrador para aplicar um preset e volte a atualizar.';

  @override
  String get adminManagerPermissionsTitle => 'Permissões de managers';

  @override
  String get adminManagerPermissionsDescription =>
      'Defina, por manager, os módulos e ações operacionais permitidos.';

  @override
  String get adminManagerPermissionsHeadline =>
      'Configuração operacional de permissões';

  @override
  String get adminManagerPermissionsEmpty =>
      'Sem managers disponíveis para configuração.';

  @override
  String get adminManagerPermissionsLoadError =>
      'Não foi possível carregar os managers para configuração de permissões.';

  @override
  String get adminManagerPermissionsNeverUpdated => 'Nunca atualizado';

  @override
  String get adminManagerPermissionsUnknownActor => 'ator desconhecido';

  @override
  String adminManagerPermissionsUpdatedBy(Object updatedAt, Object updatedBy) {
    return 'Atualizado em $updatedAt por $updatedBy';
  }

  @override
  String get adminManagerPermissionsPresetReadOnly => 'Aplicar preset leitura';

  @override
  String get adminManagerPermissionsPresetOperational =>
      'Aplicar preset operacional';

  @override
  String get adminManagerPermissionsSaveAction => 'Guardar permissões';

  @override
  String get adminManagerPermissionsSaveSuccess =>
      'Permissões do manager atualizadas com sucesso.';

  @override
  String get adminManagerPermissionsSaveError =>
      'Não foi possível guardar as permissões do manager.';

  @override
  String get adminManagerPermissionsBulkApplied =>
      'Preset operacional aplicado aos managers não configurados.';

  @override
  String get adminManagerPermissionsConfigured => 'Configurado';

  @override
  String get adminManagerPermissionsUnconfigured => 'Não configurado';

  @override
  String adminManagerPermissionsUnconfiguredCount(Object count) {
    return '$count manager(s) sem configuração de permissões.';
  }

  @override
  String get adminManagerPermissionsApplyOperationalToPending =>
      'Aplicar preset operacional aos não configurados';

  @override
  String get managerPermissionViewTrips => 'Ver viagens';

  @override
  String get managerPermissionViewReports => 'Ver relatórios';

  @override
  String get managerPermissionViewAudit => 'Ver auditoria';

  @override
  String get managerPermissionViewDrivers => 'Ver motoristas';

  @override
  String get managerPermissionViewClients => 'Ver clientes';

  @override
  String get managerPermissionViewSupportRequests => 'Ver pedidos de suporte';

  @override
  String get managerPermissionCancelTripBySupport =>
      'Cancelar viagem por suporte';

  @override
  String get managerPermissionUpdateTripSupport =>
      'Atualizar suporte da viagem';

  @override
  String get managerPermissionResolvePasswordHelpRequest =>
      'Resolver pedidos de password';

  @override
  String get managerPermissionManageEvents => 'Gerir eventos';

  @override
  String get managerPermissionAssignVehicleToDriver => 'Atribuir viatura';

  @override
  String get managerPermissionEditDriverStatus => 'Editar estado do motorista';

  @override
  String get retryAction => 'Tentar novamente';

  @override
  String get clientTripsLoadingTitle => 'A carregar histórico';

  @override
  String get clientTripsLoadingMessage =>
      'A preparar as suas viagens mais recentes.';

  @override
  String get clientTripsEmptyAction => 'Pedir viagem';

  @override
  String get clientTripsLoadingMoreMessage => 'A carregar mais viagens...';

  @override
  String get clientTripsMissingClientError =>
      'Não foi possível obter o cliente autenticado.';

  @override
  String get clientTripsLoadError => 'Não foi possível carregar as viagens.';

  @override
  String get commonEditAction => 'Editar';

  @override
  String get commonCancelAction => 'Cancelar';

  @override
  String get reservationStatusScheduled => 'Agendada';

  @override
  String get reservationStatusPending => 'Pendente';

  @override
  String get reservationStatusConfirmed => 'Confirmada';

  @override
  String get reservationStatusCancelled => 'Cancelada';

  @override
  String get reservationStatusFailed => 'Falhada';

  @override
  String get reservationStatusCompleted => 'Concluída';

  @override
  String get weekdayMondayShort => 'Seg';

  @override
  String get weekdayTuesdayShort => 'Ter';

  @override
  String get weekdayWednesdayShort => 'Qua';

  @override
  String get weekdayThursdayShort => 'Qui';

  @override
  String get weekdayFridayShort => 'Sex';

  @override
  String get weekdaySaturdayShort => 'Sáb';

  @override
  String get weekdaySundayShort => 'Dom';

  @override
  String get weekdayMondayLong => 'Segunda';

  @override
  String get weekdayTuesdayLong => 'Terça';

  @override
  String get weekdayWednesdayLong => 'Quarta';

  @override
  String get weekdayThursdayLong => 'Quinta';

  @override
  String get weekdayFridayLong => 'Sexta';

  @override
  String get weekdaySaturdayLong => 'Sábado';

  @override
  String get weekdaySundayLong => 'Domingo';

  @override
  String get placeSelectionLoadingDetails => 'A obter detalhes do local...';

  @override
  String get placeSelectionPickupPermissionRationale =>
      'Precisamos da localização para sugerir a recolha. Escreve a morada manualmente.';

  @override
  String get placeSelectionCurrentLocationError =>
      'Não foi possível obter a localização atual.';

  @override
  String get placeSelectionPickupSuggestionsError =>
      'Não foi possível obter sugestões de recolha.';

  @override
  String get placeSelectionPickupSelectedPlaceError =>
      'Não foi possível obter a recolha selecionada.';

  @override
  String get placeSelectionPickupMapUpdateError =>
      'Não foi possível atualizar a recolha no mapa.';

  @override
  String get placeSelectionDestinationSuggestionsError =>
      'Não foi possível obter sugestões de destino.';

  @override
  String get placeSelectionDestinationSelectedPlaceError =>
      'Não foi possível obter o destino selecionado.';

  @override
  String get placeSelectionDestinationMapUpdateError =>
      'Não foi possível atualizar o destino no mapa.';

  @override
  String get transportTypeLoadFailed =>
      'Não foi possível carregar tipos de transporte.';

  @override
  String get transportTypeStandardDescription =>
      'Viagens do dia a dia com conforto.';

  @override
  String get transportTypeXlVanDescription =>
      'Mais espaço para grupos ou bagagem.';

  @override
  String get transportTypePremiumDescription =>
      'Conforto extra e prioridade no serviço.';

  @override
  String transportTypeFallbackDescription(Object typeName) {
    return '$typeName disponível para esta viagem.';
  }

  @override
  String get transportTypeEmptyTitle => 'Ainda não há tipos disponíveis.';

  @override
  String get transportTypeEmptyDescription =>
      'Vamos continuar com o modo standard.';

  @override
  String transportTypeFallbackContinueWith(Object typeName) {
    return 'Vamos continuar com $typeName.';
  }

  @override
  String get operationalReservationsTitle => 'Reservas operacionais';

  @override
  String get operationalReservationsDescription =>
      'Agende viagens futuras para clientes e atribua um motorista.';

  @override
  String get operationalReservationsCreateAction => 'Nova reserva';

  @override
  String get operationalReservationsEmptyTitle =>
      'Sem reservas operacionais futuras.';

  @override
  String get operationalReservationsEmptyDescription =>
      'As reservas agendadas pela equipa interna vão aparecer aqui.';

  @override
  String get operationalReservationsLoadError =>
      'Não foi possível carregar as reservas operacionais.';

  @override
  String get operationalReservationsCancelDialogTitle => 'Cancelar reserva?';

  @override
  String get operationalReservationsCancelDialogDescription =>
      'A reserva será cancelada e deixará de poder ativar uma viagem.';

  @override
  String get operationalReservationsCancelAction => 'Cancelar reserva';

  @override
  String get operationalReservationsCancelled => 'Reserva cancelada.';

  @override
  String get operationalReservationsCancelError =>
      'Não foi possível cancelar a reserva.';

  @override
  String get operationalReservationsEditAction => 'Editar';

  @override
  String get operationalReservationsFormCreateTitle =>
      'Nova reserva operacional';

  @override
  String get operationalReservationsFormEditTitle =>
      'Editar reserva operacional';

  @override
  String get operationalReservationsClientLabel => 'Cliente';

  @override
  String get operationalReservationsDriverLabel => 'Motorista';

  @override
  String get operationalReservationsScheduledAtLabel => 'Data e hora';

  @override
  String get operationalReservationsPickupLabel => 'Recolha';

  @override
  String get operationalReservationsDestinationLabel => 'Destino';

  @override
  String get operationalReservationsTransportTypeLabel => 'Tipo de transporte';

  @override
  String get operationalReservationsRequiredFieldError =>
      'Preencha todos os campos obrigatórios.';

  @override
  String get operationalReservationsAssignmentUnavailable =>
      'O motorista selecionado não está disponível para este horário.';

  @override
  String get operationalReservationsSaveError =>
      'Não foi possível guardar a reserva.';

  @override
  String get operationalReservationsPickPlace => 'Selecionar local';

  @override
  String get managerHomeTitle => 'Operações';

  @override
  String get managerHomeHeadline => 'Centro Operacional';

  @override
  String get managerHomeDescription =>
      'Acesso rápido a suporte de viagens e gestão operacional de motoristas.';

  @override
  String get managerHomeModulesTitle => 'Módulos';

  @override
  String get managerHomeModuleChatsTitle => 'Chats de viagem';

  @override
  String get managerHomeModuleChatsDescription =>
      'Inbox operacional para chats de viagens.';

  @override
  String get managerHomeModuleTripsTitle => 'Viagens Operacionais';

  @override
  String get managerHomeModuleTripsDescription =>
      'Acompanhe viagens e execute ações de suporte.';

  @override
  String get managerHomeModuleSupportRequestsTitle => 'Tickets de suporte';

  @override
  String get managerHomeModuleSupportRequestsDescription =>
      'Resolva pedidos operacionais de recuperação de acesso.';

  @override
  String get managerHomeModuleDriversTitle => 'Motoristas';

  @override
  String get managerHomeModuleDriversDescription =>
      'Gerir estado operacional e atribuições de viaturas.';

  @override
  String get managerDriversListTitle => 'Lista de motoristas';

  @override
  String get managerDriversEmptyTitle => 'Sem motoristas para apresentar.';

  @override
  String get managerDriversEmptyDescription =>
      'Quando existirem motoristas configurados, aparecem aqui para gestão operacional.';

  @override
  String get managerHomeModuleReportsTitle => 'Relatórios';

  @override
  String get managerHomeModuleReportsDescription =>
      'Consultar indicadores operacionais com filtros.';

  @override
  String get managerHomeModuleAuditTitle => 'Auditoria';

  @override
  String get managerHomeModuleAuditDescription =>
      'Consultar ações administrativas auditáveis.';

  @override
  String get managerHomeModuleEventsTitle => 'Eventos';

  @override
  String get managerHomeModuleEventsDescription =>
      'Gerir alertas e eventos operacionais.';

  @override
  String get managerHomeModuleLockedNote => 'Bloqueado pelo administrador';

  @override
  String get managerHomeLockedModuleDialogTitle => 'Módulo bloqueado';

  @override
  String get managerHomeLockedModuleDialogMessage =>
      'Bloqueado pelo administrador. Contacte o administrador para desbloquear este módulo.';

  @override
  String get managerHomePermissionsPendingTitle => 'Permissões por configurar';

  @override
  String get managerHomeNoModulesTitle => 'Sem acesso a módulos';

  @override
  String get managerHomeNoModulesDescription =>
      'Todos os módulos operacionais estão bloqueados pelo administrador.';

  @override
  String get managerTripsTitle => 'Viagens Operacionais';

  @override
  String get managerTripsFilterOpen => 'Em curso';

  @override
  String get managerTripsFilterFinalized => 'Finalizadas';

  @override
  String get managerTripsFilterCancelled => 'Canceladas';

  @override
  String get managerTripsEmptyState =>
      'Sem viagens operacionais para apresentar.';

  @override
  String get managerTripsLoadError =>
      'Não foi possível carregar as viagens operacionais.';

  @override
  String get managerTripSupportStatusLabel => 'Estado suporte';

  @override
  String get managerTripNoteLabel => 'Nota';

  @override
  String get managerTripReasonLabel => 'Motivo';

  @override
  String get managerTripTechnicalCodeLabel => 'Código técnico';

  @override
  String get managerTripUnfulfilledReasonUnavailable => 'Indisponível.';

  @override
  String managerTripUnfulfilledNoLocationsWithinKm(Object km) {
    return 'Sem localizações de motoristas num raio de $km km.';
  }

  @override
  String managerTripUnfulfilledNoAvailableNearPickupWithinKm(Object km) {
    return 'Sem motoristas disponíveis perto da recolha num raio de $km km.';
  }

  @override
  String get managerTripUnfulfilledPickupMissing =>
      'Ponto de recolha inválido ou em falta.';

  @override
  String get managerTripUnfulfilledDestinationMissing =>
      'Destino inválido ou em falta.';

  @override
  String get managerTripUnfulfilledNoAvailableDriversStatus =>
      'Não existem motoristas disponíveis neste momento.';

  @override
  String get managerTripUnfulfilledNoVehicleAssignmentForNearbyDrivers =>
      'Os motoristas próximos não têm viatura atribuída.';

  @override
  String get managerTripUnfulfilledNearbyDriversBusy =>
      'Os motoristas próximos estão ocupados.';

  @override
  String get managerTripUnfulfilledNearbyDriversReservationConflict =>
      'Os motoristas próximos têm conflito com reservas.';

  @override
  String get managerTripUnfulfilledNearbyDriversReservedInBatch =>
      'Os motoristas próximos ficaram reservados noutra atribuição.';

  @override
  String get managerTripUnfulfilledNoAssignableCandidate =>
      'Não foi possível atribuir motorista e viatura elegíveis.';

  @override
  String get managerTripUnfulfilledNoEligibleCandidates =>
      'Não foram encontrados candidatos elegíveis para atribuição.';

  @override
  String get managerTripUnfulfilledDriverTimeout =>
      'O motorista atribuído não aceitou dentro do tempo limite.';

  @override
  String get managerTripUnfulfilledReasonUnknown =>
      'Sem motorista disponível (motivo operacional não mapeado).';

  @override
  String get driverBackgroundTrackingDisclosureTitle =>
      'Permitir localização em segundo plano';

  @override
  String get driverBackgroundTrackingDisclosureMessage =>
      'Durante uma viagem ativa, precisamos da tua localização em segundo plano para atualizar o cliente e a operação, mesmo com a app minimizada. Fora de viagem ativa, a app não usa localização em segundo plano.';

  @override
  String get driverBackgroundTrackingDisclosureContinue => 'Continuar';

  @override
  String get driverBackgroundTrackingDisclosureDismiss => 'Agora não';

  @override
  String get driverBackgroundTrackingDisabledTitle =>
      'Localização em segundo plano desativada';

  @override
  String get driverBackgroundTrackingDisabledMessage =>
      'Com a permissão atual, a viagem só é atualizada enquanto a app estiver aberta. Permita “Sempre” nas Definições para continuar a partilhar localização em segundo plano durante a viagem.';

  @override
  String get driverBackgroundTrackingPermissionMissingTitle =>
      'Localização do motorista desativada';

  @override
  String get driverBackgroundTrackingPermissionMissingMessage =>
      'Permite o acesso à localização para atualizar a viagem atual. Depois ativa a opção “Sempre” para continuar a partilhar localização em segundo plano com a app minimizada.';

  @override
  String get driverBackgroundTrackingPermissionAction => 'Permitir localização';

  @override
  String get driverBackgroundTrackingOpenSettingsAction => 'Abrir Definições';

  @override
  String get saveActionLabel => 'Guardar';

  @override
  String get saveSuccessLabel => 'Alterações guardadas.';

  @override
  String get saveErrorLabel => 'Não foi possível guardar as alterações.';

  @override
  String get retryActionLabel => 'Tentar novamente';

  @override
  String get tripPackageManagementTitle => 'Pacotes de viagem';

  @override
  String get tripPackageManagementDescription =>
      'Crie e mantenha pacotes pré-pagos com destino, preço fixo e reserva operacional imediata.';

  @override
  String get tripPackageManagementHeadline => 'Catálogo de pacotes';

  @override
  String get tripPackageManagementCreateAction => 'Criar pacote';

  @override
  String get tripPackageManagementEditAction => 'Editar pacote';

  @override
  String get tripPackageManagementPhotoAction => 'Escolher fotografia';

  @override
  String get tripPackageManagementNameLabel => 'Nome do pacote';

  @override
  String get tripPackageManagementNameError =>
      'Introduza um nome com pelo menos 3 caracteres.';

  @override
  String get tripPackageManagementDescriptionLabel => 'Descrição';

  @override
  String get tripPackageManagementDescriptionError =>
      'Introduza uma descrição com pelo menos 10 caracteres.';

  @override
  String get tripPackageManagementOneWayPriceLabel => 'Preço só ida';

  @override
  String get tripPackageManagementRoundTripPriceLabel => 'Preço ida e volta';

  @override
  String get tripPackageManagementPriceError => 'Introduza um preço válido.';

  @override
  String get tripPackageManagementRoundTripPriceError =>
      'O preço ida e volta tem de ser superior ao preço só ida.';

  @override
  String get tripPackageManagementTransportTypeLabel => 'Tipo de transporte';

  @override
  String get tripPackageManagementTransportTypeError =>
      'Selecione um tipo de transporte.';

  @override
  String get tripPackageManagementDestinationLabel => 'Destino fixo';

  @override
  String get tripPackageManagementDestinationPlaceholder =>
      'Escolha o destino do pacote';

  @override
  String get tripPackageManagementDestinationAction => 'Escolher destino';

  @override
  String get tripPackageManagementCheckoutCopyLabel => 'Texto de checkout';

  @override
  String get tripPackageManagementCheckoutCopyError =>
      'Introduza o texto apresentado no checkout.';

  @override
  String get tripPackageManagementActiveLabel => 'Pacote ativo';

  @override
  String get tripPackageManagementPhotoPlaceholder =>
      'Adicione uma fotografia para apresentar o pacote.';

  @override
  String get tripPackageManagementEmpty =>
      'Ainda não existem pacotes configurados.';

  @override
  String get tripPackageManagementDeactivateAction => 'Desativar';

  @override
  String get tripPackageManagementActivateAction => 'Ativar';

  @override
  String get tripPackageManagementActiveChip => 'Ativo';

  @override
  String get tripPackageManagementInactiveChip => 'Inativo';

  @override
  String get tripPackageManagementLoadError =>
      'Não foi possível carregar os pacotes.';

  @override
  String get tripPackageManagementTransportTypeLoadError =>
      'Não foi possível carregar os tipos de transporte.';

  @override
  String get managerHomeModuleTripPackagesTitle => 'Pacotes';

  @override
  String get managerHomeModuleTripPackagesDescription =>
      'Gerir catálogo, preços e estado operacional dos pacotes.';

  @override
  String get managerPermissionManageTripPackages => 'Gerir pacotes de viagem';

  @override
  String get clientDashboardTripPackagesTitle => 'Pacotes';

  @override
  String get tripPackageLocationPickerEmpty =>
      'Pesquise uma morada para escolher a localização.';

  @override
  String get tripPackageLocationPickerError =>
      'Não foi possível carregar as localizações.';

  @override
  String get clientTripPackagesTitle => 'Pacotes de viagem';

  @override
  String get clientTripPackagesHeadline => 'Escolha um pacote pré-pago.';

  @override
  String get clientTripPackagesDescription =>
      'Reserve já a ida ou ida e volta com preço fixo e destino definido.';

  @override
  String get clientTripPackagesCatalogTitle => 'Catálogo disponível';

  @override
  String get clientTripPackagesEmpty =>
      'Não existem pacotes ativos neste momento.';

  @override
  String get clientTripPackagesBookingsTitle => 'As minhas marcações de pacote';

  @override
  String get clientTripPackagesBookingsEmpty =>
      'Ainda não tem compras de pacote.';

  @override
  String get clientTripPackagesLoadError =>
      'Não foi possível carregar os pacotes.';

  @override
  String get tripPackageBookingStatusConfirmed => 'Confirmado';

  @override
  String get tripPackageBookingStatusPartiallyUsed => 'Parcialmente utilizado';

  @override
  String get tripPackageBookingStatusPartiallyCancelled => 'Volta cancelada';

  @override
  String get tripPackageBookingStatusCompleted => 'Concluído';

  @override
  String get tripPackageBookingStatusCancelled => 'Cancelado';

  @override
  String get tripPackageBookingStatusOpsException => 'A aguardar operação';

  @override
  String get tripPackageBookingModeOneWay => 'Só ida';

  @override
  String get tripPackageBookingModeRoundTrip => 'Ida e volta';

  @override
  String get clientTripPackageBookingSectionTitle => 'Detalhes da marcação';

  @override
  String get clientTripPackagePickupLocationLabel => 'Local de recolha';

  @override
  String get clientTripPackagePickupLocationPlaceholder =>
      'Escolha o local de recolha';

  @override
  String get clientTripPackageOutboundTimeLabel => 'Hora da ida';

  @override
  String get clientTripPackageReturnTimeLabel => 'Hora da volta';

  @override
  String get clientTripPackageTimePlaceholder => 'Escolha data e hora';

  @override
  String get clientTripPackageSelectedPriceLabel => 'Preço selecionado';

  @override
  String get clientTripPackageConfirmAction => 'Confirmar pacote';

  @override
  String get clientTripPackageValidationError =>
      'Preencha a recolha e os horários obrigatórios.';

  @override
  String get clientTripPackageConfirmError =>
      'Não foi possível confirmar o pacote.';

  @override
  String get clientTripPackageBookingDetailTitle => 'Detalhe do pacote';

  @override
  String get clientTripPackageRefundedLabel => 'Valor reembolsado';

  @override
  String get clientTripPackageCancelBookingAction => 'Cancelar pacote';

  @override
  String get clientTripPackageCancelReturnAction => 'Cancelar volta';

  @override
  String get tripPackageLegStatusReserved => 'Reservado';

  @override
  String get tripPackageLegStatusActivating => 'A ativar';

  @override
  String get tripPackageLegStatusTripCreated => 'Viagem criada';

  @override
  String get tripPackageLegStatusCancelled => 'Cancelado';

  @override
  String get tripPackageLegStatusCompleted => 'Concluído';

  @override
  String get tripPackageLegStatusOpsException => 'Exceção operacional';

  @override
  String get clientTripPackageViewTripAction => 'Ver viagem';

  @override
  String get clientTripPackageIncludedBanner =>
      'Incluído num pacote pré-pago. Esta viagem não gera nova cobrança.';

  @override
  String get operationalIncidentsTitle => 'Incidentes operacionais';

  @override
  String get operationalIncidentsDescription =>
      'Reveja desvios, movimento pós-serviço e utilização operacional não autorizada.';

  @override
  String get operationalMonitoringSettingsTitle =>
      'Configuração de monitorização operacional';

  @override
  String get operationalMonitoringSettingsDescription =>
      'Ajuste raios, tolerâncias e limiares usados na deteção e revisão de incidentes operacionais.';

  @override
  String get operationalMonitoringSettingsHeadline =>
      'Parâmetros operacionais dos incidentes';

  @override
  String get operationalMonitoringSettingsLoadError =>
      'Não foi possível carregar a configuração de monitorização operacional.';

  @override
  String get operationalMonitoringSettingsMissingConfigWarning =>
      'A configuração ainda não existe. Preencha os campos para criar o documento canónico.';

  @override
  String get operationalMonitoringSettingsValidationRequired =>
      'Preencha um valor para este parâmetro.';

  @override
  String get operationalMonitoringSettingsValidationInvalid =>
      'Introduza um número válido.';

  @override
  String get operationalMonitoringSettingsValidationOutOfRange =>
      'O valor está fora do intervalo permitido para este parâmetro.';

  @override
  String get operationalMonitoringSettingsSaveAction => 'Guardar parâmetros';

  @override
  String get operationalMonitoringSettingsSaving => 'A guardar...';

  @override
  String get operationalMonitoringSettingsSaveSuccess =>
      'Configuração operacional atualizada com sucesso.';

  @override
  String get operationalMonitoringSettingsSaveError =>
      'Não foi possível guardar a configuração operacional.';

  @override
  String get operationalMonitoringSettingsMissingAdminError =>
      'Não foi possível identificar o utilizador autenticado para guardar a configuração.';

  @override
  String get operationalMonitoringSettingsLastUpdatedUnknown =>
      'Última atualização indisponível.';

  @override
  String operationalMonitoringSettingsLastUpdated(
    Object dateLabel,
    Object updatedBy,
  ) {
    return 'Última atualização: $dateLabel por $updatedBy';
  }

  @override
  String get operationalMonitoringSettingsGeofenceTitle =>
      'Geofences de contexto';

  @override
  String get operationalMonitoringSettingsGeofenceBody =>
      'As geofences de base e de serviço continuam a ser lidas do documento canónico. Este ecrã expõe os parâmetros numéricos usados pela deteção.';

  @override
  String get operationalMonitoringSettingsConfiguredLabel => 'Configurado';

  @override
  String get operationalMonitoringSettingsNotConfiguredLabel =>
      'Não configurado';

  @override
  String operationalMonitoringSettingsBaseGeofenceStatus(Object statusLabel) {
    return 'Geofence base: $statusLabel';
  }

  @override
  String operationalMonitoringSettingsServiceGeofencesStatus(Object count) {
    return 'Geofences de serviço: $count';
  }

  @override
  String get operationalMonitoringSettingsSectionDeviationTitle =>
      'Desvio em viagem ativa';

  @override
  String get operationalMonitoringSettingsSectionDeviationBody =>
      'Controla o corredor esperado, o tempo sustentado de desvio e as tolerâncias de distância usadas como sinal complementar.';

  @override
  String get operationalMonitoringSettingsRouteDeviationCorridorLabel =>
      'Corredor de desvio da rota (m)';

  @override
  String get operationalMonitoringSettingsRouteDeviationCorridorHelper =>
      'Distância máxima ao percurso esperado antes de iniciar contagem de desvio.';

  @override
  String get operationalMonitoringSettingsSustainedDeviationThresholdLabel =>
      'Tempo sustentado de desvio (s)';

  @override
  String get operationalMonitoringSettingsSustainedDeviationThresholdHelper =>
      'Tempo mínimo fora do corredor para abrir incidente de viagem ativa.';

  @override
  String get operationalMonitoringSettingsActiveTripVarianceKmLabel =>
      'Tolerância de variância em viagem (km)';

  @override
  String get operationalMonitoringSettingsActiveTripVarianceKmHelper =>
      'Sinal de apoio para comparar distância esperada vs. real em viagem.';

  @override
  String get operationalMonitoringSettingsActiveTripVariancePctLabel =>
      'Tolerância de variância em viagem (%)';

  @override
  String get operationalMonitoringSettingsActiveTripVariancePctHelper =>
      'Percentagem máxima de variância usada como evidência complementar.';

  @override
  String get operationalMonitoringSettingsSectionPostDropoffTitle =>
      'Pós-drop-off';

  @override
  String get operationalMonitoringSettingsSectionPostDropoffBody =>
      'Define o raio de espera após entrega, o período de graça e a tolerância ao regresso à base.';

  @override
  String get operationalMonitoringSettingsDropoffRadiusLabel =>
      'Raio de espera após drop-off (m)';

  @override
  String get operationalMonitoringSettingsDropoffRadiusHelper =>
      'Zona considerada conforme enquanto o motorista permanece junto ao ponto de entrega.';

  @override
  String get operationalMonitoringSettingsPostDropoffGraceLabel =>
      'Período de graça pós-drop-off (min)';

  @override
  String get operationalMonitoringSettingsPostDropoffGraceHelper =>
      'Tempo concedido após chegada ao destino antes de avaliar incumprimento.';

  @override
  String get operationalMonitoringSettingsPostDropoffAllowanceKmLabel =>
      'Movimento local permitido após drop-off (km)';

  @override
  String get operationalMonitoringSettingsPostDropoffAllowanceKmHelper =>
      'Margem local aceite antes de considerar desvio operacional após entrega.';

  @override
  String get operationalMonitoringSettingsPostDropoffVarianceKmLabel =>
      'Tolerância de regresso à base (km)';

  @override
  String get operationalMonitoringSettingsPostDropoffVarianceKmHelper =>
      'Diferença máxima em km no percurso esperado de regresso.';

  @override
  String get operationalMonitoringSettingsPostDropoffVariancePctLabel =>
      'Tolerância de regresso à base (%)';

  @override
  String get operationalMonitoringSettingsPostDropoffVariancePctHelper =>
      'Diferença máxima em percentagem no percurso esperado de regresso.';

  @override
  String get operationalMonitoringSettingsSectionNoTripTitle =>
      'Sem viagem ativa';

  @override
  String get operationalMonitoringSettingsSectionNoTripBody =>
      'Aplica-se ao contexto operacional sem viagem nem nova atribuição imediata.';

  @override
  String get operationalMonitoringSettingsNoTripAllowanceKmLabel =>
      'Movimento local permitido sem viagem (km)';

  @override
  String get operationalMonitoringSettingsNoTripAllowanceKmHelper =>
      'Margem local tolerada antes de gerar incidente sem viagem ativa.';

  @override
  String get operationalMonitoringSettingsNoTripGraceLabel =>
      'Período de graça sem viagem (min)';

  @override
  String get operationalMonitoringSettingsNoTripGraceHelper =>
      'Tempo antes de vigiar movimento operacional sem viagem ativa.';

  @override
  String get operationalMonitoringSettingsNextAssignmentLookaheadLabel =>
      'Janela para próxima atribuição (min)';

  @override
  String get operationalMonitoringSettingsNextAssignmentLookaheadHelper =>
      'Suprime incidentes quando existe uma nova atribuição iminente dentro desta janela.';

  @override
  String get operationalMonitoringSettingsSectionTelemetryTitle =>
      'Telemetria e replay';

  @override
  String get operationalMonitoringSettingsSectionTelemetryBody =>
      'Controla stale telemetry, auto-resolução e a densidade do replay guardado como evidência.';

  @override
  String get operationalMonitoringSettingsStaleTelemetryLabel =>
      'Limite de telemetria stale (s)';

  @override
  String get operationalMonitoringSettingsStaleTelemetryHelper =>
      'Sem novas localizações acima deste limite a monitorização fica suprimida.';

  @override
  String get operationalMonitoringSettingsIncidentClearanceLabel =>
      'Tempo para auto-resolução (s)';

  @override
  String get operationalMonitoringSettingsIncidentClearanceHelper =>
      'Tempo contínuo em conformidade necessário para fechar automaticamente o incidente.';

  @override
  String get operationalMonitoringSettingsReplayDistanceLabel =>
      'Distância mínima entre amostras de replay (m)';

  @override
  String get operationalMonitoringSettingsReplayDistanceHelper =>
      'Downsampling mínimo por distância no trilho guardado como evidência.';

  @override
  String get operationalMonitoringSettingsReplayIntervalLabel =>
      'Intervalo mínimo entre amostras de replay (s)';

  @override
  String get operationalMonitoringSettingsReplayIntervalHelper =>
      'Downsampling mínimo por tempo no trilho guardado como evidência.';

  @override
  String get operationalMonitoringSettingsSectionApprovalsTitle =>
      'Aprovações operacionais';

  @override
  String get operationalMonitoringSettingsSectionApprovalsBody =>
      'Ajusta a confirmação de chegada ao destino numa aprovação temporária.';

  @override
  String get operationalMonitoringSettingsApprovalRadiusLabel =>
      'Raio de chegada ao destino aprovado (m)';

  @override
  String get operationalMonitoringSettingsApprovalRadiusHelper =>
      'Distância usada para concluir uma aprovação com destino específico.';

  @override
  String get operationalIncidentsEmptyState =>
      'Não existem incidentes operacionais neste momento.';

  @override
  String get operationalIncidentsLoadError =>
      'Não foi possível carregar os incidentes operacionais.';

  @override
  String get operationalIncidentStatusOpen => 'Aberto';

  @override
  String get operationalIncidentStatusAcknowledged => 'Reconhecido';

  @override
  String get operationalIncidentStatusApproved => 'Exceção aprovada';

  @override
  String get operationalIncidentStatusDismissed => 'Descartado';

  @override
  String get operationalIncidentStatusConfirmed => 'Confirmado';

  @override
  String get operationalIncidentExpectedKmLabel => 'Km esperados';

  @override
  String get operationalIncidentActualKmLabel => 'Km reais';

  @override
  String get operationalIncidentExtraKmLabel => 'Km extra';

  @override
  String get operationalIncidentVariancePctLabel => 'Variação';

  @override
  String get operationalIncidentMapTitle => 'Resumo do percurso';

  @override
  String get operationalIncidentMapSubtitle =>
      'Veja a rota esperada, o movimento registado e a última posição recebida.';

  @override
  String get operationalIncidentMapSubtitleExpectedOnly =>
      'Veja a rota esperada e a última posição recebida.';

  @override
  String get operationalIncidentMapSubtitleActualOnly =>
      'Veja o movimento registado e a última posição recebida.';

  @override
  String get operationalIncidentMapSubtitleLatestOnly =>
      'Veja a última posição recebida.';

  @override
  String get operationalIncidentMapStartMarker => 'Início';

  @override
  String get operationalIncidentMapLatestMarker => 'Última posição';

  @override
  String get operationalIncidentMapExpectedRouteMissing =>
      'Sem rota esperada disponível.';

  @override
  String operationalIncidentMapExpectedRoutePoints(Object count) {
    return 'Rota esperada: $count pontos';
  }

  @override
  String get operationalIncidentMapActualPathMissing =>
      'Sem percurso registado até ao momento.';

  @override
  String operationalIncidentMapActualPathPoints(Object count) {
    return 'Movimento registado: $count pontos';
  }

  @override
  String get operationalIncidentMapOnlyLatestLocation =>
      'O mapa está centrado na última posição conhecida.';

  @override
  String get operationalIncidentMapLimitedDataHint =>
      'Ainda não existem pontos suficientes para desenhar o percurso completo. O mapa mostra a última posição disponível.';

  @override
  String get operationalIncidentApproveRepositionTitle =>
      'Aprovar reposicionamento';

  @override
  String get operationalIncidentApproveRepositionDescription =>
      'Registe uma exceção operacional temporária com motivo e expiração obrigatórios.';

  @override
  String get operationalIncidentDriverFieldLabel => 'Motorista';

  @override
  String get operationalIncidentReasonFieldLabel => 'Motivo';

  @override
  String get operationalIncidentReasonFieldError =>
      'Indique o motivo da aprovação.';

  @override
  String get operationalIncidentExpiryFieldLabel => 'Duração';

  @override
  String get operationalIncidentAllowedRadiusFieldLabel => 'Raio permitido (m)';

  @override
  String get operationalIncidentAllowedRadiusFieldHint => 'Opcional. Ex.: 300';

  @override
  String get operationalIncidentAllowedRadiusFieldError =>
      'Indique um raio válido em metros.';

  @override
  String get operationalIncidentAllowedRadiusMissingLocationError =>
      'Sem localização recente para criar a área permitida.';

  @override
  String get operationalIncidentAllowedRadiusHelper =>
      'Se indicar um raio, a aprovação passa a permitir movimento numa área circular centrada na localização operacional atual.';

  @override
  String get operationalIncidentApproveAction => 'Aprovar exceção';

  @override
  String get operationalIncidentApproveDescription =>
      'A exceção fica auditada, com motivo obrigatório e expiração limitada.';

  @override
  String get operationalIncidentApproveSuccess =>
      'Exceção operacional aprovada.';

  @override
  String get operationalIncidentApproveError =>
      'Não foi possível aprovar a exceção operacional.';

  @override
  String get operationalIncidentNoteFieldLabel => 'Nota';

  @override
  String get operationalIncidentNoteFieldError =>
      'Indique uma nota para esta ação.';

  @override
  String get operationalIncidentAcknowledgeAction => 'Reconhecer';

  @override
  String get operationalIncidentAcknowledgeDescription =>
      'Marca o incidente como visto pela operação sem o encerrar.';

  @override
  String get operationalIncidentDismissAction => 'Descartar falso positivo';

  @override
  String get operationalIncidentDismissDescription =>
      'Fecha o incidente como falso positivo e mantém a decisão auditada.';

  @override
  String get operationalIncidentConfirmAction => 'Confirmar violação';

  @override
  String get operationalIncidentConfirmDescription =>
      'Fecha o incidente como confirmado sem aplicar penalizações automáticas.';

  @override
  String get operationalIncidentNoCandidates =>
      'Não existem janelas operacionais elegíveis para aprovação preventiva.';

  @override
  String get operationalIncidentDetailTitle => 'Detalhe do incidente';

  @override
  String get operationalIncidentInfoAction => 'Como funciona';

  @override
  String get operationalIncidentInfoTitle => 'Como este incidente foi gerado';

  @override
  String get operationalIncidentInfoDescription =>
      'Um incidente é aberto quando o veículo entra num contexto operacional monitorizado e o sistema deteta movimento sustentado fora do comportamento esperado. Isso pode acontecer durante uma viagem ativa, após o drop-off ou quando existe circulação sem viagem atribuída.\n\nNeste detalhe encontra a última posição recebida, o percurso esperado quando existir, o movimento registado, os momentos-chave e a decisão tomada pela operação.\n\nO incidente serve para revisão e auditoria. Neste fluxo não existem penalizações automáticas nem bloqueios imediatos.';

  @override
  String get operationalIncidentInfoDismissAction => 'Percebi';

  @override
  String get operationalIncidentNotFound =>
      'O incidente já não está disponível.';

  @override
  String get operationalIncidentReviewError =>
      'Não foi possível concluir a ação sobre o incidente.';

  @override
  String get operationalIncidentReviewSuccess => 'Ação registada com sucesso.';

  @override
  String get operationalIncidentTripEvidenceTitle => 'Km da viagem ativa';

  @override
  String get operationalIncidentPostDropoffEvidenceTitle =>
      'Km pós-dropoff / retorno à base';

  @override
  String get operationalIncidentNoTripEvidenceTitle =>
      'Km sem viagem atribuída';

  @override
  String get operationalIncidentTotalEvidenceTitle =>
      'Km totais do ciclo operacional';

  @override
  String get operationalIncidentLinkedApprovalTitle => 'Exceção ligada';

  @override
  String get operationalIncidentReviewActionsTitle => 'Ações de revisão';

  @override
  String get operationalIncidentAuditTrailTitle => 'Trilho de auditoria';

  @override
  String get operationalIncidentAuditTrailEmpty =>
      'Ainda não existem eventos registados.';

  @override
  String get operationalIncidentTypeActiveTrip =>
      'Desvio sustentado em viagem ativa';

  @override
  String get operationalIncidentTypeUnauthorizedMovement =>
      'Movimento operacional não autorizado';

  @override
  String get operationalIncidentSubreasonAbandonedReturn =>
      'Retorno à base abandonado';

  @override
  String get operationalIncidentSubreasonNoTripMovement =>
      'Movimento sem viagem atribuída';

  @override
  String get operationalIncidentCurrentStateLabel => 'Estado atual';

  @override
  String get operationalIncidentTripContextLabel => 'Viagem';

  @override
  String get operationalIncidentStartedAtLabel => 'Início';

  @override
  String get operationalIncidentDurationLabel => 'Duração';

  @override
  String get operationalIncidentCurrentLocationLabel =>
      'Última posição recebida';

  @override
  String get operationalIncidentKmSummaryLabel => 'Resumo km';

  @override
  String get operationalIncidentNoTripLabel => 'Sem viagem atribuída';

  @override
  String get operationalIncidentTripContextActiveTrip => 'Viagem em curso';

  @override
  String get operationalIncidentTripContextPostDropoff =>
      'Última viagem concluída';

  @override
  String get operationalIncidentTripContextNoClientTrip =>
      'Sem viagem de cliente associada';

  @override
  String get operationalIncidentOperationalWindowLabel =>
      'Contexto operacional';

  @override
  String get operationalIncidentVehicleLabel => 'Viatura';

  @override
  String get operationalIncidentNoVehicleLabel => 'Sem viatura identificada';

  @override
  String get operationalIncidentCoordinatesLabel => 'Coordenadas';

  @override
  String get operationalIncidentNoDataLabel => 'Sem registo';

  @override
  String get operationalIncidentOpenLabel => 'Por resolver';

  @override
  String get operationalIncidentWindowActiveTrip => 'Viagem ativa';

  @override
  String get operationalIncidentWindowPostDropoff => 'Pós-drop-off';

  @override
  String get operationalIncidentWindowNoTripOperational =>
      'Sem viagem atribuída';

  @override
  String get operationalIncidentTripStartedAtLabel => 'Início da viagem';

  @override
  String get operationalIncidentDropoffAtLabel => 'Drop-off';

  @override
  String get operationalIncidentPostDropoffWindowLabel => 'Janela pós-dropoff';

  @override
  String get operationalIncidentResolvedAtLabel => 'Resolução';

  @override
  String get operationalIncidentStatusLabel => 'Estado';

  @override
  String get operationalIncidentTimelineTitle => 'Marcos temporais';

  @override
  String get operationalIncidentApprovalStatusActive => 'Ativa';

  @override
  String get operationalIncidentApprovalStatusExpired => 'Expirada';

  @override
  String get operationalIncidentApprovalStatusCompleted => 'Concluída';

  @override
  String get operationalIncidentApprovalStatusRevoked => 'Revogada';

  @override
  String get operationalIncidentDecisionNotesTitle => 'Notas e decisão';

  @override
  String get operationalIncidentResolutionReasonLabel => 'Motivo de resolução';

  @override
  String get operationalIncidentReviewNoteLabel => 'Nota de revisão';

  @override
  String get operationalIncidentAuditEventCreated => 'Incidente criado';

  @override
  String get operationalIncidentAuditEventAcknowledged =>
      'Incidente reconhecido pela operação';

  @override
  String get operationalIncidentAuditEventDismissed =>
      'Incidente marcado como falso positivo';

  @override
  String get operationalIncidentAuditEventConfirmed =>
      'Incidente confirmado pela operação';

  @override
  String get operationalIncidentAuditEventApprovedException =>
      'Exceção operacional aprovada';

  @override
  String get operationalIncidentAuditEventAutoResolved =>
      'Incidente resolvido automaticamente';

  @override
  String get operationalIncidentAuditEventApprovalCreated =>
      'Aprovação operacional criada';

  @override
  String get operationalIncidentAuditEventTelemetryEvidenceUpdated =>
      'Evidência telemática atualizada';

  @override
  String get operationalIncidentResolutionDismissedByReviewer =>
      'Fechado como falso positivo pela operação';

  @override
  String get operationalIncidentResolutionConfirmedByReviewer =>
      'Fechado como violação confirmada pela operação';

  @override
  String get operationalIncidentResolutionApprovedException =>
      'Fechado com aprovação de exceção operacional';

  @override
  String get operationalIncidentResolutionReturnedToCompliantPath =>
      'O veículo voltou ao percurso esperado';

  @override
  String get operationalIncidentResolutionEnteredWaitingZone =>
      'O veículo regressou à zona de espera permitida';

  @override
  String get operationalIncidentResolutionEnteredBase =>
      'O veículo entrou na base';

  @override
  String get operationalIncidentResolutionEnteredServiceGeofence =>
      'O veículo entrou numa zona de serviço autorizada';

  @override
  String get operationalIncidentResolutionNextAssignmentStarted =>
      'Foi iniciada uma nova atribuição';

  @override
  String get operationalIncidentResolutionApprovalBecameActive =>
      'Entrou em vigor uma aprovação operacional';

  @override
  String get operationalIncidentResolutionWentOffDuty =>
      'A monitorização terminou porque o motorista ficou fora de serviço';

  @override
  String get operationalIncidentResolutionStaleTelemetry =>
      'A monitorização foi suspensa por falta de localização recente';

  @override
  String operationalIncidentDurationMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String operationalIncidentDurationHoursMinutes(Object hours, Object minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get operationalStateOnActiveTrip => 'Em viagem ativa';

  @override
  String get operationalStatePostDropoffWaiting => 'Espera pós-dropoff';

  @override
  String get operationalStateReturningToBase => 'A regressar à base';

  @override
  String get operationalStateAtBase => 'Na base';

  @override
  String get operationalStateApprovedReposition => 'Reposicionamento aprovado';

  @override
  String get operationalStateOperationalIdle => 'Operacional sem viagem';

  @override
  String get operationalStateOffDuty => 'Fora de serviço';

  @override
  String get driverOperationalMonitoringTitle =>
      'Monitorização operacional do veículo';

  @override
  String get driverOperationalMonitoringBody =>
      'Durante o período operacional e de disponibilidade, a empresa monitoriza o uso do veículo de serviço para revisão operacional e auditoria. O acesso é restrito e não existem penalizações automáticas neste MVP.';

  @override
  String get placeSelectionRecentRemoveAction => 'Remover dos recentes';

  @override
  String get adminUsersEditPasswordLabel => 'Nova palavra-passe';

  @override
  String get adminUsersEditPasswordHint =>
      'Opcional. Preencha apenas se quiser alterar a palavra-passe deste utilizador.';

  @override
  String get tripRequestRepeatAction => 'Pedir novamente';

  @override
  String get tripRequestTimerRemainingSuffix => 'restante';

  @override
  String get tripRequestTimerElapsedSuffix => 'decorrido';

  @override
  String get tripRequestTimerLoading => 'A carregar temporizador…';

  @override
  String get tripRequestTimerUnavailable => 'Temporizador indisponível.';

  @override
  String get tripRequestNoDriversDialogTitle => 'Sem motoristas disponíveis';

  @override
  String get tripRequestNoDriversDialogBody =>
      'Não encontrámos um motorista disponível para esta viagem. Se precisar de ajuda, contacte o suporte.';

  @override
  String tripRequestNoDriversDialogBodyWithPhone(Object phone) {
    return 'Não encontrámos um motorista disponível para esta viagem. Se precisar de ajuda, contacte o suporte em $phone.';
  }

  @override
  String get tripRequestSupportCallAction => 'Ligar para suporte';

  @override
  String get tripRequestSupportCallUnavailable =>
      'Não foi possível iniciar a chamada para o suporte.';

  @override
  String get tripPackageManagementCatalogDescription =>
      'Gerir produtos comerciais com destino fixo, preço fixo e tipos de transporte permitidos.';

  @override
  String get tripPackageManagementFixedPriceDestinationLabel => 'Destino fixo';

  @override
  String get tripPackageManagementDestinationPickerTitle =>
      'Selecionar destino';

  @override
  String get tripPackageManagementDestinationPickerHint => 'Procurar destino';

  @override
  String get tripPackageManagementDestinationRequiredError =>
      'Selecione o destino fixo do pacote.';

  @override
  String get tripPackageManagementPhotoRequiredError =>
      'A fotografia do pacote é obrigatória.';

  @override
  String get tripPackageManagementFixedPriceLabel => 'Preço fixo';

  @override
  String get tripPackageManagementSalesActiveLabel => 'Vendas ativas';

  @override
  String get tripPackageManagementSalesActiveHint =>
      'Quando desligado, o pacote deixa de aparecer para novas compras.';

  @override
  String get tripPackageManagementAllowedTransportTypesTitle =>
      'Tipos de transporte permitidos';

  @override
  String get tripPackageManagementAllowedTransportTypesHint =>
      'O cliente só poderá comprar este pacote com um dos tipos abaixo.';

  @override
  String get tripPackageManagementTransportTypeRequiredError =>
      'Selecione pelo menos um tipo de transporte.';

  @override
  String get tripPackageManagementTransportTypeUnavailableError =>
      'Os tipos de transporte selecionados já não estão disponíveis.';

  @override
  String get tripPackageManagementDeleteAction => 'Eliminar';

  @override
  String get tripPackageManagementArchiveTitle => 'Arquivar pacote';

  @override
  String get tripPackageManagementArchiveBody =>
      'O pacote deixa de aparecer no catálogo para novas compras. Marcações já aprovadas mantêm-se válidas.';

  @override
  String get tripPackageManagementArchiveSuccess =>
      'Pacote arquivado com sucesso.';

  @override
  String get tripPackageManagementArchiveError =>
      'Não foi possível arquivar o pacote.';

  @override
  String get tripPackageManagementDeleteTitle => 'Eliminar pacote';

  @override
  String get tripPackageManagementDeleteBody =>
      'Eliminar o template bloqueia novas vendas. Marcações futuras já aprovadas continuam válidas até existir cancelamento explícito.';

  @override
  String get tripPackageManagementDeleteSuccess =>
      'Pacote eliminado com sucesso.';

  @override
  String tripPackageManagementDeleteSuccessWithRefunds(Object count) {
    return 'Pacote eliminado com sucesso. Marcações reembolsadas: $count.';
  }

  @override
  String get tripPackageManagementDeleteError =>
      'Não foi possível eliminar o pacote.';

  @override
  String get tripPackageManagementPermissionError =>
      'Sem permissão para gerir pacotes. Atualize a sessão e confirme a permissão de catálogo.';

  @override
  String get confirmActionLabel => 'Confirmar';

  @override
  String get chatSupportTitle => 'Suporte';

  @override
  String get chatSupportEmptyTitle => 'Suporte operacional';

  @override
  String get chatSupportEmptyDescription =>
      'Escreva uma mensagem para falar com a equipa operacional.';

  @override
  String get chatUnavailableError =>
      'Não foi possível abrir o chat neste momento.';

  @override
  String get chatTripChatTitle => 'Chat da viagem';

  @override
  String get chatTripChatEmptyTitle => 'Chat da viagem';

  @override
  String get chatTripChatEmptyDescription =>
      'Ainda não existem mensagens nesta viagem.';

  @override
  String get chatNoActiveTrip => 'Sem viagem ativa para conversar.';

  @override
  String get chatOpsConversationTitle => 'Conversa';

  @override
  String get chatOpsConversationNotFound => 'Conversa não encontrada.';

  @override
  String get chatOpsConversationEmptyTitle => 'Conversa operacional';

  @override
  String get chatOpsConversationEmptyDescription =>
      'Ainda não existem mensagens.';

  @override
  String get chatOpsConversationLoadError =>
      'Não foi possível carregar a conversa.';

  @override
  String get chatOpsListTitle => 'Conversas';

  @override
  String get chatOpsFilterAll => 'Todas';

  @override
  String get chatOpsFilterSupport => 'Suporte';

  @override
  String get chatOpsFilterTrip => 'Viagem';

  @override
  String get chatOpsFilterNeedsAttention => 'Precisa atenção';

  @override
  String get chatOpsEmptyState => 'Sem conversas para mostrar.';

  @override
  String get chatOpsNoMessages => 'Sem mensagens ainda.';

  @override
  String get chatOpsLoadError => 'Não foi possível carregar as conversas.';

  @override
  String chatOpsSupportThreadTitle(Object clientId) {
    return 'Suporte · $clientId';
  }

  @override
  String chatOpsTripThreadTitle(Object tripId) {
    return 'Viagem · $tripId';
  }

  @override
  String get chatMessagesLoadError => 'Não foi possível carregar as mensagens.';

  @override
  String get chatComposerHint => 'Escrever mensagem';

  @override
  String get chatSendAction => 'Enviar';

  @override
  String get chatClosedNotice =>
      'Esta conversa está fechada para novas mensagens.';

  @override
  String get chatMessageTimestampNow => 'Agora';

  @override
  String get chatSenderRoleClient => 'Cliente';

  @override
  String get chatSenderRoleDriver => 'Condutor';

  @override
  String get chatSenderRoleAdmin => 'Admin';

  @override
  String get chatSenderRoleManager => 'Gestor';

  @override
  String get chatSenderRoleOps => 'Operação';

  @override
  String get chatSenderRoleSystem => 'Sistema';

  @override
  String get chatSenderRoleUnknown => 'Desconhecido';

  @override
  String get settingsSupportChatAction => 'Falar com o suporte';

  @override
  String get clientDashboardSupportCta => 'Suporte';

  @override
  String get clientTripCurrentBackHomeAction => 'Voltar ao início';

  @override
  String get clientDashboardViewTripAction => 'Acompanhar viagem';

  @override
  String get clientTripReuseRouteError =>
      'Não foi possível reutilizar o percurso da viagem.';

  @override
  String get clientTripCancelAndRepeatAction => 'Cancelar e pedir novamente';

  @override
  String get driverActiveTripChatTooltip => 'Abrir chat da viagem';

  @override
  String get driverActiveTripOpeningDialog => 'A abrir viagem ativa';

  @override
  String get driverTripsLoadingDialog => 'A carregar viagens';

  @override
  String driverActiveTripTerminalFeedback(Object status) {
    return 'Viagem $status.';
  }

  @override
  String get driverActiveTripSyncingCurrentState =>
      'A sincronizar o estado atual da viagem do motorista.';

  @override
  String get validationMaxLength240 => 'Introduza no máximo 240 caracteres.';

  @override
  String get driverHomeViewTripHistoryAction => 'Ver histórico de viagens';

  @override
  String get managerTripSupportSectionTitle => 'Suporte';

  @override
  String get managerTripOpenChatAction => 'Abrir chat da viagem';

  @override
  String get managerTripSaveSupportAction => 'Guardar suporte';

  @override
  String get managerTripCancelSupportAction => 'Cancelar viagem (suporte)';

  @override
  String get managerTripCancelDialogTitle => 'Cancelar viagem';

  @override
  String get managerTripOperationalStateSectionTitle => 'Estado operacional';

  @override
  String get managerTripDriverRefusalsSectionTitle => 'Recusas de motorista';

  @override
  String get managerTripSupportSavedSuccess => 'Suporte atualizado.';

  @override
  String get managerTripNoDriverRefusals =>
      'Recusas de motorista: sem registos.';

  @override
  String get managerTripInternalNoteLabel => 'Nota interna';

  @override
  String get validationMaxLength500 => 'Introduza no máximo 500 caracteres.';

  @override
  String get validationMinLength3 => 'Introduza pelo menos 3 caracteres.';

  @override
  String managerTripLastUpdatedLabel(Object value) {
    return 'Última atualização: $value';
  }

  @override
  String managerTripUpdatedByLabel(Object value) {
    return 'Atualizado por: $value';
  }

  @override
  String get managerTripDetailLoadError => 'Falha ao carregar a viagem.';

  @override
  String get authInvalidSessionReauthenticate =>
      'Sessão inválida. Reautentique-se.';

  @override
  String get managerTripSupportSaveError => 'Falha ao guardar suporte.';

  @override
  String get managerTripCancelReasonLabel => 'Motivo obrigatório';

  @override
  String get managerTripCancelReasonRequired =>
      'Introduza o motivo do cancelamento.';

  @override
  String get managerTripCancelSuccess => 'Cancelamento enviado com sucesso.';

  @override
  String get managerTripCancelError => 'Falha ao cancelar viagem.';

  @override
  String get clientTripPackageBookingCancelSuccess =>
      'Compra cancelada com sucesso.';

  @override
  String get clientTripPackageBookingCancelError =>
      'Não foi possível cancelar a compra.';

  @override
  String get clientTripPackageBookingCommercialSectionTitle =>
      'Estado comercial';

  @override
  String get clientTripPackageBookingStatusLabel => 'Estado do booking';

  @override
  String get clientTripPackageBookingScheduleLabel => 'Horário';

  @override
  String get clientTripPackageBookingPickupLabel => 'Recolha';

  @override
  String get clientTripPackageBookingDestinationLabel => 'Destino';

  @override
  String get clientTripPackageBookingTransportLabel => 'Transporte';

  @override
  String get clientTripPackageBookingPriceLabel => 'Preço';

  @override
  String get clientTripPackageBookingTotalChargedLabel => 'Total cobrado';

  @override
  String get clientTripPackageBookingTotalRefundedLabel => 'Total reembolsado';

  @override
  String get clientTripPackageBookingCancellationUntilLabel =>
      'Cancelamento até';

  @override
  String get clientTripPackageBookingTeamDecisionLabel => 'Decisão da equipa';

  @override
  String get clientTripPackageBookingApprovalRequestLabel =>
      'Pedido de aprovação';

  @override
  String get clientTripPackageBookingDecisionDateLabel => 'Decisão tomada em';

  @override
  String get clientTripPackageBookingDecisionReasonLabel => 'Motivo da decisão';

  @override
  String get clientTripPackageBookingCancellationReasonLabel =>
      'Motivo do cancelamento';

  @override
  String get clientTripPackageBookingOperationalSectionTitle =>
      'Estado operacional';

  @override
  String get clientTripPackageBookingReservationLabel => 'Reserva';

  @override
  String get clientTripPackageBookingTripLabel => 'Viagem';

  @override
  String get clientTripPackageBookingOperationalStateLabel =>
      'Estado operacional';

  @override
  String get clientTripPackageBookingOpsQueueLabel => 'Fila operacional';

  @override
  String get clientTripPackageBookingOpsIncidentLabel =>
      'Incidente operacional';

  @override
  String get clientTripPackageBookingCancelAction => 'Cancelar compra';

  @override
  String get clientTripPackageBookingCancelUnavailable =>
      'Este booking já não pode ser cancelado pelo cliente.';

  @override
  String get clientTripPackageBookingTripNotCreated => 'Ainda não criado';

  @override
  String get clientTripPackageFixedDestinationChip => 'Destino fixo';

  @override
  String get clientTripPackageNoMinSeatsChip => 'Sem lugares mínimos';

  @override
  String get clientTripPackageBuySectionTitle => 'Comprar package';

  @override
  String get clientTripPackageTransportLabel => 'Transporte';

  @override
  String get clientTripPackageConfirmPurchaseAction => 'Confirmar compra';

  @override
  String get clientTripPackageAboutTransportTitle => 'Sobre o transporte';

  @override
  String get clientTripPackageCancellationTitle => 'Cancelamento';

  @override
  String get clientTripPackageSelectPickupTitle => 'Selecionar recolha';

  @override
  String get clientTripPackagesFlexChip =>
      'Recolha, data e hora escolhidas por si';

  @override
  String get tripPackageOpsTitle => 'Operação dos packages';

  @override
  String get tripPackageOpsQueueSectionTitle => 'Fila operacional';

  @override
  String get tripPackageOpsBookingApprovedSuccess =>
      'Booking aprovado com sucesso.';

  @override
  String get tripPackageOpsBookingApproveError =>
      'Não foi possível aprovar o booking.';

  @override
  String get tripPackageOpsRejectDialogTitle => 'Rejeitar booking';

  @override
  String get tripPackageOpsRejectAction => 'Rejeitar';

  @override
  String get tripPackageOpsBookingRejectedSuccess =>
      'Booking rejeitado com sucesso.';

  @override
  String get tripPackageOpsBookingRejectError =>
      'Não foi possível rejeitar o booking.';

  @override
  String tripPackageOpsBookingIdLabel(Object bookingId) {
    return 'Booking: $bookingId';
  }

  @override
  String get tripPackageManagementArchiveAction => 'Arquivar';

  @override
  String get adminStatementStructuredFiltersTitle => 'Filtros estruturados';

  @override
  String get adminStatementScopeTitle => 'Âmbito do extrato';

  @override
  String get adminStatementFilterClientButton => 'Filtrar cliente';

  @override
  String get adminStatementAllClientsButton => 'Todos os clientes';

  @override
  String get adminStatementFiltersPresetsTitle => 'Filtros e presets';

  @override
  String get adminStatementManualChip => 'Manual';

  @override
  String get adminStatementHeaderTitle => 'Extrato';

  @override
  String get adminStatementDateColumn => 'Data';

  @override
  String get adminStatementMovementColumn => 'Movimento';

  @override
  String get adminStatementClientColumn => 'Cliente';

  @override
  String get adminStatementTypeColumn => 'Tipo';

  @override
  String get adminStatementReasonColumn => 'Motivo';

  @override
  String get adminStatementDeltaColumn => 'Delta';

  @override
  String get adminStatementBalanceAfterColumn => 'Saldo após';

  @override
  String get adminStatementTripColumn => 'Viagem';

  @override
  String get adminStatementDriverColumn => 'Motorista';

  @override
  String get adminStatementVehicleColumn => 'Viatura';

  @override
  String get adminStatementNoClientFound => 'Nenhum cliente encontrado.';

  @override
  String get adminStatementClientLoadError =>
      'Não foi possível carregar clientes.';

  @override
  String get adminClientStatementTitle => 'Extrato do Cliente';

  @override
  String get adminClientStatementSearchHint => 'Pesquisar cliente';

  @override
  String get adminDriverStatementFilterDriverButton => 'Filtrar motorista';

  @override
  String get adminDriverStatementAllDriversButton => 'Todos os motoristas';

  @override
  String get adminDriverStatementHeaderTitle => 'Extrato do motorista';

  @override
  String get adminDriverStatementReferenceColumn => 'Referência';

  @override
  String get adminDriverStatementRequestColumn => 'Pedido';

  @override
  String get adminDriverStatementStatusColumn => 'Estado';

  @override
  String get adminDriverStatementKmColumn => 'Km';

  @override
  String get adminDriverStatementDurationColumn => 'Duração';

  @override
  String get adminDriverStatementGrossColumn => 'Bruto';

  @override
  String get adminDriverStatementDebtColumn => 'Dívida';

  @override
  String get adminDriverStatementNoDriverFound =>
      'Nenhum motorista encontrado.';

  @override
  String get adminDriverStatementDriverLoadError =>
      'Não foi possível carregar motoristas.';

  @override
  String get adminDriverStatementTitle => 'Extrato do Motorista';

  @override
  String get adminDriverStatementSearchHint => 'Pesquisar motorista';

  @override
  String get adminDriverStatementTotalTripsTooltip =>
      'Total de viagens atribuídas aos motoristas neste extrato.';

  @override
  String get adminDriverStatementCompletedTripsTooltip =>
      'Viagens deste extrato que chegaram ao estado concluído.';

  @override
  String get adminDriverStatementTotalDurationTooltip =>
      'Tempo total acumulado das viagens incluídas neste extrato.';

  @override
  String get adminHomeSupportConversationsTitle => 'Conversas';

  @override
  String get adminHomeSupportConversationsDescription =>
      'Acompanhar chats de suporte e de viagens em tempo real.';

  @override
  String get adminOpsFilterWithDebt => 'Com dívida';

  @override
  String get adminOpsFilterWithoutDebt => 'Sem dívida';

  @override
  String get adminOpsPanoramaTitle => 'Panorama Operacional';

  @override
  String get adminOpsPanoramaTripsHeader => 'Viagens';

  @override
  String adminOpsPanoramaGroupingLabel(Object mode) {
    return 'Agrupamento $mode';
  }

  @override
  String get adminOpsPanoramaGroupColumn => 'Grupo';

  @override
  String get adminOpsPanoramaRequestsColumn => 'Pedidos';

  @override
  String get adminOpsPanoramaCompletedColumn => 'Concluídas';

  @override
  String get adminOpsPanoramaCancelledColumn => 'Canceladas';

  @override
  String get adminOpsPanoramaNoShowColumn => 'No-show';

  @override
  String get adminOpsPanoramaKmColumn => 'Km';

  @override
  String get adminOpsPanoramaDurationColumn => 'Duração';

  @override
  String get adminOpsPanoramaGrossColumn => 'Bruto';

  @override
  String get adminOpsPanoramaDebtColumn => 'Dívida';

  @override
  String get adminOpsPanoramaReferenceColumn => 'Referência';

  @override
  String get adminOpsPanoramaClientColumn => 'Cliente';

  @override
  String get adminOpsPanoramaEndColumn => 'Fim';

  @override
  String get adminOpsPanoramaTotalColumn => 'Total';

  @override
  String get adminOpsPanoramaRequestColumn => 'Pedido';

  @override
  String get adminOpsPanoramaDriverNameHint => 'Nome ou referência legível';

  @override
  String get adminOpsPanoramaVehicleHint => 'Matrícula ou identificação útil';

  @override
  String get adminOpsPanoramaViewFiltersTitle => 'Vista e filtros';

  @override
  String get adminOpsPanoramaClearFiltersTooltip => 'Limpar filtros';

  @override
  String get adminOpsPanoramaDriverColumn => 'Motorista';

  @override
  String get adminOpsPanoramaVehicleColumn => 'Viatura';

  @override
  String get adminOpsPanoramaStatusColumn => 'Estado';

  @override
  String get adminOpsPanoramaLimitWarning =>
      'O resultado ultrapassa 5000 linhas. O ecrã mostra o teto local atual, mas a exportação completa está bloqueada até refinar os filtros.';

  @override
  String get commonProcessingLabel => 'A processar...';

  @override
  String durationMinutesShort(Object minutes) {
    return '$minutes min';
  }

  @override
  String get tripPackageManagementDeactivateSalesAction => 'Desativar vendas';

  @override
  String get tripPackageManagementActivateSalesAction => 'Ativar vendas';

  @override
  String get tripPackageManagementArchivedChip => 'Arquivado';

  @override
  String get tripPackageManagementSalesBlockedChip => 'Vendas bloqueadas';

  @override
  String tripPackageManagementTransportTypesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tipos de transporte',
      one: '1 tipo de transporte',
    );
    return '$_temp0';
  }

  @override
  String get tripPackageOpsQueueDescription =>
      'Acompanhar aprovação, janela operacional, aceitação do motorista e incidentes dos packages.';

  @override
  String get tripPackageOpsQueueEmpty =>
      'Não existem bookings de package na fila operacional.';

  @override
  String get tripPackageOpsRejectReasonLabel => 'Motivo da rejeição';

  @override
  String tripPackageOpsDepartureLabel(Object value) {
    return 'Saída: $value';
  }

  @override
  String tripPackageOpsPickupLabel(Object value) {
    return 'Recolha: $value';
  }

  @override
  String tripPackageOpsNextActionLabel(Object value) {
    return 'Próxima ação: $value';
  }

  @override
  String tripPackageOpsIncidentLabel(Object value) {
    return 'Incidente: $value';
  }

  @override
  String tripPackageOpsReasonLabel(Object value) {
    return 'Motivo: $value';
  }

  @override
  String get tripPackageOpsApproveAction => 'Aprovar';

  @override
  String get tripPackageOpsNoDateDefined => 'Sem data definida';

  @override
  String get tripPackageOpsQueueLoadError =>
      'Não foi possível carregar a fila operacional dos packages.';

  @override
  String get clientTripPackagePurchaseDescription =>
      'Escolha a recolha, o dia, a hora e o transporte. A escolha do transporte é sua e deve ser adequada ao grupo que pretende levar.';

  @override
  String get clientTripPackagePickupLabel => 'Recolha';

  @override
  String get clientTripPackageSelectPickupHint => 'Selecionar recolha';

  @override
  String get clientTripPackageDateLabel => 'Data';

  @override
  String get clientTripPackageSelectDateHint => 'Selecionar data';

  @override
  String get clientTripPackageTimeLabel => 'Hora';

  @override
  String get clientTripPackageSelectTimeHint => 'Selecionar hora';

  @override
  String get clientTripPackageScheduleTimezoneError =>
      'Não foi possível interpretar a data e hora escolhidas no timezone operacional.';

  @override
  String get clientTripPackagePortugalScheduleLabel => 'Horário em Portugal';

  @override
  String get clientTripPackageBasePriceLabel => 'Preço base';

  @override
  String get clientTripPackageAdjustmentLabel => 'Ajuste';

  @override
  String get clientTripPackageTotalChargeLabel => 'Total a cobrar';

  @override
  String get clientTripPackageLateCancellationWarning =>
      'Compra permitida, mas já não poderá cancelar este package pela app.';

  @override
  String get clientTripPackageAboutTransportBody =>
      'Não recolhemos número de pessoas. Escolha um transporte adequado ao grupo que pretende levar.';

  @override
  String get clientTripPackageCancellationBody =>
      'Pode cancelar até 1 hora antes do horário marcado. Dentro da última hora o cancelamento pelo cliente fica indisponível.';

  @override
  String get clientTripPackagePickupRequiredError => 'Selecione a recolha.';

  @override
  String get clientTripPackageScheduleRequiredError =>
      'Selecione uma data e hora válidas.';

  @override
  String get clientTripPackagesPurchaseDescription =>
      'Escolha um package, defina recolha, data, hora e o transporte adequado ao seu grupo.';

  @override
  String clientTripPackageTransportOptionsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opções de transporte',
      one: '1 opção de transporte',
    );
    return '$_temp0';
  }

  @override
  String clientTripPackageCommercialStatusLabel(Object status) {
    return 'Estado comercial: $status';
  }

  @override
  String get reportExportCsv => 'Exportar CSV';

  @override
  String get reportExportXlsx => 'Exportar XLSX';
}

/// The translations for Portuguese, as used in Portugal (`pt_PT`).
class AppLocalizationsPtPt extends AppLocalizationsPt {
  AppLocalizationsPtPt() : super('pt_PT');

  @override
  String get appTitle => 'Local Transport';

  @override
  String get appShellTitle => 'Local Transport';

  @override
  String get appShellSubtitle =>
      'O seu centro de mobilidade, simples e previsível.';

  @override
  String get appShellPrimaryAction => 'Abrir resumo';

  @override
  String get appShellSecondaryText =>
      'Sempre que precisar, use o resumo para seguir a próxima viagem.';

  @override
  String get welcomeSheetTitle => 'Bem-vindo à Local Transport';

  @override
  String get welcomeSheetDescription =>
      'Planeie viagens com confiança e acompanhe tudo num só lugar.';

  @override
  String get welcomeSheetPrimaryAction => 'Continuar';

  @override
  String get authLoadingMessage => 'A preparar a sua área...';

  @override
  String get authErrorTitle => 'Não foi possível continuar.';

  @override
  String get authErrorDescription =>
      'Verifique a ligação e tente novamente para carregar o perfil.';

  @override
  String get authErrorRetry => 'Tentar novamente';

  @override
  String get profileMissingTitle => 'Perfil em falta';

  @override
  String get profileMissingDescription =>
      'Não encontrámos o seu perfil. Sem ele não é possível continuar.';

  @override
  String get profileMissingStepOne =>
      'Confirme com o suporte que o seu perfil foi criado.';

  @override
  String get profileMissingStepTwo =>
      'Se acabou de criar a conta, aguarde alguns minutos e volte a tentar.';

  @override
  String get profileMissingStepThree =>
      'Se o problema persistir, termine sessão e entre novamente.';

  @override
  String get profileMissingPrimaryAction => 'Terminar sessão';

  @override
  String get profileMissingSecondaryAction => 'Tentar novamente';

  @override
  String get clientHomeTitle => 'Área do cliente';

  @override
  String get clientHomeHeadline => 'Bem-vindo de volta.';

  @override
  String get clientHomeBody =>
      'Aqui encontrará a sua viagem atual, o saldo e os atalhos principais.';

  @override
  String clientDashboardGreeting(Object clientName) {
    return 'Olá, $clientName.';
  }

  @override
  String get clientDashboardGreetingFallbackName => 'cliente';

  @override
  String get clientDashboardBalanceLabel => 'Saldo atual';

  @override
  String get clientDashboardBalanceLoading => 'A carregar saldo...';

  @override
  String get clientDashboardBalanceEmpty => 'Sem saldo registado.';

  @override
  String get clientDashboardBalanceError =>
      'Não foi possível carregar o saldo.';

  @override
  String get clientDashboardBalanceRetry => 'Tentar novamente';

  @override
  String get clientDashboardPrimaryCta => 'Para onde?';

  @override
  String get clientDashboardTripsCta => 'Minhas viagens';

  @override
  String get clientDashboardScheduleTitle => 'Reservar viagem';

  @override
  String get clientDashboardDebtWarningTitle => 'Limite de dívida atingido';

  @override
  String get clientDashboardDebtWarningDescription =>
      'Regularize o saldo para pedir uma nova viagem.';

  @override
  String get clientDashboardCurrentTripTitle => 'Viagem atual';

  @override
  String get clientDashboardCurrentTripEmpty => 'Sem viagem em curso.';

  @override
  String get clientDashboardCurrentTripPickupLabel => 'Recolha';

  @override
  String get clientDashboardCurrentTripDestinationLabel => 'Destino';

  @override
  String get clientDashboardCurrentTripStatusRequested => 'Pedido criado';

  @override
  String get clientDashboardCurrentTripStatusDriverAssigned =>
      'Motorista atribuído';

  @override
  String get clientDashboardCurrentTripStatusDriverAccepted =>
      'Motorista aceitou';

  @override
  String get clientDashboardCurrentTripStatusDriverDeclined =>
      'Motorista recusou';

  @override
  String get clientDashboardCurrentTripStatusDriverEnRoute =>
      'Motorista a caminho';

  @override
  String get clientDashboardCurrentTripStatusDriverArrived =>
      'Motorista chegou';

  @override
  String get clientDashboardCurrentTripStatusInTrip => 'Viagem em curso';

  @override
  String get clientDashboardCurrentTripStatusArrivedDestination =>
      'Chegaste ao destino';

  @override
  String get clientDashboardCurrentTripStatusExtensionWindow =>
      'Janela de extensão ativa';

  @override
  String get clientDashboardCurrentTripStatusCancelledByClient =>
      'Cancelado pelo cliente';

  @override
  String get clientDashboardCurrentTripStatusCancelledByDriver =>
      'Cancelado pelo motorista';

  @override
  String get clientDashboardCurrentTripStatusNoShow => 'Cliente não compareceu';

  @override
  String get clientDashboardCurrentTripStatusCompleted => 'Viagem concluída';

  @override
  String get clientDashboardCurrentTripStatusChargeApplied =>
      'Cobrança aplicada';

  @override
  String get clientDashboardCurrentTripStatusNoDriversAvailable =>
      'Sem motoristas disponíveis';

  @override
  String get clientTripsTitle => 'Viagens';

  @override
  String get clientTripsFiltersTitle => 'Filtros';

  @override
  String get clientTripsFilterAll => 'Todas';

  @override
  String get clientTripsFilterUpcoming => 'Próximas';

  @override
  String get clientTripsFilterCurrent => 'Em curso';

  @override
  String get clientTripsFilterCompleted => 'Concluídas';

  @override
  String get clientTripsFilterDateRange => 'Selecionar datas';

  @override
  String get clientTripsFilterClearDates => 'Limpar';

  @override
  String get clientTripsSectionUpcoming => 'Próximas';

  @override
  String get clientTripsSectionCurrent => 'Em curso';

  @override
  String get clientTripsSectionCompleted => 'Concluídas';

  @override
  String get clientTripsFinalCostLabel => 'Custo final';

  @override
  String get clientTripsDateUnknown => 'Data indisponível';

  @override
  String get clientTripsEmptyTitle => 'Ainda não existem viagens';

  @override
  String get clientTripsEmptyBody =>
      'Assim que existirem viagens, verá aqui o histórico.';

  @override
  String get clientTripsPickupLabel => 'Recolha';

  @override
  String get clientTripsDestinationLabel => 'Destino';

  @override
  String get clientTripPickupTitle => 'Local de recolha';

  @override
  String get clientTripPickupBackToMapTooltip => 'Voltar ao mapa';

  @override
  String get clientTripPickupEditManuallyTooltip =>
      'Editar recolha manualmente';

  @override
  String get clientTripPickupPreparingTitle => 'A preparar a recolha';

  @override
  String get clientTripPickupPreparingMessage =>
      'A obter a sua localização atual para sugerir um ponto.';

  @override
  String get clientTripPickupRetry => 'Tentar novamente';

  @override
  String get clientTripPickupSearchLabel => 'Onde é a recolha?';

  @override
  String get clientTripLocationSearchHint => 'Escreve a morada ou local';

  @override
  String get clientTripPickupEmptyMessage => 'Introduz a recolha para começar.';

  @override
  String get clientTripLocationPermissionDenied =>
      'Permissão de localização negada.';

  @override
  String get clientTripPickupConfirmLabel => 'Confirmar recolha';

  @override
  String get clientTripPickupCurrentLocationLabel => 'A sua posição atual';

  @override
  String get clientTripDestinationTitle => 'Destino';

  @override
  String get clientTripDestinationSearchLabel => 'Para onde vamos?';

  @override
  String get clientTripRecentDestinationsTitle => 'Sugestões de destino';

  @override
  String get clientTripDestinationEmptyMessage =>
      'Introduz um destino para começar.';

  @override
  String get clientTripDestinationConfirmLabel => 'Confirmar destino';

  @override
  String get clientTripTransportTitle => 'Tipo de transporte';

  @override
  String get clientTripTransportSelectionTitle =>
      'Escolhe o tipo de transporte';

  @override
  String get clientTripTransportSelectionDescription =>
      'O preço será ajustado com base no tipo selecionado.';

  @override
  String get clientTripTransportContinue => 'Continuar';

  @override
  String get clientTripPreviewTitle => 'Pré-visualização da viagem';

  @override
  String get clientTripPreviewSummaryTitle => 'Resumo da viagem';

  @override
  String get clientTripPreviewCalculating => 'A calcular';

  @override
  String get clientTripPreviewPriceLabel => 'Preço estimado total';

  @override
  String get clientTripPreviewTransportTypeLabel => 'Tipo de transporte';

  @override
  String get clientTripPreviewDistanceLabel => 'Distância estimada';

  @override
  String get clientTripPreviewEtaLabel => 'Duração estimada';

  @override
  String get clientTripPreviewTransportTypeUnset => 'Tipo por definir';

  @override
  String get clientTripPreviewPickupUnset => 'Recolha por definir';

  @override
  String get clientTripPreviewDestinationUnset => 'Destino por definir';

  @override
  String get clientTripPreviewEstimationContext =>
      'Estimativa baseada na rota sugerida.';

  @override
  String get clientTripPreviewRequestTimeLabel => 'Horário do pedido';

  @override
  String get clientTripPreviewRecalculate => 'Recalcular';

  @override
  String get clientTripPreviewConfirm => 'Confirmar pedido de viagem';

  @override
  String get clientTripPreviewMapLoading => 'A carregar rota…';

  @override
  String get clientTripPreviewMapMissingData =>
      'Confirma a recolha e o destino para ver o mapa.';

  @override
  String get clientTripPreviewMapNoKey =>
      'Mapa indisponível sem chave Google Maps.';

  @override
  String get clientTripPreviewMultiplierFallback => 'Ajuste dinâmico';

  @override
  String get clientTripPreviewMultiplierHoliday => 'Feriado';

  @override
  String get clientTripPreviewMultiplierTimeRange => 'Faixa horária';

  @override
  String clientTripPreviewMultiplierBadge(Object reason, Object multiplier) {
    return 'Preço ajustado por $reason (×$multiplier)';
  }

  @override
  String get clientTripPreviewPriceDetailsToggle => 'Ver detalhe do preço';

  @override
  String get clientTripPreviewPriceBase => 'Tarifa base do tipo selecionado';

  @override
  String get clientTripPreviewPriceSubtotal => 'Subtotal';

  @override
  String clientTripPreviewPriceMultiplierAdjustment(
    Object reason,
    Object multiplier,
  ) {
    return 'Ajuste ao preço por $reason (×$multiplier)';
  }

  @override
  String get clientTripPreviewPriceTotal => 'Total estimado';

  @override
  String get clientTripPreviewPriceWaitingHint =>
      'Espera: 0 min (não incluído na estimativa).';

  @override
  String get clientTripPreviewPricePenaltiesHint =>
      'Penalizações: 0 (aplicadas só em casos específicos).';

  @override
  String get clientTripPreviewPriceFooterDisclaimer =>
      'O preço final pode variar consoante trânsito, percurso e tempo de espera.';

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
    return 'Hoje, $time';
  }

  @override
  String clientTripPreviewRequestTimeDate(Object time) {
    return '$time';
  }

  @override
  String clientTripPreviewUpdatedAgo(int minutes) {
    return 'Atualizado há $minutes min';
  }

  @override
  String clientTripPreviewPriceDistanceWithKm(Object distanceKm) {
    return 'Distância ($distanceKm km)';
  }

  @override
  String clientTripPreviewPriceDistanceFormula(
    Object distanceKm,
    Object perKm,
  ) {
    return 'Distância ($distanceKm km × $perKm/km)';
  }

  @override
  String get clientTripDetailTitle => 'Detalhe da viagem';

  @override
  String get clientTripDetailMissingTitle => 'Viagem indisponível';

  @override
  String get clientTripDetailMissingBody =>
      'Não foi possível encontrar esta viagem.';

  @override
  String get clientTripDetailError => 'Não foi possível carregar a viagem.';

  @override
  String get clientTripDetailMapTitle => 'Mapa da viagem';

  @override
  String get clientTripDetailMapUnavailable =>
      'Mapa indisponível sem chave Google Maps.';

  @override
  String get clientTripDetailMapLoading => 'A carregar rota…';

  @override
  String get clientTripDetailMapEmpty => 'Rota indisponível para esta viagem.';

  @override
  String get clientTripDetailMapError => 'Não foi possível carregar o mapa.';

  @override
  String get clientTripDetailTimelineTitle => 'Linha temporal';

  @override
  String get clientTripDetailTimelineLoading => 'A carregar eventos…';

  @override
  String get clientTripDetailTimelineEmpty => 'Sem eventos registados.';

  @override
  String get clientTripDetailTimelineError =>
      'Não foi possível carregar a linha temporal.';

  @override
  String get clientTripDetailReceiptTitle => 'Recibo';

  @override
  String get clientTripDetailReceiptNoMetering =>
      'Detalhes de medição indisponíveis.';

  @override
  String get clientTripDetailReceiptBase => 'Base';

  @override
  String get clientTripDetailReceiptDistance => 'Distância';

  @override
  String get clientTripDetailReceiptTime => 'Tempo';

  @override
  String get clientTripDetailReceiptWaiting => 'Espera';

  @override
  String get clientTripDetailReceiptPenalties => 'Penalizações';

  @override
  String get clientTripDetailReceiptSurcharge => 'Sobretaxa manual';

  @override
  String get clientTripDetailReceiptMultiplier => 'Ajuste dinâmico';

  @override
  String get clientTripDetailReceiptSubtotal => 'Subtotal';

  @override
  String get clientTripDetailReceiptDiscount => 'Desconto';

  @override
  String get clientTripDetailReceiptTotal => 'Total';

  @override
  String get clientTripDetailReceiptExportAction => 'Exportar PDF';

  @override
  String get clientTripDetailReceiptExportError =>
      'Não foi possível exportar o recibo.';

  @override
  String get clientTripDetailReceiptReferenceLabel => 'Referência da viagem';

  @override
  String get clientTripDetailChargedTitle => 'Cobrança';

  @override
  String get clientTripDetailChargedAmountLabel => 'Total cobrado';

  @override
  String get clientTripDetailBalanceUpdatedLabel => 'Saldo após cobrança';

  @override
  String get clientTripDetailBalanceLoading => 'A calcular saldo…';

  @override
  String get clientTripDetailBalanceUnavailable => 'Saldo indisponível';

  @override
  String get clientTripDriverInfoTitle => 'Informações do motorista';

  @override
  String get clientTripDriverInfoUnavailable => 'Indisponível';

  @override
  String clientTripDriverName(Object name) {
    return 'Motorista: $name';
  }

  @override
  String clientTripDriverVehicle(Object vehicle) {
    return 'Viatura: $vehicle';
  }

  @override
  String clientTripDriverPlate(Object plate) {
    return 'Matrícula: $plate';
  }

  @override
  String clientTripDriverPhone(Object phone) {
    return 'Contacto: $phone';
  }

  @override
  String get clientTripCurrentDriverInfoAction => 'Ver detalhes do motorista';

  @override
  String get clientTripRatingTitle => 'Avaliar viagem';

  @override
  String get clientTripRatingDescription =>
      'Como foi a tua experiência com o motorista?';

  @override
  String get clientTripRatingFeedbackLabel => 'Comentário (opcional)';

  @override
  String get clientTripRatingFeedbackHint =>
      'Partilha o que correu bem ou o que podemos melhorar.';

  @override
  String get clientTripRatingSubmit => 'Enviar avaliação';

  @override
  String get clientTripRatingSubmitting => 'A enviar avaliação...';

  @override
  String get clientTripRatingSuccess => 'Avaliação enviada. Obrigado!';

  @override
  String get clientTripRatingMissing =>
      'Seleciona uma classificação antes de enviar.';

  @override
  String get clientTripRatingInvalid =>
      'A avaliação deve ter entre 1 e 5 estrelas.';

  @override
  String get clientTripRatingClientMissing =>
      'Não foi possível associar o cliente à avaliação.';

  @override
  String get clientTripRatingError =>
      'Não foi possível enviar a avaliação. Tenta novamente.';

  @override
  String get clientTripRatingSummaryTitle => 'Avaliação enviada';

  @override
  String get adminDriverRatingsTitle => 'Avaliações do motorista';

  @override
  String adminDriverRatingsSubtitle(Object driverName) {
    return 'Resumo para $driverName';
  }

  @override
  String get adminDriverRatingsLoading => 'A carregar avaliações...';

  @override
  String get adminDriverRatingsError =>
      'Não foi possível carregar as avaliações.';

  @override
  String get adminDriverRatingsEmpty => 'Sem avaliações registadas.';

  @override
  String adminDriverRatingsAverage(Object average) {
    return 'Média: $average ★';
  }

  @override
  String adminDriverRatingsCount(Object count) {
    return '$count avaliações';
  }

  @override
  String get adminDriverRatingsDateUnavailable => 'Data indisponível';

  @override
  String adminDriverRatingsClient(Object clientName) {
    return 'Cliente: $clientName';
  }

  @override
  String get adminDriverRatingsClientUnknown => 'Cliente indisponível';

  @override
  String get adminDriverRatingsTripDetailUnavailable =>
      'Detalhe indisponível para esta avaliação.';

  @override
  String get adminDriverRatingsAction => 'Ver avaliações';

  @override
  String get tripPaymentPendingTitle => 'Pagamento pendente';

  @override
  String get tripPaymentPendingMessage =>
      'Estamos a processar o pagamento. Assim que estiver concluído, o recibo estará disponível.';

  @override
  String get tripPaymentFailedTitle => 'Pagamento falhou';

  @override
  String get tripPaymentFailedMessage =>
      'Não foi possível concluir o pagamento desta viagem. Tente novamente ou contacte o apoio.';

  @override
  String get tripPaymentRetryAction => 'Tentar novamente';

  @override
  String get tripPaymentRetryFailed =>
      'Não foi possível reenviar o pagamento. Tente novamente.';

  @override
  String get tripRequestTitle => 'Pedido de viagem';

  @override
  String get tripRequestLoading => 'A criar pedido de viagem...';

  @override
  String get tripRequestPendingDriver => 'A procurar o seu motorista...';

  @override
  String get tripRequestWaitingTitle => 'Atribuição do motorista';

  @override
  String get tripRequestDriverAssigned =>
      'Motorista atribuído. A aguardar confirmação.';

  @override
  String get tripRequestDriverDeclined =>
      'O motorista recusou o pedido. A procurar outro motorista...';

  @override
  String get tripRequestNoDriversAvailable =>
      'Pedido recusado — sem motoristas disponíveis.';

  @override
  String get tripRequestWaitingUpdate => 'A atualizar estado do pedido...';

  @override
  String get tripRequestWaitingDriverInfoTitle =>
      'Motorista atribuído (pendente)';

  @override
  String get tripRequestWaitingDriverNameLabel => 'Motorista:';

  @override
  String get tripRequestWaitingVehicleLabel => 'Viatura:';

  @override
  String get tripRequestWaitingDriverPhoneLabel => 'Contacto:';

  @override
  String get tripRequestCancelSearch => 'Cancelar pedido';

  @override
  String get tripRequestCancelHint =>
      'Pode cancelar sem custos enquanto o pedido não for aceite.';

  @override
  String get tripRequestCancelTitle => 'Cancelar pedido de viagem?';

  @override
  String get tripRequestCancelDescription =>
      'Vamos parar a procura de motorista e regressar à pré-visualização.';

  @override
  String get tripRequestCancelKeep => 'Manter pedido';

  @override
  String get tripRequestCancelConfirm => 'Cancelar';

  @override
  String get tripRequestCancelError =>
      'Não foi possível cancelar o pedido. Tenta novamente.';

  @override
  String get tripRequestSuccess =>
      'A ligar ao condutor. Já podes acompanhar a viagem.';

  @override
  String get tripRequestError =>
      'Não foi possível criar o pedido. Tenta novamente.';

  @override
  String get tripRequestMissingData =>
      'Confirma os detalhes da viagem para continuar.';

  @override
  String get tripRequestInsufficientFunds =>
      'Saldo insuficiente para pedir esta viagem.';

  @override
  String tripRequestLimitExceededDetailed(
    Object balanceBefore,
    Object debitAmount,
    Object creditLimit,
    Object balanceAfter,
  ) {
    return 'Saldo insuficiente para concluir o pedido. Saldo atual: $balanceBefore. Estimativa: $debitAmount. Limite de crédito: $creditLimit. Saldo após débito: $balanceAfter.';
  }

  @override
  String get tripRequestFailureDialogTitle => 'Não foi possível pedir a viagem';

  @override
  String tripRequestFailureDialogBody(Object reason) {
    return '$reason\n\nSe precisar de ajuda, contacte o suporte.';
  }

  @override
  String tripRequestFailureDialogBodyWithPhone(Object reason, Object phone) {
    return '$reason\n\nSe precisar de ajuda, contacte o suporte em $phone.';
  }

  @override
  String get tripRequestNoDrivers =>
      'Não há motoristas disponíveis neste momento.';

  @override
  String get tripRequestRetry => 'Tentar novamente';

  @override
  String get tripRequestTrackTrip => 'Acompanhar viagem';

  @override
  String get driverHomeTitle => 'Área do motorista';

  @override
  String get driverHomeHeadline => 'Pronto para começar?';

  @override
  String get driverHomeBody =>
      'Consulte as próximas rotas e o estado das recolhas.';

  @override
  String get driverHomeGoToDashboard => 'Ir para o painel';

  @override
  String get driverHomeGoToActiveTrip => 'Voltar à viagem ativa';

  @override
  String get driverAvailabilityTitle => 'Disponibilidade';

  @override
  String get driverAvailabilityAvailable => 'Disponível';

  @override
  String get driverAvailabilityOffline => 'Offline';

  @override
  String get driverAvailabilityActiveHint =>
      'A localização será partilhada com a central.';

  @override
  String get driverAvailabilityInactiveHint =>
      'Ative para receber novas viagens.';

  @override
  String get driverAvailabilityUpdating => 'A atualizar disponibilidade...';

  @override
  String get driverAvailabilityMissingDriverId =>
      'Inicie sessão para ativar a disponibilidade.';

  @override
  String get driverAvailabilityLoadError =>
      'Não foi possível carregar o estado do motorista.';

  @override
  String get driverAvailabilityUpdateError =>
      'Não foi possível atualizar a disponibilidade.';

  @override
  String get driverAvailabilityLocationError =>
      'Não foi possível iniciar a partilha de localização.';

  @override
  String get driverNoActiveTripTitle => 'Sem viagem ativa';

  @override
  String get driverNoActiveTripBody =>
      'Assim que existir uma viagem atribuída, aparecerá aqui.';

  @override
  String get driverIncomingRequestTitle => 'Pedido de recolha';

  @override
  String get driverIncomingRequestPickupLabel => 'Local de recolha';

  @override
  String get driverIncomingRequestDestinationLabel => 'Destino';

  @override
  String get driverIncomingRequestRouteLabel => 'Estimativa de rota';

  @override
  String get driverIncomingRequestRouteLoading => 'A calcular estimativa...';

  @override
  String driverIncomingRequestRouteEstimate(Object distance, Object duration) {
    return '$distance km · $duration min';
  }

  @override
  String get driverIncomingRequestAccept => 'Aceitar';

  @override
  String get driverIncomingRequestDecline => 'Recusar';

  @override
  String get driverIncomingRequestUpdating => 'A atualizar pedido...';

  @override
  String get driverIncomingRequestMissingDriverId =>
      'Inicie sessão para ver pedidos.';

  @override
  String get driverIncomingRequestLoadError =>
      'Não foi possível carregar pedidos atribuídos.';

  @override
  String get driverIncomingRequestRouteError =>
      'Não foi possível calcular a estimativa.';

  @override
  String get driverIncomingRequestActionError =>
      'Não foi possível atualizar o pedido.';

  @override
  String get driverIncomingRequestExpired => 'Este pedido já expirou.';

  @override
  String get driverActiveTripPickupLabel => 'Local de recolha';

  @override
  String get driverActiveTripRouteLabel => 'Rota até à recolha';

  @override
  String get driverActiveTripRouteToDestinationLabel => 'Rota até ao destino';

  @override
  String get driverActiveTripRouteLoading => 'A calcular rota...';

  @override
  String driverActiveTripRouteEstimate(Object distance, Object duration) {
    return '$distance km · $duration min';
  }

  @override
  String get driverActiveTripMarkArrived => 'Marcar chegada';

  @override
  String get driverActiveTripActions => 'Ações';

  @override
  String get driverActiveTripOpenNavigation => 'Abrir navegação';

  @override
  String get driverActiveTripOpeningNavigation => 'A abrir navegação...';

  @override
  String get driverActiveTripStartTrip => 'Iniciar viagem';

  @override
  String get driverActiveTripCancelButton => 'Cancelar viagem';

  @override
  String get driverActiveTripCancelTitle => 'Cancelar viagem';

  @override
  String get driverActiveTripCancelHint =>
      'Indica o motivo do cancelamento para registo.';

  @override
  String get driverActiveTripCancelReasonLabel => 'Motivo';

  @override
  String get driverActiveTripCancelReasonError =>
      'Indica o motivo para continuar.';

  @override
  String get driverActiveTripCancelConfirm => 'Confirmar cancelamento';

  @override
  String get driverActiveTripCancelDismiss => 'Manter viagem';

  @override
  String get driverActiveTripSurchargeAction => 'Adicionar sobretaxa';

  @override
  String get driverActiveTripSurchargeTitle => 'Adicionar sobretaxa';

  @override
  String get driverActiveTripSurchargeHint =>
      'Indica o valor e o motivo para pedir aprovação ao cliente.';

  @override
  String driverActiveTripSurchargeAmountLabel(Object currencySymbol) {
    return 'Valor ($currencySymbol)';
  }

  @override
  String get driverActiveTripSurchargeReasonLabel => 'Motivo';

  @override
  String get driverActiveTripSurchargeAmountError =>
      'Introduz um valor válido.';

  @override
  String get driverActiveTripSurchargeReasonError =>
      'Indica o motivo da sobretaxa.';

  @override
  String get driverActiveTripSurchargeSubmit => 'Enviar para aprovação';

  @override
  String get driverActiveTripSurchargeDismiss => 'Cancelar';

  @override
  String get driverActiveTripSurchargeSubmitting => 'A enviar sobretaxa...';

  @override
  String get driverActiveTripArrivedDestination => 'Cheguei ao destino';

  @override
  String get driverActiveTripStepCancel => 'Voltar';

  @override
  String get driverActiveTripMarkArrivedTitle => 'Confirmar chegada à recolha';

  @override
  String get driverActiveTripMarkArrivedMessage =>
      'Confirme apenas quando estiver no local de recolha e pronto para receber o cliente.';

  @override
  String get driverActiveTripMarkArrivedConfirm => 'Confirmar chegada';

  @override
  String get driverActiveTripStartTripTitle => 'Iniciar viagem';

  @override
  String get driverActiveTripStartTripMessage =>
      'Confirme apenas quando o cliente estiver na viatura.';

  @override
  String get driverActiveTripStartTripConfirm => 'Iniciar viagem';

  @override
  String get driverActiveTripArrivedDestinationTitle =>
      'Confirmar chegada ao destino';

  @override
  String get driverActiveTripArrivedDestinationMessage =>
      'Esta ação termina a viagem e inicia a cobrança ao cliente.';

  @override
  String get driverActiveTripArrivedDestinationConfirm => 'Terminar viagem';

  @override
  String get driverActiveTripUpdating => 'A atualizar viagem...';

  @override
  String get driverActiveTripMapLoading => 'A carregar rota...';

  @override
  String get driverActiveTripMapMissingKey => 'Ative o mapa para ver a rota.';

  @override
  String get driverActiveTripCenterMap => 'Centrar mapa';

  @override
  String get driverActiveTripPickupMarker => 'Recolha';

  @override
  String get driverActiveTripDriverMarker => 'Motorista';

  @override
  String get driverActiveTripStatusEnRoute => 'A caminho da recolha';

  @override
  String get driverActiveTripStatusArrived => 'Chegou ao local de recolha';

  @override
  String get driverActiveTripStatusInTrip => 'Viagem iniciada';

  @override
  String get driverActiveTripStatusArrivedDestination => 'Chegada ao destino';

  @override
  String get driverActiveTripStatusExtensionWindow => 'Janela de extensão';

  @override
  String get driverActiveTripStatusCancelledByClient =>
      'Cancelada pelo cliente';

  @override
  String get driverActiveTripStatusCancelledByDriver =>
      'Cancelada pelo motorista';

  @override
  String get driverActiveTripStatusNoShow => 'Cliente não compareceu';

  @override
  String get driverActiveTripMissingDriverId =>
      'Inicie sessão para ver a viagem ativa.';

  @override
  String get driverActiveTripLoadError =>
      'Não foi possível carregar a viagem ativa.';

  @override
  String get driverActiveTripRouteError => 'Não foi possível calcular a rota.';

  @override
  String get driverActiveTripActionError =>
      'Não foi possível atualizar a viagem.';

  @override
  String get driverActiveTripLocationError =>
      'Não foi possível atualizar a localização.';

  @override
  String get driverExtensionRequestTitle => 'Tempo extra';

  @override
  String get driverExtensionRequestWaiting => 'A aguardar pedido do cliente.';

  @override
  String get driverExtensionRequestPending =>
      'O cliente pediu mais tempo. Pode aceitar ou recusar.';

  @override
  String get driverExtensionRequestAccepted =>
      'Tempo extra aceite. A contagem de espera continua.';

  @override
  String get driverExtensionRequestDeclined =>
      'Pedido de tempo extra recusado.';

  @override
  String get driverExtensionRequestAccept => 'Aceitar';

  @override
  String get driverExtensionRequestDecline => 'Recusar';

  @override
  String get adminHomeTitle => 'Área de administração';

  @override
  String get adminHomeHeadline => 'Visão geral da operação.';

  @override
  String get adminHomeBody =>
      'Acompanhe indicadores, equipas e alertas críticos.';

  @override
  String get adminHomeModulesTitle => 'Módulos de gestão';

  @override
  String get adminStatusMissingConfigTitle => 'Configurações críticas em falta';

  @override
  String get adminStatusMissingConfigBody =>
      'Antes de continuar, conclua as configurações essenciais para garantir a operação.';

  @override
  String get adminStatusMissingConfigCtaTariffs => 'Abrir tarifários';

  @override
  String get adminStatusMissingConfigCancellationPolicy =>
      'Política de cancelamento';

  @override
  String get adminStatusMissingConfigDefaultTariff => 'Tarifário base';

  @override
  String get adminStatusMissingConfigCurrency => 'Configuração cambial (FX)';

  @override
  String get adminStatusMissingConfigUnknown => 'Configuração por definir';

  @override
  String get adminStatusMissingConfigCtaCurrency => 'Abrir câmbio';

  @override
  String get adminStatusMissingConfigOperationalMonitoring =>
      'Configuração de monitorização operacional';

  @override
  String get adminStatusMissingConfigCtaOperationalMonitoring =>
      'Configurar monitorização operacional';

  @override
  String get adminUsersTitle => 'Utilizadores';

  @override
  String get adminUsersDescription =>
      'Gira perfis, funções e acessos da equipa.';

  @override
  String get adminUsersHeadline => 'Gestão de contas e permissões.';

  @override
  String get adminUsersPrimaryAction => 'Adicionar utilizador';

  @override
  String get adminUsersListTitle => 'Equipa';

  @override
  String get adminUsersEmptyTitle => 'Sem utilizadores ainda.';

  @override
  String get adminUsersEmptyDescription =>
      'Crie o primeiro utilizador para começar.';

  @override
  String get adminUsersLoadingMessage => 'A carregar utilizadores...';

  @override
  String get adminUsersLoadErrorTitle =>
      'Não foi possível carregar os utilizadores.';

  @override
  String get adminUsersLoadErrorAction => 'Tentar novamente';

  @override
  String get adminUsersCreateTitle => 'Novo utilizador';

  @override
  String get adminUsersEditTitle => 'Editar utilizador';

  @override
  String get adminUsersNameLabel => 'Nome';

  @override
  String get adminUsersEmailLabel => 'Email';

  @override
  String get adminUsersPhoneLabel => 'Telefone';

  @override
  String get adminUsersPasswordLabel => 'Palavra-passe temporária';

  @override
  String get adminUsersRoleLabel => 'Função';

  @override
  String get adminUsersActiveToggle => 'Conta ativa';

  @override
  String get adminUsersDriverAvailabilityToggle =>
      'Disponibilidade do motorista';

  @override
  String get adminUsersPhotoLabel => 'Fotografia do utilizador';

  @override
  String get adminUsersPhotoHelper =>
      'Adicione uma fotografia para identificar rapidamente o utilizador.';

  @override
  String get adminUsersPhotoAddAction => 'Adicionar fotografia';

  @override
  String get adminUsersPhotoChangeAction => 'Alterar fotografia';

  @override
  String get adminUsersCreateAction => 'Criar utilizador';

  @override
  String get adminUsersSaveAction => 'Guardar alterações';

  @override
  String get adminUsersMissingFieldsError => 'Preencha os campos obrigatórios.';

  @override
  String get adminUsersEmailInUseError =>
      'Este email já está associado a uma conta.';

  @override
  String get adminUsersWeakPasswordError =>
      'A palavra-passe deve ter pelo menos 6 caracteres.';

  @override
  String get adminUsersInvalidEmailError => 'O email introduzido não é válido.';

  @override
  String get adminUsersOperationNotAllowedError =>
      'Não é possível criar contas neste momento. Contacte o suporte.';

  @override
  String get adminUsersRequestFailedError =>
      'Não foi possível guardar. Tente novamente.';

  @override
  String get adminUsersCreateSuccess => 'Utilizador criado.';

  @override
  String get adminUsersUpdateSuccess => 'Utilizador atualizado.';

  @override
  String get adminUsersRoleClient => 'Cliente';

  @override
  String get adminUsersRoleDriver => 'Motorista';

  @override
  String get adminUsersRoleManager => 'Gestor';

  @override
  String get adminUsersRoleAdmin => 'Administrador';

  @override
  String get adminUsersActiveLabel => 'Ativo';

  @override
  String get adminUsersInactiveLabel => 'Inativo';

  @override
  String get adminUsersDriverAvailableLabel => 'Disponível';

  @override
  String get adminUsersDriverUnavailableLabel => 'Indisponível';

  @override
  String get adminFleetTitle => 'Frota';

  @override
  String get adminFleetDescription =>
      'Acompanhe veículos, estado e disponibilidade.';

  @override
  String get adminFleetHeadline => 'Gestão de viaturas e capacidade.';

  @override
  String get adminFleetPrimaryAction => 'Adicionar viatura';

  @override
  String get adminFleetListTitle => 'Viaturas registadas';

  @override
  String get adminFleetEmptyTitle => 'Sem viaturas registadas.';

  @override
  String get adminFleetEmptyDescription =>
      'Adicione a primeira viatura para começar.';

  @override
  String get adminFleetLoadingMessage => 'A carregar viaturas...';

  @override
  String get adminFleetLoadErrorTitle =>
      'Não foi possível carregar as viaturas.';

  @override
  String get adminFleetLoadErrorAction => 'Tentar novamente';

  @override
  String get adminFleetCreateTitle => 'Nova viatura';

  @override
  String get adminFleetEditTitle => 'Editar viatura';

  @override
  String get adminFleetPlateLabel => 'Matrícula';

  @override
  String get adminFleetModelLabel => 'Modelo';

  @override
  String get adminFleetCapacityLabel => 'Capacidade';

  @override
  String get adminFleetDefaultTransportLabel =>
      'Tipo de transporte predefinido';

  @override
  String get adminFleetDefaultTransportPlaceholder => 'Sem preferência';

  @override
  String get adminFleetNotesLabel => 'Notas';

  @override
  String get adminFleetActiveToggle => 'Viatura ativa';

  @override
  String get adminFleetPhotoLabel => 'Fotografia da viatura';

  @override
  String get adminFleetPhotoHelper =>
      'Carregue uma imagem para facilitar a identificação.';

  @override
  String get adminFleetPhotoAddAction => 'Adicionar fotografia';

  @override
  String get adminFleetPhotoChangeAction => 'Alterar fotografia';

  @override
  String get adminFleetCreateAction => 'Criar viatura';

  @override
  String get adminFleetSaveAction => 'Guardar alterações';

  @override
  String get adminFleetMissingFieldsError =>
      'Preencha matrícula, modelo e capacidade.';

  @override
  String get adminFleetRequestFailedError =>
      'Não foi possível guardar. Tente novamente.';

  @override
  String get adminFleetCreateSuccess => 'Viatura criada.';

  @override
  String get adminFleetUpdateSuccess => 'Viatura atualizada.';

  @override
  String get adminFleetDeleteSuccess => 'Viatura removida.';

  @override
  String get adminFleetDeleteAction => 'Apagar viatura';

  @override
  String get adminFleetDeleteTitle => 'Remover viatura';

  @override
  String get adminFleetDeleteDescription =>
      'Tem a certeza de que pretende remover esta viatura?';

  @override
  String get adminFleetDeleteCancel => 'Cancelar';

  @override
  String get adminFleetDeleteConfirm => 'Remover';

  @override
  String get adminFleetActiveLabel => 'Ativa';

  @override
  String get adminFleetInactiveLabel => 'Inativa';

  @override
  String get adminTariffsTitle => 'Tarifários';

  @override
  String get adminTariffsDescription =>
      'Defina preços, regras e ajustes sazonais.';

  @override
  String get adminTariffsBaseSectionTitle => 'Tarifas base';

  @override
  String get adminTariffsBaseSectionDescription =>
      'Defina os valores base cobrados na viagem.';

  @override
  String get adminTariffsBaseFeeLabel => 'Preço mínimo da viagem';

  @override
  String get adminTariffsDistanceTiersSectionTitle => 'Faixas de preço por km';

  @override
  String get adminTariffsDistanceTiersSectionDescription =>
      'Configure entre 1 e 5 faixas contínuas. O fim da última faixa é aberto.';

  @override
  String get adminTariffsDistanceTierCountLabel => 'Número de faixas';

  @override
  String get adminTariffsDistanceTierEndKmLabel => 'Fim da faixa (km)';

  @override
  String adminTariffsDistanceTierLabel(Object index) {
    return 'Faixa $index';
  }

  @override
  String adminTariffsDistanceTierStartHint(Object startKm) {
    return 'Início da faixa: $startKm km';
  }

  @override
  String adminTariffsDistanceTierOpenRange(Object startKm) {
    return 'Faixa aberta a partir de $startKm km';
  }

  @override
  String get adminTariffsDistanceTierLockedNote =>
      'Preencha primeiro a faixa anterior.';

  @override
  String get adminTariffsDistanceTierLockedSemantics =>
      'Faixa bloqueada. Preencha primeiro a faixa anterior.';

  @override
  String adminTariffsDistanceTierBlockedMissingSingle(Object fields) {
    return 'Falta: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedMissingMultiple(Object fields) {
    return 'Faltam: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedInvalid(Object fields) {
    return 'Corrija: $fields';
  }

  @override
  String adminTariffsDistanceTierBlockedMixed(Object fields) {
    return 'Complete/corrija: $fields';
  }

  @override
  String get adminTariffsDistanceTierBlockedTapError =>
      'Complete a faixa anterior para continuar.';

  @override
  String get adminTariffsPerKmFeeLabel => 'Preço por km';

  @override
  String get adminTariffsPerWaitMinFeeLabel => 'Preço por minuto de espera';

  @override
  String get adminTariffsPenaltySectionTitle => 'Taxas de penalização';

  @override
  String get adminTariffsPenaltySectionDescription =>
      'Configure taxas para cancelamentos e faltas.';

  @override
  String get adminTariffsPenaltyLateCancellationLabel => 'Cancelamento tardio';

  @override
  String get adminTariffsPenaltyNoShowLabel => 'Não comparência';

  @override
  String get adminTariffsCurrencyMismatchError =>
      'Tarifário com moedas inconsistentes. Sem conversão cambial, a edição requer moeda única.';

  @override
  String get adminTariffsMultiplierSectionTitle => 'Multiplicadores dinâmicos';

  @override
  String get adminTariffsMultiplierSectionDescription =>
      'No início da viagem, o multiplicador do transporte acumula com a faixa horária e com o feriado quando ambos coincidirem. Na faixa horária pode definir até 5 períodos sem sobreposição.';

  @override
  String get adminTariffsTimeRangeMultiplierTitle => 'Por faixa horária';

  @override
  String get adminTariffsTimeRangeStartLabel => 'Hora de início';

  @override
  String get adminTariffsTimeRangeEndLabel => 'Hora de fim';

  @override
  String get adminTariffsTimeRangeMultiplierLabel => 'Multiplicador';

  @override
  String get adminTariffsTimeRangeEmpty => 'Sem períodos horários definidos.';

  @override
  String get adminTariffsTimeRangeAddPeriod => 'Adicionar período';

  @override
  String get adminTariffsTimeRangeRemovePeriod => 'Remover';

  @override
  String adminTariffsTimeRangePeriodLabel(Object index) {
    return 'Período $index';
  }

  @override
  String get adminTariffsTimeRangeMaxPeriodsError =>
      'Só pode definir até 5 períodos horários.';

  @override
  String adminTariffsTimeRangeLegacyOverflowError(Object maxPeriods) {
    return 'Existem mais de $maxPeriods períodos guardados. Remova períodos para guardar.';
  }

  @override
  String get adminTariffsTimeRangeMissingPeriodsError =>
      'Adicione pelo menos um período horário.';

  @override
  String get adminTariffsTimeRangeInvalidPeriodError =>
      'Defina horas válidas (início e fim diferentes).';

  @override
  String get adminTariffsTimeRangeInvalidMultiplierError =>
      'Multiplicador inválido. Use um valor entre 0,50 e 3,00.';

  @override
  String get adminTariffsTimeRangeOverlapError =>
      'Os períodos horários não podem sobrepor-se.';

  @override
  String get adminTariffsHolidayMultiplierTitle => 'Feriados';

  @override
  String get adminTariffsHolidayMultiplierLabel => 'Multiplicador';

  @override
  String get adminTariffsHolidayEmpty => 'Sem feriados definidos.';

  @override
  String get adminTariffsHolidayAddDate => 'Adicionar data';

  @override
  String get adminTariffsSaveAction => 'Guardar tarifário';

  @override
  String get adminTariffsSaveSuccess => 'Tarifário atualizado.';

  @override
  String get adminTariffsSaveError =>
      'Não foi possível guardar. Tente novamente.';

  @override
  String get adminTariffsLoadError => 'Não foi possível carregar o tarifário.';

  @override
  String get adminTariffsInvalidSchemaError =>
      'O tarifário guardado tem um formato antigo. Atualize o documento Firestore de tarifas para continuar.';

  @override
  String get adminTariffsMissingFieldsError =>
      'Preencha todos os valores numéricos.';

  @override
  String get adminBalancesTitle => 'Saldos';

  @override
  String get adminBalancesHeadline => 'Saldos de clientes';

  @override
  String get adminBalancesDescription =>
      'Controle saldos, limites e operações pendentes.';

  @override
  String get adminBalancesListTitle => 'Clientes';

  @override
  String get adminBalancesLoadingMessage => 'A carregar saldos...';

  @override
  String get adminBalancesEmptyTitle => 'Sem saldos disponíveis';

  @override
  String get adminBalancesEmptyDescription =>
      'Ainda não existem clientes com saldo registado.';

  @override
  String get adminBalancesLoadErrorTitle =>
      'Não foi possível carregar os saldos.';

  @override
  String get adminBalancesLoadErrorAction => 'Tentar novamente';

  @override
  String get adminBalancesCurrentBalance => 'Saldo atual';

  @override
  String get adminBalancesDebtLimit => 'Limite de dívida';

  @override
  String get adminBalancesAdjustAction => 'Ajustar saldo';

  @override
  String get adminBalancesAdjustTitle => 'Ajuste manual de saldo';

  @override
  String get adminBalancesAdjustAmountLabel => 'Valor';

  @override
  String get adminBalancesAdjustAmountHint => 'Ex.: 25,00';

  @override
  String get adminBalancesAdjustReasonLabel => 'Motivo';

  @override
  String get adminBalancesAdjustReasonHint => 'Indique o motivo do ajuste';

  @override
  String get adminBalancesAdjustSubmitting => 'A registar...';

  @override
  String get adminBalancesAdjustConfirm => 'Confirmar ajuste';

  @override
  String get adminBalancesAdjustCredit => 'Crédito';

  @override
  String get adminBalancesAdjustDebit => 'Débito';

  @override
  String get adminBalancesAnonymousClient => 'Cliente sem nome';

  @override
  String get adminBalancesAdjustSuccess => 'Ajuste registado.';

  @override
  String get adminBalancesAdjustMissingFields =>
      'Indique o valor e o motivo do ajuste.';

  @override
  String get adminBalancesAdjustInvalidAmount => 'Introduza um valor válido.';

  @override
  String get adminBalancesAdjustMissingFx =>
      'Configuração cambial indisponível para converter para EUR.';

  @override
  String get adminBalancesAdjustMissingAdmin =>
      'Sessão de administrador indisponível.';

  @override
  String get adminBalancesAdjustRequestFailed =>
      'Não foi possível registar o ajuste.';

  @override
  String get adminBalancesAdjustEurEquivalentUnknown => '≈ EUR indisponível';

  @override
  String adminBalancesAdjustEurEquivalentValue(Object equivalent) {
    return '≈ $equivalent';
  }

  @override
  String get adminCurrencySettingsTitle => 'Configuração cambial';

  @override
  String get adminCurrencySettingsDescription =>
      'Defina as taxas FX usadas pela visualização em CVE e USD.';

  @override
  String get adminCurrencySettingsHeadline => 'Taxas de conversão';

  @override
  String get adminCurrencySettingsLoadError =>
      'Não foi possível carregar a configuração cambial.';

  @override
  String get adminCurrencySettingsMissingConfigWarning =>
      'Configuração cambial em falta. A app usa EUR como fallback até guardar taxas válidas.';

  @override
  String get adminCurrencySettingsInvalidConfigWarning =>
      'Configuração cambial inválida. A app usa EUR como fallback até corrigir as taxas.';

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
      'Última atualização indisponível.';

  @override
  String adminCurrencySettingsLastUpdated(Object dateLabel, Object updatedBy) {
    return 'Última atualização: $dateLabel por $updatedBy';
  }

  @override
  String get adminCurrencySettingsValidationInvalid =>
      'Preencha valores numéricos válidos para as taxas.';

  @override
  String get adminCurrencySettingsValidationRange =>
      'As taxas devem ser positivas e menores que 1.';

  @override
  String get adminCurrencySettingsValidationMissingAdmin =>
      'Não foi possível identificar o administrador autenticado.';

  @override
  String get adminCurrencySettingsSaveAction => 'Guardar taxas';

  @override
  String get adminCurrencySettingsSaving => 'A guardar...';

  @override
  String get adminCurrencySettingsSaveSuccess =>
      'Taxas cambiais guardadas com sucesso.';

  @override
  String get adminCurrencySettingsSaveError =>
      'Não foi possível guardar as taxas cambiais.';

  @override
  String get adminReportsTitle => 'Relatórios';

  @override
  String get adminReportsDescription =>
      'Analise métricas de operação e desempenho.';

  @override
  String get adminReportsTabSummary => 'Resumo';

  @override
  String get adminReportsTabTripExplorer => 'Explorador de viagens';

  @override
  String get adminReportsTabClientStatement => 'Extrato do cliente';

  @override
  String get adminAuditLogTitle => 'Registo de auditoria';

  @override
  String get adminAuditLogHeadline => 'Histórico de ajustes';

  @override
  String get adminAuditLogDescription =>
      'Consulte eventos críticos e histórico de ações.';

  @override
  String get adminAuditLogLoadingMessage => 'A carregar registos...';

  @override
  String get adminAuditLogEmptyTitle => 'Sem registos';

  @override
  String get adminAuditLogEmptyDescription =>
      'Ainda não existem ajustes registados.';

  @override
  String get adminAuditLogLoadErrorTitle =>
      'Não foi possível carregar a auditoria.';

  @override
  String get adminAuditLogLoadErrorAction => 'Tentar novamente';

  @override
  String get adminAuditLogCreditLabel => 'Crédito';

  @override
  String get adminAuditLogDebitLabel => 'Débito';

  @override
  String get adminAuditLogAdminLabel => 'Administrador';

  @override
  String get adminAuditLogTimestampUnavailable => 'Hora indisponível';

  @override
  String get adminAuditTitle => 'Auditoria';

  @override
  String get adminAuditHeadline => 'Auditoria de ações';

  @override
  String get adminAuditDescription =>
      'Veja quem ajustou saldos e tarifas, com detalhe antes e depois.';

  @override
  String get adminAuditFiltersTitle => 'Filtros';

  @override
  String get adminAuditFiltersActionTypeLabel => 'Tipo de ação';

  @override
  String get adminAuditFiltersActionTypeAll => 'Todas as ações';

  @override
  String get adminAuditFiltersActionTypeBalance => 'Ajustes de saldo';

  @override
  String get adminAuditFiltersActionTypeTariff => 'Edições de tarifa';

  @override
  String get adminAuditFiltersActionTypeSurcharge => 'Sobretaxas de viagem';

  @override
  String get adminAuditFiltersDateLabel => 'Intervalo de datas';

  @override
  String get adminAuditFiltersDateConfirm => 'Aplicar';

  @override
  String get adminAuditFiltersDateCancel => 'Cancelar';

  @override
  String get adminAuditFiltersAdminLabel => 'Email do administrador';

  @override
  String get adminAuditFiltersAdminHint => 'Email do administrador';

  @override
  String get adminAuditResultsTitle => 'Registos';

  @override
  String get adminAuditLoadingMessage => 'A carregar auditoria...';

  @override
  String get adminAuditEmptyTitle => 'Sem registos';

  @override
  String get adminAuditEmptyDescription =>
      'Não existem ações no período selecionado.';

  @override
  String get adminAuditErrorTitle => 'Não foi possível carregar a auditoria.';

  @override
  String get adminAuditErrorAction => 'Tentar novamente';

  @override
  String get adminAuditActionBalanceAdjustment => 'Ajuste de saldo';

  @override
  String get adminAuditActionTariffEdit => 'Edição de tarifa';

  @override
  String get adminAuditActionTripSurcharge => 'Sobretaxa de viagem';

  @override
  String get adminAuditDetailTitle => 'Detalhe de auditoria';

  @override
  String get adminAuditDetailSectionAction => 'Resumo da ação';

  @override
  String get adminAuditDetailSectionReason => 'Motivo';

  @override
  String get adminAuditDetailSectionValues => 'Antes e depois';

  @override
  String get adminAuditDetailFieldLabel => 'Campo';

  @override
  String get adminAuditDetailBeforeLabel => 'Antes';

  @override
  String get adminAuditDetailAfterLabel => 'Depois';

  @override
  String get adminAuditDetailNoValues => 'Sem valores para apresentar.';

  @override
  String get adminAuditDetailAdminLabel => 'Administrador';

  @override
  String get adminAuditDetailDateLabel => 'Data';

  @override
  String get adminAuditDetailSubjectLabel => 'Alvo';

  @override
  String get adminAuditDetailReasonUnavailable => 'Motivo não indicado.';

  @override
  String get adminAuditAdminLabel => 'Administrador';

  @override
  String get adminAuditSubjectLabel => 'Alvo';

  @override
  String get adminAuditTimestampUnavailable => 'Hora indisponível';

  @override
  String get adminAuditFieldBalance => 'Saldo';

  @override
  String get adminAuditFieldDebtLimit => 'Limite de dívida';

  @override
  String get adminAuditFieldBaseFare => 'Tarifa base';

  @override
  String get adminAuditFieldPerKm => 'Preço por km';

  @override
  String get adminAuditFieldPerWaitMinute => 'Preço por minuto de espera';

  @override
  String get adminAuditFieldDistanceTiers => 'Faixas de preço por km';

  @override
  String get adminAuditFieldLateCancellation =>
      'Penalização por cancelamento tardio';

  @override
  String get adminAuditFieldNoShow => 'Penalização por não comparência';

  @override
  String get adminAuditFieldMultiplierRules => 'Regras de multiplicador';

  @override
  String get adminAuditFieldTripSurchargeStatus => 'Estado da sobretaxa';

  @override
  String get adminAuditFieldTripSurchargeAmount => 'Valor da sobretaxa';

  @override
  String get adminAuditTripSurchargeStatusRequested => 'Pendente';

  @override
  String get adminAuditTripSurchargeStatusApproved => 'Aprovada';

  @override
  String get adminAuditTripSurchargeStatusRejected => 'Rejeitada';

  @override
  String get adminAuditTripSurchargeStatusNone => 'Sem sobretaxa';

  @override
  String get welcomeTitle => 'Bem-vindo.';

  @override
  String get welcomeSubtitle =>
      'Faça login para continuar a planear as suas viagens.';

  @override
  String get welcomeLoginCta => 'Entrar';

  @override
  String get onboardingRequestTripsTitle => 'Peça viagens em segundos.';

  @override
  String get onboardingRequestTripsDescription =>
      'Solicite deslocações com detalhes claros e veja o estado de cada pedido.';

  @override
  String get onboardingTrackDriverTitle => 'Acompanhe o motorista.';

  @override
  String get onboardingTrackDriverDescription =>
      'Siga o percurso em tempo real para saber quando o motorista chega.';

  @override
  String get onboardingBalanceTitle => 'Saldo interno sempre visível.';

  @override
  String get onboardingBalanceDescription =>
      'Controle o saldo disponível e prepare-se para as próximas viagens.';

  @override
  String get onboardingBackCta => 'Voltar';

  @override
  String get onboardingNextCta => 'Seguinte';

  @override
  String get onboardingFinishCta => 'Começar';

  @override
  String get onboardingLoadingMessage => 'A preparar o onboarding...';

  @override
  String get onboardingErrorTitle => 'Não foi possível abrir o onboarding.';

  @override
  String get onboardingErrorDescription =>
      'Verifique a ligação e tente novamente.';

  @override
  String get onboardingErrorRetry => 'Tentar novamente';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get settingsDescription =>
      'Ajuste preferências e mantenha a app pronta para si.';

  @override
  String get settingsCurrencySectionTitle => 'Moeda de visualização';

  @override
  String get settingsCurrencySectionDescription =>
      'Escolha em que moeda pretende ver os valores na app.';

  @override
  String get settingsCurrencyCve => 'Escudo cabo-verdiano (CVE)';

  @override
  String get settingsCurrencyEur => 'Euro (€)';

  @override
  String get settingsCurrencyUsd => 'Dólar dos EUA (US\$)';

  @override
  String get settingsLanguageSectionTitle => 'Idioma';

  @override
  String get settingsLanguageSectionDescription =>
      'Escolha o idioma da aplicação. Pode repor para o idioma do dispositivo a qualquer momento.';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguagePortuguesePortugal => 'Português (Portugal)';

  @override
  String get settingsLanguageSpanish => 'Español';

  @override
  String settingsLanguageFollowingDevice(Object language) {
    return 'A seguir o idioma do dispositivo: $language.';
  }

  @override
  String settingsLanguageManualOverride(Object language) {
    return 'Idioma definido manualmente: $language.';
  }

  @override
  String get settingsLanguageResetToDeviceAction =>
      'Repor para idioma do dispositivo';

  @override
  String get settingsLanguageResetToDeviceDone =>
      'Idioma reposto para o do dispositivo.';

  @override
  String get settingsAccountSection => 'Conta';

  @override
  String get settingsSignOutTitle => 'Terminar sessão';

  @override
  String get settingsSignOutDescription =>
      'Tem a certeza de que pretende terminar sessão?';

  @override
  String get settingsSignOutCancel => 'Cancelar';

  @override
  String get settingsSignOutAction => 'Terminar sessão';

  @override
  String get settingsSignOutLoading => 'A terminar sessão...';

  @override
  String get settingsSignOutError =>
      'Não foi possível terminar sessão. Tente novamente.';

  @override
  String get settingsDeveloperSection => 'Ferramentas de desenvolvimento';

  @override
  String get settingsDriverLocationSimulationTitle =>
      'Simulação de localização (demo)';

  @override
  String get settingsDriverLocationSimulationDescription =>
      'Disponível apenas em ambiente de desenvolvimento. No dispositivo do motorista, publica movimento simulado em direção à recolha na viagem ativa, sem marcar chegada automaticamente.';

  @override
  String get settingsDriverLocationSimulationSwitchLabel =>
      'Simular movimento do motorista';

  @override
  String get settingsResetOnboarding => 'Repor onboarding';

  @override
  String get settingsResetDone => 'Onboarding reposto.';

  @override
  String get loginTitle => 'Iniciar sessão';

  @override
  String get loginSubtitle => 'Aceda à sua conta para continuar.';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Palavra-passe';

  @override
  String get loginSubmit => 'Entrar';

  @override
  String get loginLoading => 'A iniciar sessão...';

  @override
  String get loginForgotPassword => 'Esqueceu-se da palavra-passe?';

  @override
  String get loginErrorMissingFields =>
      'Preencha o email e a palavra-passe para continuar.';

  @override
  String get loginErrorGeneric =>
      'Não foi possível iniciar sessão. Tente novamente.';

  @override
  String get forgotPasswordTitle => 'Recuperar palavra-passe';

  @override
  String get forgotPasswordSubtitle =>
      'Introduza o seu email para receber o link de reposição.';

  @override
  String get forgotPasswordEmailLabel => 'Email';

  @override
  String get forgotPasswordSubmit => 'Enviar link de reposição';

  @override
  String get forgotPasswordLoading => 'A enviar pedido de reposição...';

  @override
  String get forgotPasswordErrorMissingEmail =>
      'Indique o seu email para continuar.';

  @override
  String get forgotPasswordErrorGeneric =>
      'Não foi possível enviar o pedido. Tente novamente.';

  @override
  String get chatSendMessageFailedError =>
      'Não foi possível enviar a mensagem.';

  @override
  String get forgotPasswordRequestSentNotice =>
      'Se o email existir, enviámos um link para repor a palavra-passe.';

  @override
  String get clientTripCurrentTitle => 'Viagem em curso';

  @override
  String get clientTripCurrentEmptyTitle => 'Sem viagem ativa';

  @override
  String get clientTripCurrentEmptyDescription =>
      'Assim que iniciares uma viagem, vais poder acompanhá-la aqui.';

  @override
  String get clientTripCurrentContactDriverButton => 'Contactar motorista';

  @override
  String get clientTripCurrentDetailsAction => 'Detalhes da viagem';

  @override
  String get clientTripCurrentContactDriverTitle => 'Contacto do motorista';

  @override
  String clientTripCurrentContactDriverPhone(Object phone) {
    return 'Podes ligar para $phone.';
  }

  @override
  String get clientTripCurrentContactDriverUnavailable =>
      'Telefone não disponível.';

  @override
  String get clientTripCurrentContactDriverClose => 'Fechar';

  @override
  String get clientTripCurrentPickupRouteTitle => 'Rota até à recolha';

  @override
  String get clientTripCurrentDestinationRouteTitle => 'Rota até ao destino';

  @override
  String get clientTripCurrentPickupEtaLabel => 'ETA';

  @override
  String get clientTripCurrentPickupDistanceLabel => 'Distância restante';

  @override
  String get clientTripCurrentRouteLoading => 'A calcular';

  @override
  String get clientTripCurrentRouteUnavailable => 'Indisponível';

  @override
  String clientTripEtaPickupReady(Object minutes) {
    return 'Chega em $minutes min';
  }

  @override
  String get clientTripEtaPickupLoading => 'A calcular chegada…';

  @override
  String get clientTripEtaPickupUnavailable => 'Chegada indisponível';

  @override
  String clientTripEtaDestinationReady(Object minutes) {
    return 'Destino em $minutes min';
  }

  @override
  String get clientTripEtaDestinationLoading =>
      'A calcular chegada ao destino…';

  @override
  String get clientTripEtaDestinationUnavailable =>
      'Chegada ao destino indisponível';

  @override
  String get clientTripCurrentDriverInfoTitle => 'Motorista e viatura';

  @override
  String get clientTripCurrentDriverInfoUnavailable => 'Por confirmar';

  @override
  String clientTripCurrentDriverName(Object name) {
    return 'Motorista: $name';
  }

  @override
  String clientTripCurrentVehicleName(Object vehicle) {
    return 'Veículo: $vehicle';
  }

  @override
  String clientTripCurrentVehiclePlate(Object plate) {
    return 'Matrícula: $plate';
  }

  @override
  String get clientTripCurrentCancelButton => 'Cancelar viagem';

  @override
  String get clientTripCurrentCancelUnavailable =>
      'O cancelamento só é possível antes do início da viagem. Podem aplicar-se taxas.';

  @override
  String get clientTripCurrentCancelConfirmTitle => 'Cancelar viagem';

  @override
  String get clientTripCurrentCancelConfirmDescription =>
      'Queres mesmo cancelar esta viagem? Pode aplicar-se uma taxa.';

  @override
  String get clientTripCurrentCancelFeeLoading =>
      'A calcular taxa de cancelamento...';

  @override
  String get clientTripCurrentCancelFeeFree => 'Sem taxa de cancelamento.';

  @override
  String clientTripCurrentCancelFeeLabel(Object fee) {
    return 'Taxa de cancelamento: $fee';
  }

  @override
  String clientTripCurrentCancelNoShowFeeLabel(Object fee) {
    return 'Taxa de não comparência: $fee';
  }

  @override
  String get clientTripCurrentCancelConfirmDismiss => 'Manter viagem';

  @override
  String get clientTripCurrentCancelConfirmAction => 'Cancelar';

  @override
  String get clientTripCurrentCancelSuccess => 'Viagem cancelada.';

  @override
  String get clientTripCurrentMapMissingKey =>
      'Mapa indisponível sem chave Google Maps.';

  @override
  String get clientTripCurrentMapLoadingMessage => 'A carregar rota…';

  @override
  String get clientTripCurrentMapError => 'Não foi possível carregar o mapa.';

  @override
  String get clientTripCurrentDriverLabel => 'Motorista';

  @override
  String get clientTripExtensionTitle => 'Tempo extra no destino';

  @override
  String get clientTripExtensionAvailable =>
      'Podes pedir mais tempo durante a janela ativa.';

  @override
  String get clientTripExtensionRequested => 'Pedido enviado ao motorista.';

  @override
  String get clientTripExtensionAccepted =>
      'Pedido aceite. O motorista vai aguardar.';

  @override
  String get clientTripExtensionDeclined =>
      'Pedido recusado. A viagem será concluída.';

  @override
  String get clientTripExtensionExpired =>
      'A janela terminou. A viagem será concluída.';

  @override
  String clientTripExtensionCountdown(Object time) {
    return 'Tempo restante: $time';
  }

  @override
  String get clientTripExtensionRequestButton => 'Pedir mais tempo';

  @override
  String get clientTripExtensionRequesting => 'A enviar pedido...';

  @override
  String get clientTripExtensionRequestSuccess =>
      'Pedido de tempo extra enviado.';

  @override
  String get clientTripExtensionRequestError =>
      'Não foi possível pedir tempo extra.';

  @override
  String get clientTripSurchargeApprovalTitle => 'Sobretaxa proposta';

  @override
  String clientTripSurchargeApprovalDescription(Object amount, Object reason) {
    return 'O motorista propôs uma sobretaxa de $amount por: $reason.';
  }

  @override
  String get clientTripSurchargeApprove => 'Aprovar';

  @override
  String get clientTripSurchargeReject => 'Rejeitar';

  @override
  String get clientTripSurchargeApprovedSuccess => 'Sobretaxa aprovada.';

  @override
  String get clientTripSurchargeRejectedSuccess => 'Sobretaxa rejeitada.';

  @override
  String get clientTripSurchargeResponseError =>
      'Não foi possível responder à sobretaxa.';

  @override
  String get clientTripSurchargeReasonUnavailable => 'Motivo não indicado.';

  @override
  String get clientTripSurchargeSubmitting => 'A enviar resposta...';

  @override
  String get settingsAction => 'Configurações';

  @override
  String get adminReportsHeadline => 'Relatórios operacionais';

  @override
  String get adminReportsFiltersTitle => 'Filtros';

  @override
  String get adminReportsSearchHint => 'Pesquisar nos resultados carregados';

  @override
  String get adminReportsTypeLabel => 'Tipo de relatório';

  @override
  String get adminReportsTypeClient => 'Por cliente';

  @override
  String get adminReportsTypeDriver => 'Por motorista';

  @override
  String get adminReportsTypeVehicle => 'Por veículo';

  @override
  String get adminReportsTypePeriod => 'Por período';

  @override
  String get adminReportsDebtFilterLabel => 'Estado de dívida';

  @override
  String get adminReportsDebtFilterAll => 'Todos';

  @override
  String get adminReportsDebtFilterWithDebt => 'Com dívida';

  @override
  String get adminReportsDebtFilterWithoutDebt => 'Sem dívida';

  @override
  String get adminReportsDateRangeLabel => 'Intervalo de datas';

  @override
  String get adminReportsDateRangeConfirm => 'Aplicar';

  @override
  String get adminReportsDateRangeCancel => 'Cancelar';

  @override
  String get adminReportsClientSearchLabel => 'Filtrar por cliente';

  @override
  String get adminReportsClientSearchHint => 'Nome ou identificador do cliente';

  @override
  String get adminReportsDriverSearchLabel => 'Filtrar por motorista';

  @override
  String get adminReportsDriverSearchHint => 'Nome do motorista';

  @override
  String get adminReportsVehicleSearchLabel => 'Filtrar por viatura';

  @override
  String get adminReportsVehicleSearchHint => 'Modelo ou matrícula';

  @override
  String get adminReportsContextualFiltersHint =>
      'Alguns filtros são ocultados consoante o tipo de relatório selecionado.';

  @override
  String get adminReportsResultsTitle => 'Resultados';

  @override
  String get adminReportsExportAction => 'Exportar CSV';

  @override
  String get adminReportsExportLoadedAction => 'Exportar resultados carregados';

  @override
  String get adminReportsLoadedResultsExportNote =>
      'Na fase atual, a exportação inclui apenas os resultados já carregados neste ecrã.';

  @override
  String get adminReportsExportDialogTitle => 'Exportação CSV';

  @override
  String get adminReportsExportDismissAction => 'Fechar';

  @override
  String get adminReportsExportCopyAction => 'Copiar';

  @override
  String get adminReportsExportCopiedMessage => 'CSV copiado.';

  @override
  String get adminReportsExportError =>
      'Não foi possível exportar o relatório.';

  @override
  String get adminReportsLoadingMessage => 'A carregar relatório...';

  @override
  String get adminReportsEmptyTitle => 'Sem dados';

  @override
  String get adminReportsEmptyDescription =>
      'Não existem viagens no período selecionado.';

  @override
  String get adminReportsErrorTitle => 'Não foi possível carregar o relatório.';

  @override
  String get adminReportsErrorAction => 'Tentar novamente';

  @override
  String get adminReportsColumnTrips => 'Viagens';

  @override
  String get adminReportsColumnDuration => 'Tempo total';

  @override
  String get adminReportsColumnDistance => 'Km';

  @override
  String get adminReportsColumnCost => 'Custos';

  @override
  String get adminReportsColumnDebt => 'Dívida';

  @override
  String get adminReportsColumnClient => 'Cliente';

  @override
  String get adminReportsColumnDriver => 'Motorista';

  @override
  String get adminReportsColumnVehicle => 'Veículo';

  @override
  String get adminReportsColumnPeriod => 'Período';

  @override
  String get adminReportsTripExplorerTitle => 'Explorador de viagens';

  @override
  String get adminReportsTripExplorerResultsTitle => 'Viagens carregadas';

  @override
  String get adminReportsTripExplorerErrorTitle =>
      'Não foi possível carregar o explorador.';

  @override
  String get adminReportsTripExplorerEmptyTitle => 'Sem viagens carregadas';

  @override
  String get adminReportsTripExplorerEmptyDescription =>
      'Não existem viagens nos resultados carregados para estes filtros.';

  @override
  String get adminReportsTripExplorerSearchHint =>
      'Pesquisar por viagem, cliente, motorista, carro ou morada';

  @override
  String get adminReportsTripExplorerStatusLabel => 'Estado da viagem';

  @override
  String get adminReportsTripExplorerClientHint => 'Nome ou ID do cliente';

  @override
  String get adminReportsTripExplorerDriverHint => 'Nome ou ID do motorista';

  @override
  String get adminReportsTripExplorerVehicleHint =>
      'Modelo, matrícula ou ID do veículo';

  @override
  String get adminReportsTripExplorerNoTimestamp => 'Sem data';

  @override
  String get adminReportsTripExplorerNoDriver => 'Sem motorista';

  @override
  String get adminReportsTripExplorerNoVehicle => 'Sem veículo';

  @override
  String get adminReportsTripExplorerWaitLabel => 'Espera';

  @override
  String get adminReportsLoadedRelationshipsScope =>
      'Relações nos resultados carregados';

  @override
  String get adminReportsGlobalRelationshipsScope => 'Relações globais';

  @override
  String get adminReportsRelatedClientsTitle => 'Clientes relacionados';

  @override
  String get adminReportsRelatedDriversTitle => 'Motoristas relacionados';

  @override
  String get adminReportsRelatedVehiclesTitle => 'Carros relacionados';

  @override
  String get adminReportsRelatedRoutesTitle => 'Origens e destinos frequentes';

  @override
  String get adminReportsClientStatementTitle => 'Extrato do cliente';

  @override
  String get adminReportsClientStatementResultsTitle => 'Movimentos carregados';

  @override
  String get adminReportsClientStatementSelectClientTitle =>
      'Selecione um cliente';

  @override
  String get adminReportsClientStatementSelectClientDescription =>
      'Escolha um cliente para carregar o extrato e a reconciliação do período.';

  @override
  String get adminReportsClientStatementErrorTitle =>
      'Não foi possível carregar o extrato.';

  @override
  String get adminReportsClientStatementEmptyTitle =>
      'Sem movimentos carregados';

  @override
  String get adminReportsClientStatementEmptyDescription =>
      'Não existem movimentos nos resultados carregados para estes filtros.';

  @override
  String get adminReportsClientStatementMovementLabel => 'Tipo de movimento';

  @override
  String get adminReportsClientStatementFilterCredit => 'Crédito';

  @override
  String get adminReportsClientStatementFilterDebit => 'Débito';

  @override
  String get adminReportsClientStatementFilterTripCharge =>
      'Cobrança de viagem';

  @override
  String get adminReportsClientStatementFilterExtension =>
      'Cobrança de extensão';

  @override
  String get adminReportsClientStatementFilterManual => 'Ajuste manual';

  @override
  String get adminReportsClientStatementClientLabel => 'Cliente selecionado';

  @override
  String get adminReportsClientStatementNoClientSelected =>
      'Nenhum cliente selecionado';

  @override
  String get adminReportsClientStatementChooseClientAction =>
      'Escolher cliente';

  @override
  String get adminReportsClientStatementSearchHint =>
      'Pesquisar nos movimentos carregados';

  @override
  String get adminReportsClientStatementOpeningBalance => 'Saldo inicial';

  @override
  String get adminReportsClientStatementCreditsTotal => 'Créditos';

  @override
  String get adminReportsClientStatementDebitsTotal => 'Débitos';

  @override
  String get adminReportsClientStatementClosingBalance => 'Saldo final';

  @override
  String get adminReportsClientStatementDebtAtEnd => 'Dívida no fim do período';

  @override
  String get adminReportsClientStatementNoContext => 'Sem contexto relacional';

  @override
  String get adminReportsClientStatementClientSearchHint => 'Pesquisar cliente';

  @override
  String get adminReportsClientStatementNoClientResults =>
      'Nenhum cliente encontrado';

  @override
  String get notificationDriverNewTripTitle => 'Nova viagem atribuída';

  @override
  String get notificationDriverNewTripBody =>
      'Foi-lhe atribuída uma nova viagem.';

  @override
  String get notificationDriverExtensionTitle => 'Pedido de extensão recebido';

  @override
  String get notificationDriverExtensionBody =>
      'O cliente pediu mais tempo para a viagem.';

  @override
  String get notificationClientDriverAssignedTitle => 'Motorista atribuído';

  @override
  String get notificationClientDriverAssignedBody =>
      'Um motorista aceitou a sua viagem.';

  @override
  String get notificationClientDriverArrivedTitle => 'Motorista chegou';

  @override
  String get notificationClientDriverArrivedBody =>
      'O motorista chegou ao ponto de recolha.';

  @override
  String get notificationClientTripUnfulfilledTitle => 'Viagem não concluída';

  @override
  String get notificationClientTripUnfulfilledBody =>
      'Não foi possível concluir a viagem.';

  @override
  String get notificationClientTripUnfulfilledNoDriversTitle =>
      'Sem motoristas disponíveis';

  @override
  String get notificationClientTripUnfulfilledNoDriversBody =>
      'Não havia motoristas disponíveis para aceitar a sua viagem. Tenta novamente mais tarde.';

  @override
  String get notificationClientTripCompletedTitle => 'Viagem concluída';

  @override
  String get notificationClientTripCompletedBody =>
      'A viagem foi concluída e o pagamento foi efetuado.';

  @override
  String get notificationGenericTitle => 'Atualização da viagem';

  @override
  String get notificationGenericBody => 'Existe uma atualização na sua viagem.';

  @override
  String get connectivityOfflineTitle => 'Sem ligação à internet.';

  @override
  String get connectivityOfflineMessage =>
      'Vamos retomar automaticamente quando a ligação voltar.';

  @override
  String get driverTripsTitle => 'Viagens do motorista';

  @override
  String get driverTripsAction => 'Ver viagens';

  @override
  String get driverTripsFiltersTitle => 'Filtros';

  @override
  String get driverTripsFilterToday => 'Hoje';

  @override
  String get driverTripsFilterResetToday => 'Voltar a hoje';

  @override
  String get driverTripsEmptyTitle => 'Sem viagens atribuídas';

  @override
  String get driverTripsEmptyBody =>
      'As viagens atribuídas aparecerão aqui assim que estiverem disponíveis.';

  @override
  String get driverTripsRetry => 'Tentar novamente';

  @override
  String get driverTripsDateUnavailable => 'Data indisponível';

  @override
  String get driverTripsStatusRequested => 'Pedido recebido';

  @override
  String get driverTripsStatusAssigned => 'Atribuída';

  @override
  String get driverTripsStatusAccepted => 'Aceite';

  @override
  String get driverTripsStatusDeclined => 'Recusada';

  @override
  String get driverTripsStatusEnRoute => 'A caminho';

  @override
  String get driverTripsStatusArrived => 'Chegada ao local';

  @override
  String get driverTripsStatusInTrip => 'Em viagem';

  @override
  String get driverTripsStatusArrivedDestination => 'Chegada ao destino';

  @override
  String get driverTripsStatusExtensionWindow => 'Janela de extensão';

  @override
  String get driverTripsStatusCancelledByClient => 'Cancelada pelo cliente';

  @override
  String get driverTripsStatusCancelledByDriver => 'Cancelada pelo motorista';

  @override
  String get driverTripsStatusNoShow => 'Cliente não compareceu';

  @override
  String get driverTripsStatusCompleted => 'Concluída';

  @override
  String get driverTripsStatusChargeApplied => 'Pagamento concluído';

  @override
  String get driverTripsStatusCancelled => 'Cancelada';

  @override
  String get driverTripsLoadingMessage =>
      'A reunir as viagens do período selecionado.';

  @override
  String get driverTripsViewAvailableRequestsAction =>
      'Ver pedidos disponíveis';

  @override
  String get driverTripsLoadingMore => 'A carregar mais viagens...';

  @override
  String get driverTripsFilterAll => 'Todas';

  @override
  String get driverTripsFilterCompleted => 'Finalizadas';

  @override
  String get driverTripsFilterCancelled => 'Canceladas';

  @override
  String get driverTripDetailTitle => 'Detalhe da viagem';

  @override
  String get driverTripDetailLoadError =>
      'Não foi possível carregar o detalhe da viagem.';

  @override
  String get driverTripDetailMissingTitle => 'Viagem indisponível';

  @override
  String get driverTripDetailMissingBody =>
      'Não foi possível obter os dados desta viagem.';

  @override
  String get driverTripDetailRouteTitle => 'Percurso';

  @override
  String get driverTripDetailTotalsTitle => 'Totais';

  @override
  String get driverTripDetailTotalsTime => 'Tempo total';

  @override
  String get driverTripDetailTotalsDistance => 'Distância';

  @override
  String driverTripDetailTotalsDistanceValue(Object distance) {
    return '$distance km';
  }

  @override
  String get driverTripDetailTotalsWaiting => 'Tempo de espera';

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
    return '$hours h';
  }

  @override
  String get driverTripDetailTimelineTitle => 'Linha do tempo';

  @override
  String get driverTripDetailTimelineEmpty => 'Sem eventos registados.';

  @override
  String get driverDailyEventsTitle => 'Eventos do dia';

  @override
  String get driverDailyEventsHeadline => 'Agenda de hoje';

  @override
  String get driverDailyEventsSortLabel => 'Ordenar por';

  @override
  String get driverDailyEventsSortNewest => 'Mais recentes primeiro';

  @override
  String get driverDailyEventsSortOldest => 'Mais antigos primeiro';

  @override
  String get driverDailyEventsEmptyTitle => 'Sem eventos para hoje';

  @override
  String get driverDailyEventsEmptyBody =>
      'Assim que existirem eventos ou reservas atribuídas, aparecem aqui.';

  @override
  String get driverDailyEventsSectionEvents => 'Eventos';

  @override
  String get driverDailyEventsSectionReservations => 'Reservas';

  @override
  String get driverDailyEventsAction => 'Ver eventos do dia';

  @override
  String get driverDailyEventsActionPendingSemantics =>
      'Ver eventos do dia, com pendentes';

  @override
  String get adminEventsTitle => 'Eventos e alertas';

  @override
  String get adminEventsDescription =>
      'Envie lembretes e avisos para motoristas.';

  @override
  String get adminEventsHeadline => 'Criar evento';

  @override
  String get adminEventsTargetLabel => 'Destino do alerta';

  @override
  String get adminEventsTargetBroadcast => 'Todos os motoristas';

  @override
  String get adminEventsTargetDriver => 'Motoristas específicos';

  @override
  String get adminEventsDriverLabel => 'Selecionar motoristas';

  @override
  String get adminEventsDriverPickerOpenAction => 'Escolher motoristas';

  @override
  String get adminEventsDriverPickerTitle => 'Selecionar motoristas';

  @override
  String get adminEventsDriverPickerSearchLabel => 'Pesquisar motorista';

  @override
  String adminEventsDriverPickerSelectedCount(Object selected, Object max) {
    return 'Selecionados: $selected/$max';
  }

  @override
  String get adminEventsDriverPickerNoResults => 'Sem motoristas encontrados.';

  @override
  String get adminEventsDriverPickerEmptyDrivers =>
      'Sem motoristas disponíveis.';

  @override
  String get adminEventsDriverPickerClearAction => 'Limpar';

  @override
  String get adminEventsDriverPickerApplyAction => 'Aplicar';

  @override
  String adminEventsDriverPickerLimitExceeded(Object count) {
    return 'Pode selecionar no máximo $count motoristas.';
  }

  @override
  String get adminEventsTitleLabel => 'Título';

  @override
  String get adminEventsMessageLabel => 'Mensagem';

  @override
  String get adminEventsScheduleLabel => 'Agendar envio';

  @override
  String get adminEventsRemindersLabel => 'Lembretes antes do evento';

  @override
  String get adminEventsRemindersHint =>
      'Adicione entre 1 e 5 tempos (minutos) antes da hora agendada.';

  @override
  String get adminEventsReminderInputLabel => 'Minutos antes';

  @override
  String get adminEventsReminderAddAction => 'Adicionar';

  @override
  String get adminEventsReminderDuplicateOffset =>
      'Este tempo já foi adicionado.';

  @override
  String adminEventsReminderMaxOffsets(Object count) {
    return 'Pode definir no máximo $count lembretes por evento.';
  }

  @override
  String adminEventsReminderInvalidRange(Object min, Object max) {
    return 'Introduza um valor entre $min e $max minutos.';
  }

  @override
  String adminEventsReminderOffsetChip(Object minutes) {
    return '$minutes min';
  }

  @override
  String get adminEventsSubmitLabel => 'Enviar alerta';

  @override
  String get adminEventsLoadingDrivers => 'A carregar motoristas...';

  @override
  String get adminEventsDriversLoadError =>
      'Não foi possível carregar os motoristas.';

  @override
  String get adminEventsSuccess => 'Evento agendado com sucesso.';

  @override
  String get adminDriverVehicleAssignAction => 'Atribuir viatura';

  @override
  String get adminDriverVehicleAssignTitle => 'Atribuir viatura';

  @override
  String get adminDriverVehicleAssignDescription =>
      'Escolha uma viatura ativa para este motorista.';

  @override
  String get adminDriverVehicleAssignDriverAction => 'Atribuir motorista';

  @override
  String get adminDriverVehicleAssignDriverTitle => 'Atribuir motorista';

  @override
  String get adminDriverVehicleAssignDriverDescription =>
      'Escolha um motorista para esta viatura.';

  @override
  String get adminDriverVehicleSelectVehicleEmpty => 'Sem viaturas ativas.';

  @override
  String get adminDriverVehicleSelectDriverEmpty =>
      'Sem motoristas disponíveis.';

  @override
  String adminDriverVehicleAssignedVehicle(Object vehicleId) {
    return 'Viatura atribuída';
  }

  @override
  String get adminDriverVehicleAssignedVehicleEmpty => 'Sem viatura atribuída';

  @override
  String adminDriverVehicleAssignedDriver(Object driverName) {
    return 'Motorista: $driverName';
  }

  @override
  String get adminDriverVehicleAssignedDriverEmpty => 'Sem motorista atribuído';

  @override
  String get adminDriverVehicleAssignSuccess => 'Atribuição guardada.';

  @override
  String get adminDriverVehicleAssignError =>
      'Não foi possível guardar a atribuição.';

  @override
  String get closeActionLabel => 'Fechar';

  @override
  String get adminUsersDeleteAction => 'Apagar utilizador';

  @override
  String get adminUsersDeleteTitle => 'Apagar utilizador';

  @override
  String get adminUsersDeleteDescription =>
      'Este utilizador será removido da autenticação e do Firestore. Esta ação não pode ser revertida.';

  @override
  String get adminUsersDeleteCancel => 'Cancelar';

  @override
  String get adminUsersDeleteConfirm => 'Apagar';

  @override
  String get adminUsersDeleteSuccess => 'Utilizador apagado.';

  @override
  String get adminTransportTypesTitle => 'Tipos de transporte';

  @override
  String get adminTransportTypesDescription =>
      'Crie e faça gestão dos tipos disponíveis.';

  @override
  String get adminTransportTypesHeadline => 'Tipos de transporte';

  @override
  String get adminTransportTypesPrimaryAction => 'Adicionar tipo';

  @override
  String get adminTransportTypesListTitle => 'Tipos registados';

  @override
  String get adminTransportTypesEmptyTitle => 'Sem tipos registados.';

  @override
  String get adminTransportTypesEmptyDescription =>
      'Adicione o primeiro tipo de transporte.';

  @override
  String get adminTransportTypesLoadingMessage => 'A carregar tipos...';

  @override
  String get adminTransportTypesLoadErrorTitle =>
      'Não foi possível carregar os tipos.';

  @override
  String get adminTransportTypesLoadErrorAction => 'Tentar novamente';

  @override
  String get adminTransportTypesCreateTitle => 'Novo tipo de transporte';

  @override
  String get adminTransportTypesEditTitle => 'Editar tipo de transporte';

  @override
  String get adminTransportTypesIdLabel => 'Identificador';

  @override
  String get adminTransportTypesNameLabel => 'Nome';

  @override
  String get adminTransportTypesDescriptionLabel => 'Descrição';

  @override
  String get adminTransportTypesMultiplierLabel => 'Tarifa base inicial';

  @override
  String get adminTransportTypesBaseFareLabel => 'Tarifa base';

  @override
  String get adminTransportTypesCreateAction => 'Criar tipo';

  @override
  String get adminTransportTypesEditAction => 'Guardar alterações';

  @override
  String get adminTransportTypesEditCardAction => 'Editar';

  @override
  String get adminTransportTypesRetryAction => 'Tentar novamente';

  @override
  String get adminTransportTypesMissingFieldsError =>
      'Preencha os campos obrigatórios.';

  @override
  String get adminTransportTypesRequestFailedError =>
      'Não foi possível guardar. Tente novamente.';

  @override
  String get adminTransportTypesCreateSuccess => 'Tipo criado com sucesso.';

  @override
  String get adminTransportTypesUpdateSuccess => 'Tipo atualizado com sucesso.';

  @override
  String adminTransportTypesUpdateBackfillPartial(
    Object updatedVehicles,
    Object matchedVehicles,
  ) {
    return 'Tipo atualizado. Viaturas atualizadas: $updatedVehicles/$matchedVehicles.';
  }

  @override
  String get clientPostChargeExtensionActionErrorSnack =>
      'Não foi possível atualizar o prolongamento. Tenta novamente.';

  @override
  String get clientPostChargeExtensionRequestSubmittedSnack =>
      'Pedido de prolongamento enviado ao motorista.';

  @override
  String get clientPostChargeExtensionClosedSnack => 'Prolongamento encerrado.';

  @override
  String get clientPostChargeExtensionEndEarlySubmittedSnack =>
      'Pedido de término enviado. A aplicar cobrança.';

  @override
  String get clientPostChargeExtensionCardTitle =>
      'Prolongamento após cobrança';

  @override
  String get clientPostChargeExtensionSyncErrorDescription =>
      'Não foi possível sincronizar o estado do prolongamento.';

  @override
  String get clientPostChargeExtensionUpdating => 'A atualizar prolongamento…';

  @override
  String get clientPostChargeExtensionClientPromptDescription =>
      'A viagem já foi cobrada. Queres prolongar por mais tempo?';

  @override
  String clientPostChargeExtensionPresetMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String get clientPostChargeExtensionOneHourLabel => '1 h';

  @override
  String clientPostChargeExtensionEstimateForDuration(
    Object durationLabel,
    Object amountLabel,
  ) {
    return 'Estimativa para $durationLabel: $amountLabel';
  }

  @override
  String get clientPostChargeExtensionEstimateDisclaimer =>
      'A cobrança final depende do tempo efetivamente utilizado.';

  @override
  String get clientPostChargeExtensionCustomDurationAction => 'Outro tempo';

  @override
  String get clientPostChargeExtensionCloseAction => 'Não prolongar';

  @override
  String get clientPostChargeExtensionDriverPendingRequested =>
      'Pedido enviado ao motorista.';

  @override
  String clientPostChargeExtensionDriverPendingRequestedWithMinutes(
    Object minutes,
  ) {
    return 'Pedido enviado ao motorista para $minutes minutos.';
  }

  @override
  String get clientPostChargeExtensionDriverPendingCountdownPrefix =>
      'Resposta em';

  @override
  String get clientPostChargeExtensionCountdownExpiring => 'A expirar…';

  @override
  String get clientPostChargeExtensionCancelRequestAction => 'Cancelar pedido';

  @override
  String get clientPostChargeExtensionActiveDescription =>
      'Prolongamento ativo.';

  @override
  String clientPostChargeExtensionActiveDescriptionWithMinutes(Object minutes) {
    return 'Prolongamento ativo ($minutes min).';
  }

  @override
  String get clientPostChargeExtensionDriverBusyHint =>
      'O motorista fica indisponível para novas viagens durante este ciclo.';

  @override
  String get clientPostChargeExtensionActiveCountdownPrefix => 'Termina em';

  @override
  String get clientPostChargeExtensionCountdownClosingCycle =>
      'A fechar ciclo…';

  @override
  String get clientPostChargeExtensionEndNowAction => 'Terminar agora';

  @override
  String get clientPostChargeExtensionChargeApplyingDescription =>
      'A aplicar cobrança do prolongamento. Aguarda um momento.';

  @override
  String get clientPostChargeExtensionClosedDescription =>
      'O prolongamento foi encerrado.';

  @override
  String get clientPostChargeExtensionStatusClientPrompt =>
      'Escolha do cliente';

  @override
  String get clientPostChargeExtensionStatusDriverPending =>
      'À espera do motorista';

  @override
  String get clientPostChargeExtensionStatusActive => 'Ativo';

  @override
  String get clientPostChargeExtensionStatusChargeApplying => 'A cobrar';

  @override
  String get clientPostChargeExtensionStatusClosed => 'Encerrado';

  @override
  String get clientPostChargeExtensionCustomDialogTitle => 'Outro tempo';

  @override
  String get clientPostChargeExtensionCustomDialogFieldLabel => 'Minutos';

  @override
  String get clientPostChargeExtensionCustomDialogFieldHint => 'Entre 15 e 60';

  @override
  String get clientPostChargeExtensionCustomDialogCancel => 'Cancelar';

  @override
  String get clientPostChargeExtensionCustomDialogSubmit => 'Pedir';

  @override
  String get clientPostChargeExtensionInvalidDurationRange =>
      'Indica um valor entre 15 e 60 minutos.';

  @override
  String clientPostChargeExtensionLastChargeSummary(
    Object amountLabel,
    Object billedMinutes,
  ) {
    return 'Último ciclo cobrado: $amountLabel · $billedMinutes min faturados.';
  }

  @override
  String get driverPostChargeExtensionActionErrorSnack =>
      'Não foi possível responder ao prolongamento. Tenta novamente.';

  @override
  String get driverPostChargeExtensionAcceptedSnack => 'Prolongamento aceite.';

  @override
  String get driverPostChargeExtensionDeclinedSnack =>
      'Prolongamento recusado.';

  @override
  String get driverPostChargeExtensionSyncError =>
      'Não foi possível sincronizar o prolongamento pós-cobrança.';

  @override
  String get driverPostChargeExtensionCardTitle => 'Prolongamento pós-cobrança';

  @override
  String get driverPostChargeExtensionUpdating => 'A atualizar resposta…';

  @override
  String get driverPostChargeExtensionPendingDescription =>
      'O cliente pediu prolongamento.';

  @override
  String driverPostChargeExtensionPendingDescriptionWithMinutes(
    Object minutes,
  ) {
    return 'O cliente pediu prolongamento por $minutes minutos.';
  }

  @override
  String get driverPostChargeExtensionPendingCountdownPrefix => 'Responder em';

  @override
  String get driverPostChargeExtensionCountdownExpiring => 'A expirar…';

  @override
  String get driverPostChargeExtensionDeclineAction => 'Recusar';

  @override
  String get driverPostChargeExtensionAcceptAction => 'Aceitar';

  @override
  String get driverPostChargeExtensionActiveDescription =>
      'Prolongamento ativo. Continuas indisponível para novas viagens.';

  @override
  String driverPostChargeExtensionActiveDescriptionWithMinutes(Object minutes) {
    return 'Prolongamento ativo por $minutes minutos. Continuas indisponível para novas viagens.';
  }

  @override
  String get driverPostChargeExtensionActiveCountdownPrefix => 'Termina em';

  @override
  String get driverPostChargeExtensionCountdownClosingCycle =>
      'A fechar ciclo…';

  @override
  String get driverPostChargeExtensionChargeApplyingDescription =>
      'A finalizar o ciclo e a aplicar cobrança ao cliente.';

  @override
  String get driverPostChargeExtensionClientPromptDescription =>
      'À espera da decisão do cliente para novo prolongamento.';

  @override
  String get driverPostChargeExtensionClosedDescription =>
      'Prolongamento encerrado.';

  @override
  String get driverPostChargeExtensionStatusClientPrompt => 'Cliente';

  @override
  String get driverPostChargeExtensionStatusDriverPending => 'Pedido pendente';

  @override
  String get driverPostChargeExtensionStatusActive => 'Ativo';

  @override
  String get driverPostChargeExtensionStatusChargeApplying => 'A cobrar';

  @override
  String get driverPostChargeExtensionStatusClosed => 'Encerrado';

  @override
  String get clientPostChargeExtensionClosedFallback =>
      'O prolongamento foi atualizado.';

  @override
  String get driverPostChargeExtensionClosedFallback =>
      'O prolongamento pós-cobrança foi atualizado.';

  @override
  String get clientPostChargeExtensionTerminalSyncFallback =>
      'O prolongamento foi encerrado ou atualizado. Verifica o estado mais recente.';

  @override
  String get driverPostChargeExtensionTerminalSyncFallback =>
      'O prolongamento pós-cobrança foi encerrado ou atualizado. Verifica o estado mais recente.';

  @override
  String get clientPostChargeExtensionClosedReasonClientClosed =>
      'Prolongamento encerrado a teu pedido.';

  @override
  String get clientPostChargeExtensionClosedReasonDeclinedByDriver =>
      'O motorista recusou o prolongamento.';

  @override
  String get clientPostChargeExtensionClosedReasonDriverUnavailable =>
      'O motorista ficou indisponível para prolongar a viagem.';

  @override
  String get clientPostChargeExtensionClosedReasonDriverNoResponseTimeout =>
      'O motorista não respondeu a tempo ao pedido de prolongamento.';

  @override
  String get clientPostChargeExtensionClosedReasonChargeFailed =>
      'Não foi possível cobrar o prolongamento.';

  @override
  String get clientPostChargeExtensionClosedReasonMaxCycles =>
      'Atingiste o número máximo de prolongamentos para esta viagem.';

  @override
  String get driverPostChargeExtensionClosedReasonClientClosed =>
      'O cliente decidiu não continuar com o prolongamento.';

  @override
  String get driverPostChargeExtensionClosedReasonDeclinedByDriver =>
      'Recusaste o pedido de prolongamento.';

  @override
  String get driverPostChargeExtensionClosedReasonDriverUnavailable =>
      'O prolongamento foi encerrado porque o motorista estava indisponível.';

  @override
  String get driverPostChargeExtensionClosedReasonDriverNoResponseTimeout =>
      'O pedido de prolongamento expirou por falta de resposta do motorista.';

  @override
  String get driverPostChargeExtensionClosedReasonChargeFailed =>
      'O prolongamento foi encerrado porque a cobrança falhou.';

  @override
  String get driverPostChargeExtensionClosedReasonMaxCycles =>
      'O prolongamento foi encerrado por atingir o limite de ciclos.';

  @override
  String get postChargeExtensionErrorCodeCreditLimit =>
      'Limite de crédito excedido para cobrar o prolongamento.';

  @override
  String get postChargeExtensionErrorCodeInvalidState =>
      'O prolongamento já não estava num estado válido.';

  @override
  String get postChargeExtensionErrorCodeNotOwner =>
      'A ação não pertence ao utilizador autenticado.';

  @override
  String get postChargeExtensionErrorCodeRoleMismatch =>
      'O perfil autenticado não tem permissão para esta ação.';

  @override
  String get postChargeExtensionErrorCodeAlreadyProcessed =>
      'A ação já tinha sido processada.';

  @override
  String get postChargeExtensionErrorCodeDurationOutOfRange =>
      'A duração pedida está fora do intervalo permitido.';

  @override
  String get postChargeExtensionErrorCodeDriverUnavailable =>
      'O motorista ficou indisponível.';

  @override
  String get postChargeExtensionErrorCodeDriverNoResponseTimeout =>
      'O tempo para resposta do motorista expirou.';

  @override
  String get postChargeExtensionErrorCodePaymentInternal =>
      'Ocorreu um erro interno ao aplicar a cobrança.';

  @override
  String get postChargeExtensionErrorCodeValidationFailed =>
      'Os dados do prolongamento falharam validação.';

  @override
  String get driverPostChargeExtensionDriverStatusLoading =>
      'A sincronizar estado do motorista…';

  @override
  String get driverPostChargeExtensionDriverStatusError =>
      'Estado do motorista indisponível.';

  @override
  String get driverPostChargeExtensionDriverStatusAvailable =>
      'Estado do motorista: disponível.';

  @override
  String get driverPostChargeExtensionDriverStatusBusyThisTrip =>
      'Estado do motorista: ocupado neste prolongamento.';

  @override
  String get driverPostChargeExtensionDriverStatusBusyOtherTrip =>
      'Estado do motorista: ocupado noutro serviço.';

  @override
  String get driverPostChargeExtensionAcceptBlockedBusyOtherTripHint =>
      'Atualiza o estado antes de aceitar. Se continuar ocupado noutro serviço, o pedido será recusado.';

  @override
  String get driverPostChargeExtensionRefreshDriverStatusAction =>
      'Atualizar estado';

  @override
  String get placeSelectionRecentFilter => 'Recentes';

  @override
  String get placeSelectionFavoritesFilter => 'Favoritos';

  @override
  String get placeSelectionFavoritesEmptyMessage =>
      'Sem favoritos. Toque na estrela para guardar destinos.';

  @override
  String get placeSelectionFavoriteAddAction => 'Adicionar aos favoritos';

  @override
  String get placeSelectionFavoriteRemoveAction => 'Remover dos favoritos';

  @override
  String get listFiltersMoreAction => 'Mais filtros';

  @override
  String get listFiltersClearAction => 'Limpar';

  @override
  String get listFiltersResetAction => 'Repor filtros';

  @override
  String get listFiltersAdjustAction => 'Ajustar filtros';

  @override
  String get listFiltersApplyAction => 'Aplicar';

  @override
  String get listFiltersSortNewest => 'Mais recentes';

  @override
  String get listFiltersSortOldest => 'Mais antigas';

  @override
  String get listFiltersSortNearest => 'Mais próximas';

  @override
  String get listFiltersSortAlphabetical => 'A-Z';

  @override
  String get listFiltersSortReverseAlphabetical => 'Z-A';

  @override
  String get listFiltersSortHighestBalance => 'Maior saldo';

  @override
  String get listFiltersSortLowestBalance => 'Menor saldo';

  @override
  String get listFiltersDateRange => 'Intervalo de datas';

  @override
  String get listFiltersNoResultsTitle => 'Sem resultados';

  @override
  String get listFiltersNoResultsDescription =>
      'Ajuste os filtros para encontrar resultados.';

  @override
  String get listFiltersNoAdvancedFilters => 'Sem filtros avançados ativos.';

  @override
  String get listFiltersLoadMoreAction => 'Carregar mais';

  @override
  String get listFiltersSearchClientTripsHint =>
      'Pesquisar por viagem, destino ou motorista';

  @override
  String get listFiltersSearchDriverTripsHint =>
      'Pesquisar por viagem, cliente ou percurso';

  @override
  String get listFiltersSearchManagerTripsHint =>
      'Pesquisar por viagem, cliente, motorista ou percurso';

  @override
  String get listFiltersSearchReservationsHint =>
      'Pesquisar por reserva, destino ou série';

  @override
  String get listFiltersSearchAdminUsersHint =>
      'Pesquisar por nome, email, telefone ou ID';

  @override
  String get listFiltersSearchAdminFleetHint =>
      'Pesquisar por matrícula, modelo ou motorista';

  @override
  String get listFiltersSearchAdminBalancesHint =>
      'Pesquisar por cliente, telefone, email ou ID';

  @override
  String get listFiltersScopeAll => 'Todas';

  @override
  String get listFiltersScopeUpcoming => 'Próximas';

  @override
  String get listFiltersScopePast => 'Passadas';

  @override
  String get listFiltersClearDateRangeAction => 'Limpar intervalo';

  @override
  String get listFiltersStatusLabel => 'Estado';

  @override
  String get listFiltersAssignmentLabel => 'Atribuição';

  @override
  String get listFiltersAssignmentAssigned => 'Com atribuição';

  @override
  String get listFiltersAssignmentUnassigned => 'Sem atribuição';

  @override
  String get listFiltersDebtNegative => 'Saldo negativo';

  @override
  String get listFiltersDebtOverLimit => 'No limite';

  @override
  String get listFiltersWeekdayLabel => 'Dia da semana';

  @override
  String get adminReportsSortHighestCost => 'Maior custo';

  @override
  String get adminReportsSortMostTrips => 'Mais viagens';

  @override
  String get adminReportsSortLongestDuration => 'Maior duração';

  @override
  String get adminReportsSortAlphabetical => 'Ordem alfabética';

  @override
  String get identityReferenceLabel => 'Referência';

  @override
  String get tripParticipantUnavailable => 'Indisponível';

  @override
  String get tripParticipantsSectionTitle => 'Participantes';

  @override
  String get tripParticipantClientLabel => 'Cliente';

  @override
  String get tripParticipantDriverLabel => 'Motorista';

  @override
  String get tripParticipantVehicleLabel => 'Viatura';

  @override
  String get technicalDetailsTitle => 'Detalhes técnicos';

  @override
  String get technicalDetailsCopyTooltip => 'Copiar';

  @override
  String get technicalDetailsCopiedMessage => 'Valor copiado.';

  @override
  String get technicalDetailsTripIdLabel => 'Trip ID';

  @override
  String get technicalDetailsClientIdLabel => 'Client ID';

  @override
  String get technicalDetailsDriverIdLabel => 'Driver ID';

  @override
  String get technicalDetailsVehicleIdLabel => 'Vehicle ID';

  @override
  String get technicalDetailsUpdatedByLabel => 'Atualizado por';

  @override
  String get technicalDetailsAuditEntryIdLabel => 'Audit ID';

  @override
  String get technicalDetailsAdminIdLabel => 'Admin ID';

  @override
  String get technicalDetailsAuditSubjectRawLabel => 'Subject bruto';

  @override
  String get managerTripDetailTitle => 'Detalhe operacional';

  @override
  String get managerTripTitleFallback => 'Viagem';

  @override
  String get managerTripStatusUpdatedAtLabel => 'Estado atualizado';

  @override
  String get managerSupportStatusFieldLabel => 'Estado de suporte';

  @override
  String get managerSupportStatusFieldRequired =>
      'Selecione um estado de suporte.';

  @override
  String get managerSupportStatusOpen => 'Aberto';

  @override
  String get managerSupportStatusInAnalysis => 'Em análise';

  @override
  String get managerSupportStatusWaitingClient => 'A aguardar cliente';

  @override
  String get managerSupportStatusResolved => 'Resolvido';

  @override
  String get managerSupportStatusEscalated => 'Escalado';

  @override
  String get managerSupportStatusNotDefined => 'Não definido';

  @override
  String managerSupportStatusLegacy(Object rawValue) {
    return 'Legacy: $rawValue';
  }

  @override
  String managerSupportStatusLegacyNeedsSelection(Object rawValue) {
    return 'Valor legado \"$rawValue\" fora da política. Selecione um estado válido para guardar.';
  }

  @override
  String get managerSupportCancelNotAvailableInCurrentState =>
      'Cancelamento indisponível no estado atual.';

  @override
  String get adminAuditSubjectTripLabel => 'Viagem';

  @override
  String get adminAuditSubjectClientLabel => 'Cliente';

  @override
  String get adminAuditSubjectTariffLabel => 'Tarifário';

  @override
  String get settingsChangePasswordAction => 'Mudar palavra-passe';

  @override
  String get changePasswordSubtitle =>
      'Confirme a palavra-passe atual e defina uma nova palavra-passe segura.';

  @override
  String get changePasswordCurrentPasswordLabel => 'Palavra-passe atual';

  @override
  String get changePasswordNewPasswordLabel => 'Nova palavra-passe';

  @override
  String get changePasswordConfirmPasswordLabel =>
      'Confirmar nova palavra-passe';

  @override
  String get changePasswordSubmitAction => 'Guardar nova palavra-passe';

  @override
  String get changePasswordLoading => 'A guardar…';

  @override
  String get changePasswordSuccessMessage =>
      'Palavra-passe atualizada com sucesso.';

  @override
  String get changePasswordMissingFieldsError =>
      'Preencha todos os campos obrigatórios.';

  @override
  String changePasswordMinLengthError(int minLength) {
    return 'A nova palavra-passe deve ter pelo menos $minLength caracteres.';
  }

  @override
  String get changePasswordMismatchError =>
      'A confirmação da palavra-passe não coincide.';

  @override
  String get changePasswordWrongCurrentPasswordError =>
      'A palavra-passe atual está incorreta.';

  @override
  String get changePasswordWeakPasswordError =>
      'A nova palavra-passe não cumpre a política de segurança.';

  @override
  String get changePasswordRequiresRecentLoginError =>
      'Para continuar, confirme novamente a palavra-passe atual.';

  @override
  String get changePasswordProviderUnsupportedError =>
      'Esta conta não suporta alteração de palavra-passe neste fluxo.';

  @override
  String get changePasswordGenericError =>
      'Não foi possível alterar a palavra-passe. Tente novamente.';

  @override
  String get forgotPasswordConfirmTitle => 'Confirmar pedido de ajuda';

  @override
  String get forgotPasswordConfirmMessage =>
      'Tem a certeza? Vamos notificar a equipa operacional.';

  @override
  String get forgotPasswordConfirmAction => 'Pedir ajuda';

  @override
  String get forgotPasswordSubmitHelp => 'Pedir ajuda';

  @override
  String get forgotPasswordLoadingHelp => 'A enviar pedido…';

  @override
  String get forgotPasswordRequestSentSupportNoticeWithoutPhone =>
      'Pedido enviado. Dirija-se ao balcão para recuperar o acesso.';

  @override
  String forgotPasswordRequestSentSupportNoticeWithPhone(Object supportPhone) {
    return 'Pedido enviado. Dirija-se ao balcão ou contacte o número $supportPhone.';
  }

  @override
  String get adminSupportRequestsTitle => 'Tickets de suporte';

  @override
  String get adminSupportRequestsDescription =>
      'Acompanhar pedidos de suporte abertos pelos utilizadores.';

  @override
  String get adminSupportSettingsTitle => 'Contacto de suporte';

  @override
  String get adminSupportSettingsDescription =>
      'Definir o número oficial de contacto usado no fluxo de recuperação de palavra-passe.';

  @override
  String get adminSupportSettingsHeadline =>
      'Configuração de contacto de suporte';

  @override
  String get adminSupportSettingsLoadError =>
      'Não foi possível carregar a configuração de suporte.';

  @override
  String get adminSupportSettingsPhoneLabel => 'Número de suporte';

  @override
  String get adminSupportSettingsPhoneRequiredError =>
      'Introduza o número de suporte.';

  @override
  String get adminSupportSettingsPhoneInvalidError =>
      'Introduza um número de telefone válido.';

  @override
  String get adminSupportSettingsSaveAction => 'Guardar número';

  @override
  String get adminSupportSettingsSaving => 'A guardar…';

  @override
  String get adminSupportSettingsSaveSuccess =>
      'Número de suporte atualizado com sucesso.';

  @override
  String get adminSupportSettingsSaveError =>
      'Não foi possível guardar o número de suporte.';

  @override
  String get adminSupportSettingsMissingAdminError =>
      'Não foi possível identificar o utilizador autenticado para guardar a configuração.';

  @override
  String get adminSupportSettingsLastUpdatedUnknown =>
      'Última atualização indisponível.';

  @override
  String adminSupportSettingsLastUpdated(Object updatedAt, Object updatedBy) {
    return 'Última atualização: $updatedAt por $updatedBy.';
  }

  @override
  String get supportRequestsTitle => 'Tickets de suporte';

  @override
  String get supportRequestsEmptyState => 'Sem tickets de suporte pendentes.';

  @override
  String get supportRequestsLoadError =>
      'Não foi possível carregar os tickets de suporte.';

  @override
  String get supportRequestsResolveAction => 'Marcar como resolvido';

  @override
  String get supportRequestsResolving => 'A resolver…';

  @override
  String get supportRequestsResolveSuccess => 'Pedido marcado como resolvido.';

  @override
  String get supportRequestsResolveError =>
      'Não foi possível resolver o pedido.';

  @override
  String get supportRequestsStatusOpen => 'Aberto';

  @override
  String get supportRequestsStatusResolved => 'Resolvido';

  @override
  String get supportRequestsStatusUnknown => 'Estado desconhecido';

  @override
  String get supportRequestsUnknownUser => 'Utilizador sem identificação';

  @override
  String get supportRequestsUnknownRole => 'Papel desconhecido';

  @override
  String get supportRequestsUnknownDate => 'Data indisponível';

  @override
  String supportRequestsReference(Object value) {
    return 'Referência $value';
  }

  @override
  String supportRequestsCardSubtitle(Object role, Object requestedAt) {
    return '$role · pedido em $requestedAt';
  }

  @override
  String get adminUsersPasswordHelpOpenLabel => 'Pedido de password';

  @override
  String get adminUsersPasswordHelpResolvedLabel => 'Pedido resolvido';

  @override
  String get adminStatusMissingConfigSupportPhone =>
      'Número de suporte não configurado';

  @override
  String get adminStatusMissingConfigCtaSupportPhone =>
      'Configurar contacto de suporte';

  @override
  String get managerNoPermissionTitle => 'Sem acesso ao módulo';

  @override
  String get managerNoPermissionDescription =>
      'Não tem permissões para aceder a esta área. Atualize as permissões ou contacte um administrador.';

  @override
  String get managerPermissionsRefreshAction => 'Atualizar permissões';

  @override
  String get managerPermissionsUnconfiguredDescription =>
      'As permissões deste manager ainda não foram configuradas. Peça ao administrador para aplicar um preset e volte a atualizar.';

  @override
  String get adminManagerPermissionsTitle => 'Permissões de managers';

  @override
  String get adminManagerPermissionsDescription =>
      'Defina, por manager, os módulos e ações operacionais permitidos.';

  @override
  String get adminManagerPermissionsHeadline =>
      'Configuração operacional de permissões';

  @override
  String get adminManagerPermissionsEmpty =>
      'Sem managers disponíveis para configuração.';

  @override
  String get adminManagerPermissionsLoadError =>
      'Não foi possível carregar os managers para configuração de permissões.';

  @override
  String get adminManagerPermissionsNeverUpdated => 'Nunca atualizado';

  @override
  String get adminManagerPermissionsUnknownActor => 'ator desconhecido';

  @override
  String adminManagerPermissionsUpdatedBy(Object updatedAt, Object updatedBy) {
    return 'Atualizado em $updatedAt por $updatedBy';
  }

  @override
  String get adminManagerPermissionsPresetReadOnly => 'Aplicar preset leitura';

  @override
  String get adminManagerPermissionsPresetOperational =>
      'Aplicar preset operacional';

  @override
  String get adminManagerPermissionsSaveAction => 'Guardar permissões';

  @override
  String get adminManagerPermissionsSaveSuccess =>
      'Permissões do manager atualizadas com sucesso.';

  @override
  String get adminManagerPermissionsSaveError =>
      'Não foi possível guardar as permissões do manager.';

  @override
  String get adminManagerPermissionsBulkApplied =>
      'Preset operacional aplicado aos managers não configurados.';

  @override
  String get adminManagerPermissionsConfigured => 'Configurado';

  @override
  String get adminManagerPermissionsUnconfigured => 'Não configurado';

  @override
  String adminManagerPermissionsUnconfiguredCount(Object count) {
    return '$count manager(s) sem configuração de permissões.';
  }

  @override
  String get adminManagerPermissionsApplyOperationalToPending =>
      'Aplicar preset operacional aos não configurados';

  @override
  String get managerPermissionViewTrips => 'Ver viagens';

  @override
  String get managerPermissionViewReports => 'Ver relatórios';

  @override
  String get managerPermissionViewAudit => 'Ver auditoria';

  @override
  String get managerPermissionViewDrivers => 'Ver motoristas';

  @override
  String get managerPermissionViewClients => 'Ver clientes';

  @override
  String get managerPermissionViewSupportRequests => 'Ver pedidos de suporte';

  @override
  String get managerPermissionCancelTripBySupport =>
      'Cancelar viagem por suporte';

  @override
  String get managerPermissionUpdateTripSupport =>
      'Atualizar suporte da viagem';

  @override
  String get managerPermissionResolvePasswordHelpRequest =>
      'Resolver pedidos de password';

  @override
  String get managerPermissionManageEvents => 'Gerir eventos';

  @override
  String get managerPermissionAssignVehicleToDriver => 'Atribuir viatura';

  @override
  String get managerPermissionEditDriverStatus => 'Editar estado do motorista';

  @override
  String get retryAction => 'Tentar novamente';

  @override
  String get clientTripsLoadingTitle => 'A carregar histórico';

  @override
  String get clientTripsLoadingMessage =>
      'A preparar as suas viagens mais recentes.';

  @override
  String get clientTripsEmptyAction => 'Pedir viagem';

  @override
  String get clientTripsLoadingMoreMessage => 'A carregar mais viagens...';

  @override
  String get clientTripsMissingClientError =>
      'Não foi possível obter o cliente autenticado.';

  @override
  String get clientTripsLoadError => 'Não foi possível carregar as viagens.';

  @override
  String get commonEditAction => 'Editar';

  @override
  String get commonCancelAction => 'Cancelar';

  @override
  String get reservationStatusScheduled => 'Agendada';

  @override
  String get reservationStatusPending => 'Pendente';

  @override
  String get reservationStatusConfirmed => 'Confirmada';

  @override
  String get reservationStatusCancelled => 'Cancelada';

  @override
  String get reservationStatusFailed => 'Falhada';

  @override
  String get reservationStatusCompleted => 'Concluída';

  @override
  String get weekdayMondayShort => 'Seg';

  @override
  String get weekdayTuesdayShort => 'Ter';

  @override
  String get weekdayWednesdayShort => 'Qua';

  @override
  String get weekdayThursdayShort => 'Qui';

  @override
  String get weekdayFridayShort => 'Sex';

  @override
  String get weekdaySaturdayShort => 'Sáb';

  @override
  String get weekdaySundayShort => 'Dom';

  @override
  String get weekdayMondayLong => 'Segunda';

  @override
  String get weekdayTuesdayLong => 'Terça';

  @override
  String get weekdayWednesdayLong => 'Quarta';

  @override
  String get weekdayThursdayLong => 'Quinta';

  @override
  String get weekdayFridayLong => 'Sexta';

  @override
  String get weekdaySaturdayLong => 'Sábado';

  @override
  String get weekdaySundayLong => 'Domingo';

  @override
  String get placeSelectionLoadingDetails => 'A obter detalhes do local...';

  @override
  String get placeSelectionPickupPermissionRationale =>
      'Precisamos da localização para sugerir a recolha. Escreve a morada manualmente.';

  @override
  String get placeSelectionCurrentLocationError =>
      'Não foi possível obter a localização atual.';

  @override
  String get placeSelectionPickupSuggestionsError =>
      'Não foi possível obter sugestões de recolha.';

  @override
  String get placeSelectionPickupSelectedPlaceError =>
      'Não foi possível obter a recolha selecionada.';

  @override
  String get placeSelectionPickupMapUpdateError =>
      'Não foi possível atualizar a recolha no mapa.';

  @override
  String get placeSelectionDestinationSuggestionsError =>
      'Não foi possível obter sugestões de destino.';

  @override
  String get placeSelectionDestinationSelectedPlaceError =>
      'Não foi possível obter o destino selecionado.';

  @override
  String get placeSelectionDestinationMapUpdateError =>
      'Não foi possível atualizar o destino no mapa.';

  @override
  String get transportTypeLoadFailed =>
      'Não foi possível carregar tipos de transporte.';

  @override
  String get transportTypeStandardDescription =>
      'Viagens do dia a dia com conforto.';

  @override
  String get transportTypeXlVanDescription =>
      'Mais espaço para grupos ou bagagem.';

  @override
  String get transportTypePremiumDescription =>
      'Conforto extra e prioridade no serviço.';

  @override
  String transportTypeFallbackDescription(Object typeName) {
    return '$typeName disponível para esta viagem.';
  }

  @override
  String get transportTypeEmptyTitle => 'Ainda não há tipos disponíveis.';

  @override
  String get transportTypeEmptyDescription =>
      'Vamos continuar com o modo standard.';

  @override
  String transportTypeFallbackContinueWith(Object typeName) {
    return 'Vamos continuar com $typeName.';
  }

  @override
  String get operationalReservationsTitle => 'Reservas operacionais';

  @override
  String get operationalReservationsDescription =>
      'Agende viagens futuras para clientes e atribua um motorista.';

  @override
  String get operationalReservationsCreateAction => 'Nova reserva';

  @override
  String get operationalReservationsEmptyTitle =>
      'Sem reservas operacionais futuras.';

  @override
  String get operationalReservationsEmptyDescription =>
      'As reservas agendadas pela equipa interna vão aparecer aqui.';

  @override
  String get operationalReservationsLoadError =>
      'Não foi possível carregar as reservas operacionais.';

  @override
  String get operationalReservationsCancelDialogTitle => 'Cancelar reserva?';

  @override
  String get operationalReservationsCancelDialogDescription =>
      'A reserva será cancelada e deixará de poder ativar uma viagem.';

  @override
  String get operationalReservationsCancelAction => 'Cancelar reserva';

  @override
  String get operationalReservationsCancelled => 'Reserva cancelada.';

  @override
  String get operationalReservationsCancelError =>
      'Não foi possível cancelar a reserva.';

  @override
  String get operationalReservationsEditAction => 'Editar';

  @override
  String get operationalReservationsFormCreateTitle =>
      'Nova reserva operacional';

  @override
  String get operationalReservationsFormEditTitle =>
      'Editar reserva operacional';

  @override
  String get operationalReservationsClientLabel => 'Cliente';

  @override
  String get operationalReservationsDriverLabel => 'Motorista';

  @override
  String get operationalReservationsScheduledAtLabel => 'Data e hora';

  @override
  String get operationalReservationsPickupLabel => 'Recolha';

  @override
  String get operationalReservationsDestinationLabel => 'Destino';

  @override
  String get operationalReservationsTransportTypeLabel => 'Tipo de transporte';

  @override
  String get operationalReservationsRequiredFieldError =>
      'Preencha todos os campos obrigatórios.';

  @override
  String get operationalReservationsAssignmentUnavailable =>
      'O motorista selecionado não está disponível para este horário.';

  @override
  String get operationalReservationsSaveError =>
      'Não foi possível guardar a reserva.';

  @override
  String get operationalReservationsPickPlace => 'Selecionar local';

  @override
  String get managerHomeTitle => 'Operações';

  @override
  String get managerHomeHeadline => 'Centro Operacional';

  @override
  String get managerHomeDescription =>
      'Acesso rápido a suporte de viagens e gestão operacional de motoristas.';

  @override
  String get managerHomeModulesTitle => 'Módulos';

  @override
  String get managerHomeModuleChatsTitle => 'Chats de viagem';

  @override
  String get managerHomeModuleChatsDescription =>
      'Inbox operacional para chats de viagens.';

  @override
  String get managerHomeModuleTripsTitle => 'Viagens Operacionais';

  @override
  String get managerHomeModuleTripsDescription =>
      'Acompanhe viagens e execute ações de suporte.';

  @override
  String get managerHomeModuleSupportRequestsTitle => 'Tickets de suporte';

  @override
  String get managerHomeModuleSupportRequestsDescription =>
      'Resolva pedidos operacionais de recuperação de acesso.';

  @override
  String get managerHomeModuleDriversTitle => 'Motoristas';

  @override
  String get managerHomeModuleDriversDescription =>
      'Gerir estado operacional e atribuições de viaturas.';

  @override
  String get managerDriversListTitle => 'Lista de motoristas';

  @override
  String get managerDriversEmptyTitle => 'Sem motoristas para apresentar.';

  @override
  String get managerDriversEmptyDescription =>
      'Quando existirem motoristas configurados, aparecem aqui para gestão operacional.';

  @override
  String get managerHomeModuleReportsTitle => 'Relatórios';

  @override
  String get managerHomeModuleReportsDescription =>
      'Consultar indicadores operacionais com filtros.';

  @override
  String get managerHomeModuleAuditTitle => 'Auditoria';

  @override
  String get managerHomeModuleAuditDescription =>
      'Consultar ações administrativas auditáveis.';

  @override
  String get managerHomeModuleEventsTitle => 'Eventos';

  @override
  String get managerHomeModuleEventsDescription =>
      'Gerir alertas e eventos operacionais.';

  @override
  String get managerHomeModuleLockedNote => 'Bloqueado pelo administrador';

  @override
  String get managerHomeLockedModuleDialogTitle => 'Módulo bloqueado';

  @override
  String get managerHomeLockedModuleDialogMessage =>
      'Bloqueado pelo administrador. Contacte o administrador para desbloquear este módulo.';

  @override
  String get managerHomePermissionsPendingTitle => 'Permissões por configurar';

  @override
  String get managerHomeNoModulesTitle => 'Sem acesso a módulos';

  @override
  String get managerHomeNoModulesDescription =>
      'Todos os módulos operacionais estão bloqueados pelo administrador.';

  @override
  String get managerTripsTitle => 'Viagens Operacionais';

  @override
  String get managerTripsFilterOpen => 'Em curso';

  @override
  String get managerTripsFilterFinalized => 'Finalizadas';

  @override
  String get managerTripsFilterCancelled => 'Canceladas';

  @override
  String get managerTripsEmptyState =>
      'Sem viagens operacionais para apresentar.';

  @override
  String get managerTripsLoadError =>
      'Não foi possível carregar as viagens operacionais.';

  @override
  String get managerTripSupportStatusLabel => 'Estado suporte';

  @override
  String get managerTripNoteLabel => 'Nota';

  @override
  String get managerTripReasonLabel => 'Motivo';

  @override
  String get managerTripTechnicalCodeLabel => 'Código técnico';

  @override
  String get managerTripUnfulfilledReasonUnavailable => 'Indisponível.';

  @override
  String managerTripUnfulfilledNoLocationsWithinKm(Object km) {
    return 'Sem localizações de motoristas num raio de $km km.';
  }

  @override
  String managerTripUnfulfilledNoAvailableNearPickupWithinKm(Object km) {
    return 'Sem motoristas disponíveis perto da recolha num raio de $km km.';
  }

  @override
  String get managerTripUnfulfilledPickupMissing =>
      'Ponto de recolha inválido ou em falta.';

  @override
  String get managerTripUnfulfilledDestinationMissing =>
      'Destino inválido ou em falta.';

  @override
  String get managerTripUnfulfilledNoAvailableDriversStatus =>
      'Não existem motoristas disponíveis neste momento.';

  @override
  String get managerTripUnfulfilledNoVehicleAssignmentForNearbyDrivers =>
      'Os motoristas próximos não têm viatura atribuída.';

  @override
  String get managerTripUnfulfilledNearbyDriversBusy =>
      'Os motoristas próximos estão ocupados.';

  @override
  String get managerTripUnfulfilledNearbyDriversReservationConflict =>
      'Os motoristas próximos têm conflito com reservas.';

  @override
  String get managerTripUnfulfilledNearbyDriversReservedInBatch =>
      'Os motoristas próximos ficaram reservados noutra atribuição.';

  @override
  String get managerTripUnfulfilledNoAssignableCandidate =>
      'Não foi possível atribuir motorista e viatura elegíveis.';

  @override
  String get managerTripUnfulfilledNoEligibleCandidates =>
      'Não foram encontrados candidatos elegíveis para atribuição.';

  @override
  String get managerTripUnfulfilledDriverTimeout =>
      'O motorista atribuído não aceitou dentro do tempo limite.';

  @override
  String get managerTripUnfulfilledReasonUnknown =>
      'Sem motorista disponível (motivo operacional não mapeado).';

  @override
  String get driverBackgroundTrackingDisclosureTitle =>
      'Permitir localização em segundo plano';

  @override
  String get driverBackgroundTrackingDisclosureMessage =>
      'Durante uma viagem ativa, precisamos da tua localização em segundo plano para atualizar o cliente e a operação, mesmo com a app minimizada. Fora de viagem ativa, a app não usa localização em segundo plano.';

  @override
  String get driverBackgroundTrackingDisclosureContinue => 'Continuar';

  @override
  String get driverBackgroundTrackingDisclosureDismiss => 'Agora não';

  @override
  String get driverBackgroundTrackingDisabledTitle =>
      'Localização em segundo plano desativada';

  @override
  String get driverBackgroundTrackingDisabledMessage =>
      'Com a permissão atual, a viagem só é atualizada enquanto a app estiver aberta. Permita “Sempre” nas Definições para continuar a partilhar localização em segundo plano durante a viagem.';

  @override
  String get driverBackgroundTrackingPermissionMissingTitle =>
      'Localização do motorista desativada';

  @override
  String get driverBackgroundTrackingPermissionMissingMessage =>
      'Permite o acesso à localização para atualizar a viagem atual. Depois ativa a opção “Sempre” para continuar a partilhar localização em segundo plano com a app minimizada.';

  @override
  String get driverBackgroundTrackingPermissionAction => 'Permitir localização';

  @override
  String get driverBackgroundTrackingOpenSettingsAction => 'Abrir Definições';

  @override
  String get saveActionLabel => 'Guardar';

  @override
  String get saveSuccessLabel => 'Alterações guardadas.';

  @override
  String get saveErrorLabel => 'Não foi possível guardar as alterações.';

  @override
  String get retryActionLabel => 'Tentar novamente';

  @override
  String get tripPackageManagementTitle => 'Pacotes de viagem';

  @override
  String get tripPackageManagementDescription =>
      'Crie e mantenha pacotes pré-pagos com destino, preço fixo e reserva operacional imediata.';

  @override
  String get tripPackageManagementHeadline => 'Catálogo de pacotes';

  @override
  String get tripPackageManagementCreateAction => 'Criar pacote';

  @override
  String get tripPackageManagementEditAction => 'Editar pacote';

  @override
  String get tripPackageManagementPhotoAction => 'Escolher fotografia';

  @override
  String get tripPackageManagementNameLabel => 'Nome do pacote';

  @override
  String get tripPackageManagementNameError =>
      'Introduza um nome com pelo menos 3 caracteres.';

  @override
  String get tripPackageManagementDescriptionLabel => 'Descrição';

  @override
  String get tripPackageManagementDescriptionError =>
      'Introduza uma descrição com pelo menos 10 caracteres.';

  @override
  String get tripPackageManagementOneWayPriceLabel => 'Preço só ida';

  @override
  String get tripPackageManagementRoundTripPriceLabel => 'Preço ida e volta';

  @override
  String get tripPackageManagementPriceError => 'Introduza um preço válido.';

  @override
  String get tripPackageManagementRoundTripPriceError =>
      'O preço ida e volta tem de ser superior ao preço só ida.';

  @override
  String get tripPackageManagementTransportTypeLabel => 'Tipo de transporte';

  @override
  String get tripPackageManagementTransportTypeError =>
      'Selecione um tipo de transporte.';

  @override
  String get tripPackageManagementDestinationLabel => 'Destino fixo';

  @override
  String get tripPackageManagementDestinationPlaceholder =>
      'Escolha o destino do pacote';

  @override
  String get tripPackageManagementDestinationAction => 'Escolher destino';

  @override
  String get tripPackageManagementCheckoutCopyLabel => 'Texto de checkout';

  @override
  String get tripPackageManagementCheckoutCopyError =>
      'Introduza o texto apresentado no checkout.';

  @override
  String get tripPackageManagementActiveLabel => 'Pacote ativo';

  @override
  String get tripPackageManagementPhotoPlaceholder =>
      'Adicione uma fotografia para apresentar o pacote.';

  @override
  String get tripPackageManagementEmpty =>
      'Ainda não existem pacotes configurados.';

  @override
  String get tripPackageManagementDeactivateAction => 'Desativar';

  @override
  String get tripPackageManagementActivateAction => 'Ativar';

  @override
  String get tripPackageManagementActiveChip => 'Ativo';

  @override
  String get tripPackageManagementInactiveChip => 'Inativo';

  @override
  String get tripPackageManagementLoadError =>
      'Não foi possível carregar os pacotes.';

  @override
  String get tripPackageManagementTransportTypeLoadError =>
      'Não foi possível carregar os tipos de transporte.';

  @override
  String get managerHomeModuleTripPackagesTitle => 'Pacotes';

  @override
  String get managerHomeModuleTripPackagesDescription =>
      'Gerir catálogo, preços e estado operacional dos pacotes.';

  @override
  String get managerPermissionManageTripPackages => 'Gerir pacotes de viagem';

  @override
  String get clientDashboardTripPackagesTitle => 'Pacotes';

  @override
  String get tripPackageLocationPickerEmpty =>
      'Pesquise uma morada para escolher a localização.';

  @override
  String get tripPackageLocationPickerError =>
      'Não foi possível carregar as localizações.';

  @override
  String get clientTripPackagesTitle => 'Pacotes de viagem';

  @override
  String get clientTripPackagesHeadline => 'Escolha um pacote pré-pago.';

  @override
  String get clientTripPackagesDescription =>
      'Reserve já a ida ou ida e volta com preço fixo e destino definido.';

  @override
  String get clientTripPackagesCatalogTitle => 'Catálogo disponível';

  @override
  String get clientTripPackagesEmpty =>
      'Não existem pacotes ativos neste momento.';

  @override
  String get clientTripPackagesBookingsTitle => 'As minhas marcações de pacote';

  @override
  String get clientTripPackagesBookingsEmpty =>
      'Ainda não tem compras de pacote.';

  @override
  String get clientTripPackagesLoadError =>
      'Não foi possível carregar os pacotes.';

  @override
  String get tripPackageBookingStatusConfirmed => 'Confirmado';

  @override
  String get tripPackageBookingStatusPartiallyUsed => 'Parcialmente utilizado';

  @override
  String get tripPackageBookingStatusPartiallyCancelled => 'Volta cancelada';

  @override
  String get tripPackageBookingStatusCompleted => 'Concluído';

  @override
  String get tripPackageBookingStatusCancelled => 'Cancelado';

  @override
  String get tripPackageBookingStatusOpsException => 'A aguardar operação';

  @override
  String get tripPackageBookingModeOneWay => 'Só ida';

  @override
  String get tripPackageBookingModeRoundTrip => 'Ida e volta';

  @override
  String get clientTripPackageBookingSectionTitle => 'Detalhes da marcação';

  @override
  String get clientTripPackagePickupLocationLabel => 'Local de recolha';

  @override
  String get clientTripPackagePickupLocationPlaceholder =>
      'Escolha o local de recolha';

  @override
  String get clientTripPackageOutboundTimeLabel => 'Hora da ida';

  @override
  String get clientTripPackageReturnTimeLabel => 'Hora da volta';

  @override
  String get clientTripPackageTimePlaceholder => 'Escolha data e hora';

  @override
  String get clientTripPackageSelectedPriceLabel => 'Preço selecionado';

  @override
  String get clientTripPackageConfirmAction => 'Confirmar pacote';

  @override
  String get clientTripPackageValidationError =>
      'Preencha a recolha e os horários obrigatórios.';

  @override
  String get clientTripPackageConfirmError =>
      'Não foi possível confirmar o pacote.';

  @override
  String get clientTripPackageBookingDetailTitle => 'Detalhe do pacote';

  @override
  String get clientTripPackageRefundedLabel => 'Valor reembolsado';

  @override
  String get clientTripPackageCancelBookingAction => 'Cancelar pacote';

  @override
  String get clientTripPackageCancelReturnAction => 'Cancelar volta';

  @override
  String get tripPackageLegStatusReserved => 'Reservado';

  @override
  String get tripPackageLegStatusActivating => 'A ativar';

  @override
  String get tripPackageLegStatusTripCreated => 'Viagem criada';

  @override
  String get tripPackageLegStatusCancelled => 'Cancelado';

  @override
  String get tripPackageLegStatusCompleted => 'Concluído';

  @override
  String get tripPackageLegStatusOpsException => 'Exceção operacional';

  @override
  String get clientTripPackageViewTripAction => 'Ver viagem';

  @override
  String get clientTripPackageIncludedBanner =>
      'Incluído num pacote pré-pago. Esta viagem não gera nova cobrança.';

  @override
  String get operationalIncidentsTitle => 'Incidentes operacionais';

  @override
  String get operationalIncidentsDescription =>
      'Reveja desvios, movimento pós-serviço e utilização operacional não autorizada.';

  @override
  String get operationalMonitoringSettingsTitle =>
      'Configuração de monitorização operacional';

  @override
  String get operationalMonitoringSettingsDescription =>
      'Ajuste raios, tolerâncias e limiares usados na deteção e revisão de incidentes operacionais.';

  @override
  String get operationalMonitoringSettingsHeadline =>
      'Parâmetros operacionais dos incidentes';

  @override
  String get operationalMonitoringSettingsLoadError =>
      'Não foi possível carregar a configuração de monitorização operacional.';

  @override
  String get operationalMonitoringSettingsMissingConfigWarning =>
      'A configuração ainda não existe. Preencha os campos para criar o documento canónico.';

  @override
  String get operationalMonitoringSettingsValidationRequired =>
      'Preencha um valor para este parâmetro.';

  @override
  String get operationalMonitoringSettingsValidationInvalid =>
      'Introduza um número válido.';

  @override
  String get operationalMonitoringSettingsValidationOutOfRange =>
      'O valor está fora do intervalo permitido para este parâmetro.';

  @override
  String get operationalMonitoringSettingsSaveAction => 'Guardar parâmetros';

  @override
  String get operationalMonitoringSettingsSaving => 'A guardar...';

  @override
  String get operationalMonitoringSettingsSaveSuccess =>
      'Configuração operacional atualizada com sucesso.';

  @override
  String get operationalMonitoringSettingsSaveError =>
      'Não foi possível guardar a configuração operacional.';

  @override
  String get operationalMonitoringSettingsMissingAdminError =>
      'Não foi possível identificar o utilizador autenticado para guardar a configuração.';

  @override
  String get operationalMonitoringSettingsLastUpdatedUnknown =>
      'Última atualização indisponível.';

  @override
  String operationalMonitoringSettingsLastUpdated(
    Object dateLabel,
    Object updatedBy,
  ) {
    return 'Última atualização: $dateLabel por $updatedBy';
  }

  @override
  String get operationalMonitoringSettingsGeofenceTitle =>
      'Geofences de contexto';

  @override
  String get operationalMonitoringSettingsGeofenceBody =>
      'As geofences de base e de serviço continuam a ser lidas do documento canónico. Este ecrã expõe os parâmetros numéricos usados pela deteção.';

  @override
  String get operationalMonitoringSettingsConfiguredLabel => 'Configurado';

  @override
  String get operationalMonitoringSettingsNotConfiguredLabel =>
      'Não configurado';

  @override
  String operationalMonitoringSettingsBaseGeofenceStatus(Object statusLabel) {
    return 'Geofence base: $statusLabel';
  }

  @override
  String operationalMonitoringSettingsServiceGeofencesStatus(Object count) {
    return 'Geofences de serviço: $count';
  }

  @override
  String get operationalMonitoringSettingsSectionDeviationTitle =>
      'Desvio em viagem ativa';

  @override
  String get operationalMonitoringSettingsSectionDeviationBody =>
      'Controla o corredor esperado, o tempo sustentado de desvio e as tolerâncias de distância usadas como sinal complementar.';

  @override
  String get operationalMonitoringSettingsRouteDeviationCorridorLabel =>
      'Corredor de desvio da rota (m)';

  @override
  String get operationalMonitoringSettingsRouteDeviationCorridorHelper =>
      'Distância máxima ao percurso esperado antes de iniciar contagem de desvio.';

  @override
  String get operationalMonitoringSettingsSustainedDeviationThresholdLabel =>
      'Tempo sustentado de desvio (s)';

  @override
  String get operationalMonitoringSettingsSustainedDeviationThresholdHelper =>
      'Tempo mínimo fora do corredor para abrir incidente de viagem ativa.';

  @override
  String get operationalMonitoringSettingsActiveTripVarianceKmLabel =>
      'Tolerância de variância em viagem (km)';

  @override
  String get operationalMonitoringSettingsActiveTripVarianceKmHelper =>
      'Sinal de apoio para comparar distância esperada vs. real em viagem.';

  @override
  String get operationalMonitoringSettingsActiveTripVariancePctLabel =>
      'Tolerância de variância em viagem (%)';

  @override
  String get operationalMonitoringSettingsActiveTripVariancePctHelper =>
      'Percentagem máxima de variância usada como evidência complementar.';

  @override
  String get operationalMonitoringSettingsSectionPostDropoffTitle =>
      'Pós-drop-off';

  @override
  String get operationalMonitoringSettingsSectionPostDropoffBody =>
      'Define o raio de espera após entrega, o período de graça e a tolerância ao regresso à base.';

  @override
  String get operationalMonitoringSettingsDropoffRadiusLabel =>
      'Raio de espera após drop-off (m)';

  @override
  String get operationalMonitoringSettingsDropoffRadiusHelper =>
      'Zona considerada conforme enquanto o motorista permanece junto ao ponto de entrega.';

  @override
  String get operationalMonitoringSettingsPostDropoffGraceLabel =>
      'Período de graça pós-drop-off (min)';

  @override
  String get operationalMonitoringSettingsPostDropoffGraceHelper =>
      'Tempo concedido após chegada ao destino antes de avaliar incumprimento.';

  @override
  String get operationalMonitoringSettingsPostDropoffAllowanceKmLabel =>
      'Movimento local permitido após drop-off (km)';

  @override
  String get operationalMonitoringSettingsPostDropoffAllowanceKmHelper =>
      'Margem local aceite antes de considerar desvio operacional após entrega.';

  @override
  String get operationalMonitoringSettingsPostDropoffVarianceKmLabel =>
      'Tolerância de regresso à base (km)';

  @override
  String get operationalMonitoringSettingsPostDropoffVarianceKmHelper =>
      'Diferença máxima em km no percurso esperado de regresso.';

  @override
  String get operationalMonitoringSettingsPostDropoffVariancePctLabel =>
      'Tolerância de regresso à base (%)';

  @override
  String get operationalMonitoringSettingsPostDropoffVariancePctHelper =>
      'Diferença máxima em percentagem no percurso esperado de regresso.';

  @override
  String get operationalMonitoringSettingsSectionNoTripTitle =>
      'Sem viagem ativa';

  @override
  String get operationalMonitoringSettingsSectionNoTripBody =>
      'Aplica-se ao contexto operacional sem viagem nem nova atribuição imediata.';

  @override
  String get operationalMonitoringSettingsNoTripAllowanceKmLabel =>
      'Movimento local permitido sem viagem (km)';

  @override
  String get operationalMonitoringSettingsNoTripAllowanceKmHelper =>
      'Margem local tolerada antes de gerar incidente sem viagem ativa.';

  @override
  String get operationalMonitoringSettingsNoTripGraceLabel =>
      'Período de graça sem viagem (min)';

  @override
  String get operationalMonitoringSettingsNoTripGraceHelper =>
      'Tempo antes de vigiar movimento operacional sem viagem ativa.';

  @override
  String get operationalMonitoringSettingsNextAssignmentLookaheadLabel =>
      'Janela para próxima atribuição (min)';

  @override
  String get operationalMonitoringSettingsNextAssignmentLookaheadHelper =>
      'Suprime incidentes quando existe uma nova atribuição iminente dentro desta janela.';

  @override
  String get operationalMonitoringSettingsSectionTelemetryTitle =>
      'Telemetria e replay';

  @override
  String get operationalMonitoringSettingsSectionTelemetryBody =>
      'Controla stale telemetry, auto-resolução e a densidade do replay guardado como evidência.';

  @override
  String get operationalMonitoringSettingsStaleTelemetryLabel =>
      'Limite de telemetria stale (s)';

  @override
  String get operationalMonitoringSettingsStaleTelemetryHelper =>
      'Sem novas localizações acima deste limite a monitorização fica suprimida.';

  @override
  String get operationalMonitoringSettingsIncidentClearanceLabel =>
      'Tempo para auto-resolução (s)';

  @override
  String get operationalMonitoringSettingsIncidentClearanceHelper =>
      'Tempo contínuo em conformidade necessário para fechar automaticamente o incidente.';

  @override
  String get operationalMonitoringSettingsReplayDistanceLabel =>
      'Distância mínima entre amostras de replay (m)';

  @override
  String get operationalMonitoringSettingsReplayDistanceHelper =>
      'Downsampling mínimo por distância no trilho guardado como evidência.';

  @override
  String get operationalMonitoringSettingsReplayIntervalLabel =>
      'Intervalo mínimo entre amostras de replay (s)';

  @override
  String get operationalMonitoringSettingsReplayIntervalHelper =>
      'Downsampling mínimo por tempo no trilho guardado como evidência.';

  @override
  String get operationalMonitoringSettingsSectionApprovalsTitle =>
      'Aprovações operacionais';

  @override
  String get operationalMonitoringSettingsSectionApprovalsBody =>
      'Ajusta a confirmação de chegada ao destino numa aprovação temporária.';

  @override
  String get operationalMonitoringSettingsApprovalRadiusLabel =>
      'Raio de chegada ao destino aprovado (m)';

  @override
  String get operationalMonitoringSettingsApprovalRadiusHelper =>
      'Distância usada para concluir uma aprovação com destino específico.';

  @override
  String get operationalIncidentsEmptyState =>
      'Não existem incidentes operacionais neste momento.';

  @override
  String get operationalIncidentsLoadError =>
      'Não foi possível carregar os incidentes operacionais.';

  @override
  String get operationalIncidentStatusOpen => 'Aberto';

  @override
  String get operationalIncidentStatusAcknowledged => 'Reconhecido';

  @override
  String get operationalIncidentStatusApproved => 'Exceção aprovada';

  @override
  String get operationalIncidentStatusDismissed => 'Descartado';

  @override
  String get operationalIncidentStatusConfirmed => 'Confirmado';

  @override
  String get operationalIncidentExpectedKmLabel => 'Km esperados';

  @override
  String get operationalIncidentActualKmLabel => 'Km reais';

  @override
  String get operationalIncidentExtraKmLabel => 'Km extra';

  @override
  String get operationalIncidentVariancePctLabel => 'Variação';

  @override
  String get operationalIncidentMapTitle => 'Resumo do percurso';

  @override
  String get operationalIncidentMapSubtitle =>
      'Veja a rota esperada, o movimento registado e a última posição recebida.';

  @override
  String get operationalIncidentMapSubtitleExpectedOnly =>
      'Veja a rota esperada e a última posição recebida.';

  @override
  String get operationalIncidentMapSubtitleActualOnly =>
      'Veja o movimento registado e a última posição recebida.';

  @override
  String get operationalIncidentMapSubtitleLatestOnly =>
      'Veja a última posição recebida.';

  @override
  String get operationalIncidentMapStartMarker => 'Início';

  @override
  String get operationalIncidentMapLatestMarker => 'Última posição';

  @override
  String get operationalIncidentMapExpectedRouteMissing =>
      'Sem rota esperada disponível.';

  @override
  String operationalIncidentMapExpectedRoutePoints(Object count) {
    return 'Rota esperada: $count pontos';
  }

  @override
  String get operationalIncidentMapActualPathMissing =>
      'Sem percurso registado até ao momento.';

  @override
  String operationalIncidentMapActualPathPoints(Object count) {
    return 'Movimento registado: $count pontos';
  }

  @override
  String get operationalIncidentMapOnlyLatestLocation =>
      'O mapa está centrado na última posição conhecida.';

  @override
  String get operationalIncidentMapLimitedDataHint =>
      'Ainda não existem pontos suficientes para desenhar o percurso completo. O mapa mostra a última posição disponível.';

  @override
  String get operationalIncidentApproveRepositionTitle =>
      'Aprovar reposicionamento';

  @override
  String get operationalIncidentApproveRepositionDescription =>
      'Registe uma exceção operacional temporária com motivo e expiração obrigatórios.';

  @override
  String get operationalIncidentDriverFieldLabel => 'Motorista';

  @override
  String get operationalIncidentReasonFieldLabel => 'Motivo';

  @override
  String get operationalIncidentReasonFieldError =>
      'Indique o motivo da aprovação.';

  @override
  String get operationalIncidentExpiryFieldLabel => 'Duração';

  @override
  String get operationalIncidentAllowedRadiusFieldLabel => 'Raio permitido (m)';

  @override
  String get operationalIncidentAllowedRadiusFieldHint => 'Opcional. Ex.: 300';

  @override
  String get operationalIncidentAllowedRadiusFieldError =>
      'Indique um raio válido em metros.';

  @override
  String get operationalIncidentAllowedRadiusMissingLocationError =>
      'Sem localização recente para criar a área permitida.';

  @override
  String get operationalIncidentAllowedRadiusHelper =>
      'Se indicar um raio, a aprovação passa a permitir movimento numa área circular centrada na localização operacional atual.';

  @override
  String get operationalIncidentApproveAction => 'Aprovar exceção';

  @override
  String get operationalIncidentApproveDescription =>
      'A exceção fica auditada, com motivo obrigatório e expiração limitada.';

  @override
  String get operationalIncidentApproveSuccess =>
      'Exceção operacional aprovada.';

  @override
  String get operationalIncidentApproveError =>
      'Não foi possível aprovar a exceção operacional.';

  @override
  String get operationalIncidentNoteFieldLabel => 'Nota';

  @override
  String get operationalIncidentNoteFieldError =>
      'Indique uma nota para esta ação.';

  @override
  String get operationalIncidentAcknowledgeAction => 'Reconhecer';

  @override
  String get operationalIncidentAcknowledgeDescription =>
      'Marca o incidente como visto pela operação sem o encerrar.';

  @override
  String get operationalIncidentDismissAction => 'Descartar falso positivo';

  @override
  String get operationalIncidentDismissDescription =>
      'Fecha o incidente como falso positivo e mantém a decisão auditada.';

  @override
  String get operationalIncidentConfirmAction => 'Confirmar violação';

  @override
  String get operationalIncidentConfirmDescription =>
      'Fecha o incidente como confirmado sem aplicar penalizações automáticas.';

  @override
  String get operationalIncidentNoCandidates =>
      'Não existem janelas operacionais elegíveis para aprovação preventiva.';

  @override
  String get operationalIncidentDetailTitle => 'Detalhe do incidente';

  @override
  String get operationalIncidentInfoAction => 'Como funciona';

  @override
  String get operationalIncidentInfoTitle => 'Como este incidente foi gerado';

  @override
  String get operationalIncidentInfoDescription =>
      'Um incidente é aberto quando o veículo entra num contexto operacional monitorizado e o sistema deteta movimento sustentado fora do comportamento esperado. Isso pode acontecer durante uma viagem ativa, após o drop-off ou quando existe circulação sem viagem atribuída.\n\nNeste detalhe encontra a última posição recebida, o percurso esperado quando existir, o movimento registado, os momentos-chave e a decisão tomada pela operação.\n\nO incidente serve para revisão e auditoria. Neste fluxo não existem penalizações automáticas nem bloqueios imediatos.';

  @override
  String get operationalIncidentInfoDismissAction => 'Percebi';

  @override
  String get operationalIncidentNotFound =>
      'O incidente já não está disponível.';

  @override
  String get operationalIncidentReviewError =>
      'Não foi possível concluir a ação sobre o incidente.';

  @override
  String get operationalIncidentReviewSuccess => 'Ação registada com sucesso.';

  @override
  String get operationalIncidentTripEvidenceTitle => 'Km da viagem ativa';

  @override
  String get operationalIncidentPostDropoffEvidenceTitle =>
      'Km pós-dropoff / retorno à base';

  @override
  String get operationalIncidentNoTripEvidenceTitle =>
      'Km sem viagem atribuída';

  @override
  String get operationalIncidentTotalEvidenceTitle =>
      'Km totais do ciclo operacional';

  @override
  String get operationalIncidentLinkedApprovalTitle => 'Exceção ligada';

  @override
  String get operationalIncidentReviewActionsTitle => 'Ações de revisão';

  @override
  String get operationalIncidentAuditTrailTitle => 'Trilho de auditoria';

  @override
  String get operationalIncidentAuditTrailEmpty =>
      'Ainda não existem eventos registados.';

  @override
  String get operationalIncidentTypeActiveTrip =>
      'Desvio sustentado em viagem ativa';

  @override
  String get operationalIncidentTypeUnauthorizedMovement =>
      'Movimento operacional não autorizado';

  @override
  String get operationalIncidentSubreasonAbandonedReturn =>
      'Retorno à base abandonado';

  @override
  String get operationalIncidentSubreasonNoTripMovement =>
      'Movimento sem viagem atribuída';

  @override
  String get operationalIncidentCurrentStateLabel => 'Estado atual';

  @override
  String get operationalIncidentTripContextLabel => 'Viagem';

  @override
  String get operationalIncidentStartedAtLabel => 'Início';

  @override
  String get operationalIncidentDurationLabel => 'Duração';

  @override
  String get operationalIncidentCurrentLocationLabel =>
      'Última posição recebida';

  @override
  String get operationalIncidentKmSummaryLabel => 'Resumo km';

  @override
  String get operationalIncidentNoTripLabel => 'Sem viagem atribuída';

  @override
  String get operationalIncidentTripContextActiveTrip => 'Viagem em curso';

  @override
  String get operationalIncidentTripContextPostDropoff =>
      'Última viagem concluída';

  @override
  String get operationalIncidentTripContextNoClientTrip =>
      'Sem viagem de cliente associada';

  @override
  String get operationalIncidentOperationalWindowLabel =>
      'Contexto operacional';

  @override
  String get operationalIncidentVehicleLabel => 'Viatura';

  @override
  String get operationalIncidentNoVehicleLabel => 'Sem viatura identificada';

  @override
  String get operationalIncidentCoordinatesLabel => 'Coordenadas';

  @override
  String get operationalIncidentNoDataLabel => 'Sem registo';

  @override
  String get operationalIncidentOpenLabel => 'Por resolver';

  @override
  String get operationalIncidentWindowActiveTrip => 'Viagem ativa';

  @override
  String get operationalIncidentWindowPostDropoff => 'Pós-drop-off';

  @override
  String get operationalIncidentWindowNoTripOperational =>
      'Sem viagem atribuída';

  @override
  String get operationalIncidentTripStartedAtLabel => 'Início da viagem';

  @override
  String get operationalIncidentDropoffAtLabel => 'Drop-off';

  @override
  String get operationalIncidentPostDropoffWindowLabel => 'Janela pós-dropoff';

  @override
  String get operationalIncidentResolvedAtLabel => 'Resolução';

  @override
  String get operationalIncidentStatusLabel => 'Estado';

  @override
  String get operationalIncidentTimelineTitle => 'Marcos temporais';

  @override
  String get operationalIncidentApprovalStatusActive => 'Ativa';

  @override
  String get operationalIncidentApprovalStatusExpired => 'Expirada';

  @override
  String get operationalIncidentApprovalStatusCompleted => 'Concluída';

  @override
  String get operationalIncidentApprovalStatusRevoked => 'Revogada';

  @override
  String get operationalIncidentDecisionNotesTitle => 'Notas e decisão';

  @override
  String get operationalIncidentResolutionReasonLabel => 'Motivo de resolução';

  @override
  String get operationalIncidentReviewNoteLabel => 'Nota de revisão';

  @override
  String get operationalIncidentAuditEventCreated => 'Incidente criado';

  @override
  String get operationalIncidentAuditEventAcknowledged =>
      'Incidente reconhecido pela operação';

  @override
  String get operationalIncidentAuditEventDismissed =>
      'Incidente marcado como falso positivo';

  @override
  String get operationalIncidentAuditEventConfirmed =>
      'Incidente confirmado pela operação';

  @override
  String get operationalIncidentAuditEventApprovedException =>
      'Exceção operacional aprovada';

  @override
  String get operationalIncidentAuditEventAutoResolved =>
      'Incidente resolvido automaticamente';

  @override
  String get operationalIncidentAuditEventApprovalCreated =>
      'Aprovação operacional criada';

  @override
  String get operationalIncidentAuditEventTelemetryEvidenceUpdated =>
      'Evidência telemática atualizada';

  @override
  String get operationalIncidentResolutionDismissedByReviewer =>
      'Fechado como falso positivo pela operação';

  @override
  String get operationalIncidentResolutionConfirmedByReviewer =>
      'Fechado como violação confirmada pela operação';

  @override
  String get operationalIncidentResolutionApprovedException =>
      'Fechado com aprovação de exceção operacional';

  @override
  String get operationalIncidentResolutionReturnedToCompliantPath =>
      'O veículo voltou ao percurso esperado';

  @override
  String get operationalIncidentResolutionEnteredWaitingZone =>
      'O veículo regressou à zona de espera permitida';

  @override
  String get operationalIncidentResolutionEnteredBase =>
      'O veículo entrou na base';

  @override
  String get operationalIncidentResolutionEnteredServiceGeofence =>
      'O veículo entrou numa zona de serviço autorizada';

  @override
  String get operationalIncidentResolutionNextAssignmentStarted =>
      'Foi iniciada uma nova atribuição';

  @override
  String get operationalIncidentResolutionApprovalBecameActive =>
      'Entrou em vigor uma aprovação operacional';

  @override
  String get operationalIncidentResolutionWentOffDuty =>
      'A monitorização terminou porque o motorista ficou fora de serviço';

  @override
  String get operationalIncidentResolutionStaleTelemetry =>
      'A monitorização foi suspensa por falta de localização recente';

  @override
  String operationalIncidentDurationMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String operationalIncidentDurationHoursMinutes(Object hours, Object minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get operationalStateOnActiveTrip => 'Em viagem ativa';

  @override
  String get operationalStatePostDropoffWaiting => 'Espera pós-dropoff';

  @override
  String get operationalStateReturningToBase => 'A regressar à base';

  @override
  String get operationalStateAtBase => 'Na base';

  @override
  String get operationalStateApprovedReposition => 'Reposicionamento aprovado';

  @override
  String get operationalStateOperationalIdle => 'Operacional sem viagem';

  @override
  String get operationalStateOffDuty => 'Fora de serviço';

  @override
  String get driverOperationalMonitoringTitle =>
      'Monitorização operacional do veículo';

  @override
  String get driverOperationalMonitoringBody =>
      'Durante o período operacional e de disponibilidade, a empresa monitoriza o uso do veículo de serviço para revisão operacional e auditoria. O acesso é restrito e não existem penalizações automáticas neste MVP.';

  @override
  String get placeSelectionRecentRemoveAction => 'Remover dos recentes';

  @override
  String get adminUsersEditPasswordLabel => 'Nova palavra-passe';

  @override
  String get adminUsersEditPasswordHint =>
      'Opcional. Preencha apenas se quiser alterar a palavra-passe deste utilizador.';

  @override
  String get tripRequestRepeatAction => 'Pedir novamente';

  @override
  String get tripRequestTimerRemainingSuffix => 'restante';

  @override
  String get tripRequestTimerElapsedSuffix => 'decorrido';

  @override
  String get tripRequestTimerLoading => 'A carregar temporizador…';

  @override
  String get tripRequestTimerUnavailable => 'Temporizador indisponível.';

  @override
  String get tripRequestNoDriversDialogTitle => 'Sem motoristas disponíveis';

  @override
  String get tripRequestNoDriversDialogBody =>
      'Não encontrámos um motorista disponível para esta viagem. Se precisar de ajuda, contacte o suporte.';

  @override
  String tripRequestNoDriversDialogBodyWithPhone(Object phone) {
    return 'Não encontrámos um motorista disponível para esta viagem. Se precisar de ajuda, contacte o suporte em $phone.';
  }

  @override
  String get tripRequestSupportCallAction => 'Ligar para suporte';

  @override
  String get tripRequestSupportCallUnavailable =>
      'Não foi possível iniciar a chamada para o suporte.';

  @override
  String get tripPackageManagementCatalogDescription =>
      'Gerir produtos comerciais com destino fixo, preço fixo e tipos de transporte permitidos.';

  @override
  String get tripPackageManagementFixedPriceDestinationLabel => 'Destino fixo';

  @override
  String get tripPackageManagementDestinationPickerTitle =>
      'Selecionar destino';

  @override
  String get tripPackageManagementDestinationPickerHint => 'Procurar destino';

  @override
  String get tripPackageManagementDestinationRequiredError =>
      'Selecione o destino fixo do pacote.';

  @override
  String get tripPackageManagementPhotoRequiredError =>
      'A fotografia do pacote é obrigatória.';

  @override
  String get tripPackageManagementFixedPriceLabel => 'Preço fixo';

  @override
  String get tripPackageManagementSalesActiveLabel => 'Vendas ativas';

  @override
  String get tripPackageManagementSalesActiveHint =>
      'Quando desligado, o pacote deixa de aparecer para novas compras.';

  @override
  String get tripPackageManagementAllowedTransportTypesTitle =>
      'Tipos de transporte permitidos';

  @override
  String get tripPackageManagementAllowedTransportTypesHint =>
      'O cliente só poderá comprar este pacote com um dos tipos abaixo.';

  @override
  String get tripPackageManagementTransportTypeRequiredError =>
      'Selecione pelo menos um tipo de transporte.';

  @override
  String get tripPackageManagementTransportTypeUnavailableError =>
      'Os tipos de transporte selecionados já não estão disponíveis.';

  @override
  String get tripPackageManagementDeleteAction => 'Eliminar';

  @override
  String get tripPackageManagementArchiveTitle => 'Arquivar pacote';

  @override
  String get tripPackageManagementArchiveBody =>
      'O pacote deixa de aparecer no catálogo para novas compras. Marcações já aprovadas mantêm-se válidas.';

  @override
  String get tripPackageManagementArchiveSuccess =>
      'Pacote arquivado com sucesso.';

  @override
  String get tripPackageManagementArchiveError =>
      'Não foi possível arquivar o pacote.';

  @override
  String get tripPackageManagementDeleteTitle => 'Eliminar pacote';

  @override
  String get tripPackageManagementDeleteBody =>
      'Eliminar o template bloqueia novas vendas. Marcações futuras já aprovadas continuam válidas até existir cancelamento explícito.';

  @override
  String get tripPackageManagementDeleteSuccess =>
      'Pacote eliminado com sucesso.';

  @override
  String tripPackageManagementDeleteSuccessWithRefunds(Object count) {
    return 'Pacote eliminado com sucesso. Marcações reembolsadas: $count.';
  }

  @override
  String get tripPackageManagementDeleteError =>
      'Não foi possível eliminar o pacote.';

  @override
  String get tripPackageManagementPermissionError =>
      'Sem permissão para gerir pacotes. Atualize a sessão e confirme a permissão de catálogo.';

  @override
  String get confirmActionLabel => 'Confirmar';

  @override
  String get chatSupportTitle => 'Suporte';

  @override
  String get chatSupportEmptyTitle => 'Suporte operacional';

  @override
  String get chatSupportEmptyDescription =>
      'Escreva uma mensagem para falar com a equipa operacional.';

  @override
  String get chatUnavailableError =>
      'Não foi possível abrir o chat neste momento.';

  @override
  String get chatTripChatTitle => 'Chat da viagem';

  @override
  String get chatTripChatEmptyTitle => 'Chat da viagem';

  @override
  String get chatTripChatEmptyDescription =>
      'Ainda não existem mensagens nesta viagem.';

  @override
  String get chatNoActiveTrip => 'Sem viagem ativa para conversar.';

  @override
  String get chatOpsConversationTitle => 'Conversa';

  @override
  String get chatOpsConversationNotFound => 'Conversa não encontrada.';

  @override
  String get chatOpsConversationEmptyTitle => 'Conversa operacional';

  @override
  String get chatOpsConversationEmptyDescription =>
      'Ainda não existem mensagens.';

  @override
  String get chatOpsConversationLoadError =>
      'Não foi possível carregar a conversa.';

  @override
  String get chatOpsListTitle => 'Conversas';

  @override
  String get chatOpsFilterAll => 'Todas';

  @override
  String get chatOpsFilterSupport => 'Suporte';

  @override
  String get chatOpsFilterTrip => 'Viagem';

  @override
  String get chatOpsFilterNeedsAttention => 'Precisa atenção';

  @override
  String get chatOpsEmptyState => 'Sem conversas para mostrar.';

  @override
  String get chatOpsNoMessages => 'Sem mensagens ainda.';

  @override
  String get chatOpsLoadError => 'Não foi possível carregar as conversas.';

  @override
  String chatOpsSupportThreadTitle(Object clientId) {
    return 'Suporte · $clientId';
  }

  @override
  String chatOpsTripThreadTitle(Object tripId) {
    return 'Viagem · $tripId';
  }

  @override
  String get chatMessagesLoadError => 'Não foi possível carregar as mensagens.';

  @override
  String get chatComposerHint => 'Escrever mensagem';

  @override
  String get chatSendAction => 'Enviar';

  @override
  String get chatClosedNotice =>
      'Esta conversa está fechada para novas mensagens.';

  @override
  String get chatMessageTimestampNow => 'Agora';

  @override
  String get chatSenderRoleClient => 'Cliente';

  @override
  String get chatSenderRoleDriver => 'Condutor';

  @override
  String get chatSenderRoleAdmin => 'Admin';

  @override
  String get chatSenderRoleManager => 'Gestor';

  @override
  String get chatSenderRoleOps => 'Operação';

  @override
  String get chatSenderRoleSystem => 'Sistema';

  @override
  String get chatSenderRoleUnknown => 'Desconhecido';

  @override
  String get settingsSupportChatAction => 'Falar com o suporte';

  @override
  String get clientDashboardSupportCta => 'Suporte';

  @override
  String get clientTripCurrentBackHomeAction => 'Voltar ao início';

  @override
  String get clientDashboardViewTripAction => 'Acompanhar viagem';

  @override
  String get clientTripReuseRouteError =>
      'Não foi possível reutilizar o percurso da viagem.';

  @override
  String get clientTripCancelAndRepeatAction => 'Cancelar e pedir novamente';

  @override
  String get driverActiveTripChatTooltip => 'Abrir chat da viagem';

  @override
  String get driverActiveTripOpeningDialog => 'A abrir viagem ativa';

  @override
  String get driverTripsLoadingDialog => 'A carregar viagens';

  @override
  String driverActiveTripTerminalFeedback(Object status) {
    return 'Viagem $status.';
  }

  @override
  String get driverActiveTripSyncingCurrentState =>
      'A sincronizar o estado atual da viagem do motorista.';

  @override
  String get validationMaxLength240 => 'Introduza no máximo 240 caracteres.';

  @override
  String get driverHomeViewTripHistoryAction => 'Ver histórico de viagens';

  @override
  String get managerTripSupportSectionTitle => 'Suporte';

  @override
  String get managerTripOpenChatAction => 'Abrir chat da viagem';

  @override
  String get managerTripSaveSupportAction => 'Guardar suporte';

  @override
  String get managerTripCancelSupportAction => 'Cancelar viagem (suporte)';

  @override
  String get managerTripCancelDialogTitle => 'Cancelar viagem';

  @override
  String get managerTripOperationalStateSectionTitle => 'Estado operacional';

  @override
  String get managerTripDriverRefusalsSectionTitle => 'Recusas de motorista';

  @override
  String get managerTripSupportSavedSuccess => 'Suporte atualizado.';

  @override
  String get managerTripNoDriverRefusals =>
      'Recusas de motorista: sem registos.';

  @override
  String get managerTripInternalNoteLabel => 'Nota interna';

  @override
  String get validationMaxLength500 => 'Introduza no máximo 500 caracteres.';

  @override
  String get validationMinLength3 => 'Introduza pelo menos 3 caracteres.';

  @override
  String managerTripLastUpdatedLabel(Object value) {
    return 'Última atualização: $value';
  }

  @override
  String managerTripUpdatedByLabel(Object value) {
    return 'Atualizado por: $value';
  }

  @override
  String get managerTripDetailLoadError => 'Falha ao carregar a viagem.';

  @override
  String get authInvalidSessionReauthenticate =>
      'Sessão inválida. Reautentique-se.';

  @override
  String get managerTripSupportSaveError => 'Falha ao guardar suporte.';

  @override
  String get managerTripCancelReasonLabel => 'Motivo obrigatório';

  @override
  String get managerTripCancelReasonRequired =>
      'Introduza o motivo do cancelamento.';

  @override
  String get managerTripCancelSuccess => 'Cancelamento enviado com sucesso.';

  @override
  String get managerTripCancelError => 'Falha ao cancelar viagem.';

  @override
  String get clientTripPackageBookingCancelSuccess =>
      'Compra cancelada com sucesso.';

  @override
  String get clientTripPackageBookingCancelError =>
      'Não foi possível cancelar a compra.';

  @override
  String get clientTripPackageBookingCommercialSectionTitle =>
      'Estado comercial';

  @override
  String get clientTripPackageBookingStatusLabel => 'Estado do booking';

  @override
  String get clientTripPackageBookingScheduleLabel => 'Horário';

  @override
  String get clientTripPackageBookingPickupLabel => 'Recolha';

  @override
  String get clientTripPackageBookingDestinationLabel => 'Destino';

  @override
  String get clientTripPackageBookingTransportLabel => 'Transporte';

  @override
  String get clientTripPackageBookingPriceLabel => 'Preço';

  @override
  String get clientTripPackageBookingTotalChargedLabel => 'Total cobrado';

  @override
  String get clientTripPackageBookingTotalRefundedLabel => 'Total reembolsado';

  @override
  String get clientTripPackageBookingCancellationUntilLabel =>
      'Cancelamento até';

  @override
  String get clientTripPackageBookingTeamDecisionLabel => 'Decisão da equipa';

  @override
  String get clientTripPackageBookingApprovalRequestLabel =>
      'Pedido de aprovação';

  @override
  String get clientTripPackageBookingDecisionDateLabel => 'Decisão tomada em';

  @override
  String get clientTripPackageBookingDecisionReasonLabel => 'Motivo da decisão';

  @override
  String get clientTripPackageBookingCancellationReasonLabel =>
      'Motivo do cancelamento';

  @override
  String get clientTripPackageBookingOperationalSectionTitle =>
      'Estado operacional';

  @override
  String get clientTripPackageBookingReservationLabel => 'Reserva';

  @override
  String get clientTripPackageBookingTripLabel => 'Viagem';

  @override
  String get clientTripPackageBookingOperationalStateLabel =>
      'Estado operacional';

  @override
  String get clientTripPackageBookingOpsQueueLabel => 'Fila operacional';

  @override
  String get clientTripPackageBookingOpsIncidentLabel =>
      'Incidente operacional';

  @override
  String get clientTripPackageBookingCancelAction => 'Cancelar compra';

  @override
  String get clientTripPackageBookingCancelUnavailable =>
      'Este booking já não pode ser cancelado pelo cliente.';

  @override
  String get clientTripPackageBookingTripNotCreated => 'Ainda não criado';

  @override
  String get clientTripPackageFixedDestinationChip => 'Destino fixo';

  @override
  String get clientTripPackageNoMinSeatsChip => 'Sem lugares mínimos';

  @override
  String get clientTripPackageBuySectionTitle => 'Comprar package';

  @override
  String get clientTripPackageTransportLabel => 'Transporte';

  @override
  String get clientTripPackageConfirmPurchaseAction => 'Confirmar compra';

  @override
  String get clientTripPackageAboutTransportTitle => 'Sobre o transporte';

  @override
  String get clientTripPackageCancellationTitle => 'Cancelamento';

  @override
  String get clientTripPackageSelectPickupTitle => 'Selecionar recolha';

  @override
  String get clientTripPackagesFlexChip =>
      'Recolha, data e hora escolhidas por si';

  @override
  String get tripPackageOpsTitle => 'Operação dos packages';

  @override
  String get tripPackageOpsQueueSectionTitle => 'Fila operacional';

  @override
  String get tripPackageOpsBookingApprovedSuccess =>
      'Booking aprovado com sucesso.';

  @override
  String get tripPackageOpsBookingApproveError =>
      'Não foi possível aprovar o booking.';

  @override
  String get tripPackageOpsRejectDialogTitle => 'Rejeitar booking';

  @override
  String get tripPackageOpsRejectAction => 'Rejeitar';

  @override
  String get tripPackageOpsBookingRejectedSuccess =>
      'Booking rejeitado com sucesso.';

  @override
  String get tripPackageOpsBookingRejectError =>
      'Não foi possível rejeitar o booking.';

  @override
  String tripPackageOpsBookingIdLabel(Object bookingId) {
    return 'Booking: $bookingId';
  }

  @override
  String get tripPackageManagementArchiveAction => 'Arquivar';

  @override
  String get adminStatementStructuredFiltersTitle => 'Filtros estruturados';

  @override
  String get adminStatementScopeTitle => 'Âmbito do extrato';

  @override
  String get adminStatementFilterClientButton => 'Filtrar cliente';

  @override
  String get adminStatementAllClientsButton => 'Todos os clientes';

  @override
  String get adminStatementFiltersPresetsTitle => 'Filtros e presets';

  @override
  String get adminStatementManualChip => 'Manual';

  @override
  String get adminStatementHeaderTitle => 'Extrato';

  @override
  String get adminStatementDateColumn => 'Data';

  @override
  String get adminStatementMovementColumn => 'Movimento';

  @override
  String get adminStatementClientColumn => 'Cliente';

  @override
  String get adminStatementTypeColumn => 'Tipo';

  @override
  String get adminStatementReasonColumn => 'Motivo';

  @override
  String get adminStatementDeltaColumn => 'Delta';

  @override
  String get adminStatementBalanceAfterColumn => 'Saldo após';

  @override
  String get adminStatementTripColumn => 'Viagem';

  @override
  String get adminStatementDriverColumn => 'Motorista';

  @override
  String get adminStatementVehicleColumn => 'Viatura';

  @override
  String get adminStatementNoClientFound => 'Nenhum cliente encontrado.';

  @override
  String get adminStatementClientLoadError =>
      'Não foi possível carregar clientes.';

  @override
  String get adminClientStatementTitle => 'Extrato do Cliente';

  @override
  String get adminClientStatementSearchHint => 'Pesquisar cliente';

  @override
  String get adminDriverStatementFilterDriverButton => 'Filtrar motorista';

  @override
  String get adminDriverStatementAllDriversButton => 'Todos os motoristas';

  @override
  String get adminDriverStatementHeaderTitle => 'Extrato do motorista';

  @override
  String get adminDriverStatementReferenceColumn => 'Referência';

  @override
  String get adminDriverStatementRequestColumn => 'Pedido';

  @override
  String get adminDriverStatementStatusColumn => 'Estado';

  @override
  String get adminDriverStatementKmColumn => 'Km';

  @override
  String get adminDriverStatementDurationColumn => 'Duração';

  @override
  String get adminDriverStatementGrossColumn => 'Bruto';

  @override
  String get adminDriverStatementDebtColumn => 'Dívida';

  @override
  String get adminDriverStatementNoDriverFound =>
      'Nenhum motorista encontrado.';

  @override
  String get adminDriverStatementDriverLoadError =>
      'Não foi possível carregar motoristas.';

  @override
  String get adminDriverStatementTitle => 'Extrato do Motorista';

  @override
  String get adminDriverStatementSearchHint => 'Pesquisar motorista';

  @override
  String get adminDriverStatementTotalTripsTooltip =>
      'Total de viagens atribuídas aos motoristas neste extrato.';

  @override
  String get adminDriverStatementCompletedTripsTooltip =>
      'Viagens deste extrato que chegaram ao estado concluído.';

  @override
  String get adminDriverStatementTotalDurationTooltip =>
      'Tempo total acumulado das viagens incluídas neste extrato.';

  @override
  String get adminHomeSupportConversationsTitle => 'Conversas';

  @override
  String get adminHomeSupportConversationsDescription =>
      'Acompanhar chats de suporte e de viagens em tempo real.';

  @override
  String get adminOpsFilterWithDebt => 'Com dívida';

  @override
  String get adminOpsFilterWithoutDebt => 'Sem dívida';

  @override
  String get adminOpsPanoramaTitle => 'Panorama Operacional';

  @override
  String get adminOpsPanoramaTripsHeader => 'Viagens';

  @override
  String adminOpsPanoramaGroupingLabel(Object mode) {
    return 'Agrupamento $mode';
  }

  @override
  String get adminOpsPanoramaGroupColumn => 'Grupo';

  @override
  String get adminOpsPanoramaRequestsColumn => 'Pedidos';

  @override
  String get adminOpsPanoramaCompletedColumn => 'Concluídas';

  @override
  String get adminOpsPanoramaCancelledColumn => 'Canceladas';

  @override
  String get adminOpsPanoramaNoShowColumn => 'No-show';

  @override
  String get adminOpsPanoramaKmColumn => 'Km';

  @override
  String get adminOpsPanoramaDurationColumn => 'Duração';

  @override
  String get adminOpsPanoramaGrossColumn => 'Bruto';

  @override
  String get adminOpsPanoramaDebtColumn => 'Dívida';

  @override
  String get adminOpsPanoramaReferenceColumn => 'Referência';

  @override
  String get adminOpsPanoramaClientColumn => 'Cliente';

  @override
  String get adminOpsPanoramaEndColumn => 'Fim';

  @override
  String get adminOpsPanoramaTotalColumn => 'Total';

  @override
  String get adminOpsPanoramaRequestColumn => 'Pedido';

  @override
  String get adminOpsPanoramaDriverNameHint => 'Nome ou referência legível';

  @override
  String get adminOpsPanoramaVehicleHint => 'Matrícula ou identificação útil';

  @override
  String get adminOpsPanoramaViewFiltersTitle => 'Vista e filtros';

  @override
  String get adminOpsPanoramaClearFiltersTooltip => 'Limpar filtros';

  @override
  String get adminOpsPanoramaDriverColumn => 'Motorista';

  @override
  String get adminOpsPanoramaVehicleColumn => 'Viatura';

  @override
  String get adminOpsPanoramaStatusColumn => 'Estado';

  @override
  String get adminOpsPanoramaLimitWarning =>
      'O resultado ultrapassa 5000 linhas. O ecrã mostra o teto local atual, mas a exportação completa está bloqueada até refinar os filtros.';

  @override
  String get commonProcessingLabel => 'A processar...';

  @override
  String durationMinutesShort(Object minutes) {
    return '$minutes min';
  }

  @override
  String get tripPackageManagementDeactivateSalesAction => 'Desativar vendas';

  @override
  String get tripPackageManagementActivateSalesAction => 'Ativar vendas';

  @override
  String get tripPackageManagementArchivedChip => 'Arquivado';

  @override
  String get tripPackageManagementSalesBlockedChip => 'Vendas bloqueadas';

  @override
  String tripPackageManagementTransportTypesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tipos de transporte',
      one: '1 tipo de transporte',
    );
    return '$_temp0';
  }

  @override
  String get tripPackageOpsQueueDescription =>
      'Acompanhar aprovação, janela operacional, aceitação do motorista e incidentes dos packages.';

  @override
  String get tripPackageOpsQueueEmpty =>
      'Não existem bookings de package na fila operacional.';

  @override
  String get tripPackageOpsRejectReasonLabel => 'Motivo da rejeição';

  @override
  String tripPackageOpsDepartureLabel(Object value) {
    return 'Saída: $value';
  }

  @override
  String tripPackageOpsPickupLabel(Object value) {
    return 'Recolha: $value';
  }

  @override
  String tripPackageOpsNextActionLabel(Object value) {
    return 'Próxima ação: $value';
  }

  @override
  String tripPackageOpsIncidentLabel(Object value) {
    return 'Incidente: $value';
  }

  @override
  String tripPackageOpsReasonLabel(Object value) {
    return 'Motivo: $value';
  }

  @override
  String get tripPackageOpsApproveAction => 'Aprovar';

  @override
  String get tripPackageOpsNoDateDefined => 'Sem data definida';

  @override
  String get tripPackageOpsQueueLoadError =>
      'Não foi possível carregar a fila operacional dos packages.';

  @override
  String get clientTripPackagePurchaseDescription =>
      'Escolha a recolha, o dia, a hora e o transporte. A escolha do transporte é sua e deve ser adequada ao grupo que pretende levar.';

  @override
  String get clientTripPackagePickupLabel => 'Recolha';

  @override
  String get clientTripPackageSelectPickupHint => 'Selecionar recolha';

  @override
  String get clientTripPackageDateLabel => 'Data';

  @override
  String get clientTripPackageSelectDateHint => 'Selecionar data';

  @override
  String get clientTripPackageTimeLabel => 'Hora';

  @override
  String get clientTripPackageSelectTimeHint => 'Selecionar hora';

  @override
  String get clientTripPackageScheduleTimezoneError =>
      'Não foi possível interpretar a data e hora escolhidas no timezone operacional.';

  @override
  String get clientTripPackagePortugalScheduleLabel => 'Horário em Portugal';

  @override
  String get clientTripPackageBasePriceLabel => 'Preço base';

  @override
  String get clientTripPackageAdjustmentLabel => 'Ajuste';

  @override
  String get clientTripPackageTotalChargeLabel => 'Total a cobrar';

  @override
  String get clientTripPackageLateCancellationWarning =>
      'Compra permitida, mas já não poderá cancelar este package pela app.';

  @override
  String get clientTripPackageAboutTransportBody =>
      'Não recolhemos número de pessoas. Escolha um transporte adequado ao grupo que pretende levar.';

  @override
  String get clientTripPackageCancellationBody =>
      'Pode cancelar até 1 hora antes do horário marcado. Dentro da última hora o cancelamento pelo cliente fica indisponível.';

  @override
  String get clientTripPackagePickupRequiredError => 'Selecione a recolha.';

  @override
  String get clientTripPackageScheduleRequiredError =>
      'Selecione uma data e hora válidas.';

  @override
  String get clientTripPackagesPurchaseDescription =>
      'Escolha um package, defina recolha, data, hora e o transporte adequado ao seu grupo.';

  @override
  String clientTripPackageTransportOptionsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opções de transporte',
      one: '1 opção de transporte',
    );
    return '$_temp0';
  }

  @override
  String clientTripPackageCommercialStatusLabel(Object status) {
    return 'Estado comercial: $status';
  }

  @override
  String get reportExportCsv => 'Exportar CSV';

  @override
  String get reportExportXlsx => 'Exportar XLSX';
}
