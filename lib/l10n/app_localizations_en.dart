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
  String get adminDriverRatingsClientUnknown => 'Client unavailable';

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
      'Operational monitoring configuration';

  @override
  String get adminStatusMissingConfigCtaOperationalMonitoring =>
      'Configure operational monitoring';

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
  String get settingsTitle => 'Settings';

  @override
  String get settingsDescription =>
      'Adjust preferences and keep the app ready for you.';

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
  String get settingsSignOutTitle => 'Terminar sessão';

  @override
  String get settingsSignOutDescription =>
      'Tem a certeza de que pretende terminar sessão?';

  @override
  String get settingsSignOutCancel => 'Cancelar';

  @override
  String get settingsSignOutAction => 'Sign out';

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
  String get chatSendMessageFailedError => 'Could not send the message.';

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
  String get settingsAction => 'Settings';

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
      'View today\'s events, with pending items';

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
  String get adminReportsSortHighestCost => 'Maior custo';

  @override
  String get adminReportsSortMostTrips => 'Mais viagens';

  @override
  String get adminReportsSortLongestDuration => 'Maior duração';

  @override
  String get adminReportsSortAlphabetical => 'Ordem alfabética';

  @override
  String get identityReferenceLabel => 'Reference';

  @override
  String get tripParticipantUnavailable => 'Indisponível';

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
  String get technicalDetailsVehicleIdLabel => 'Vehicle ID';

  @override
  String get technicalDetailsUpdatedByLabel => 'Updated by';

  @override
  String get technicalDetailsAuditEntryIdLabel => 'Audit ID';

  @override
  String get technicalDetailsAdminIdLabel => 'Admin ID';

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
  String get tripPackageManagementEditAction => 'Editar pacote';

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
  String get validationMaxLength500 => 'Introduza no máximo 500 caracteres.';

  @override
  String get validationMinLength3 => 'Introduza pelo menos 3 caracteres.';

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
      'Sessão inválida. Reautentique-se.';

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
