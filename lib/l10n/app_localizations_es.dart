// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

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
  String get clientDashboardCurrentTripStatusRequested => 'Solicitud creada';

  @override
  String get clientDashboardCurrentTripStatusDriverAssigned =>
      'Conductor asignado';

  @override
  String get clientDashboardCurrentTripStatusDriverAccepted =>
      'Conductor aceptó';

  @override
  String get clientDashboardCurrentTripStatusDriverDeclined =>
      'Conductor rechazó';

  @override
  String get clientDashboardCurrentTripStatusDriverEnRoute =>
      'Conductor en camino';

  @override
  String get clientDashboardCurrentTripStatusDriverArrived => 'Conductor llegó';

  @override
  String get clientDashboardCurrentTripStatusInTrip => 'Viaje en curso';

  @override
  String get clientDashboardCurrentTripStatusArrivedDestination =>
      'Llegaste al destino';

  @override
  String get clientDashboardCurrentTripStatusExtensionWindow =>
      'Ventana de ampliación activa';

  @override
  String get clientDashboardCurrentTripStatusCancelledByClient =>
      'Cancelado por el cliente';

  @override
  String get clientDashboardCurrentTripStatusCancelledByDriver =>
      'Cancelado por el conductor';

  @override
  String get clientDashboardCurrentTripStatusNoShow =>
      'El cliente no se presentó';

  @override
  String get clientDashboardCurrentTripStatusCompleted => 'Viaje completado';

  @override
  String get clientDashboardCurrentTripStatusChargeApplied => 'Cargo aplicado';

  @override
  String get clientDashboardCurrentTripStatusNoDriversAvailable =>
      'No hay conductores disponibles';

  @override
  String get clientTripsTitle => 'Viajes';

  @override
  String get clientTripsFiltersTitle => 'Filtros';

  @override
  String get clientTripsFilterAll => 'Todas';

  @override
  String get clientTripsFilterUpcoming => 'Próximas';

  @override
  String get clientTripsFilterCurrent => 'En curso';

  @override
  String get clientTripsFilterCompleted => 'Completadas';

  @override
  String get clientTripsFilterDateRange => 'Seleccionar fechas';

  @override
  String get clientTripsFilterClearDates => 'Limpiar';

  @override
  String get clientTripsSectionUpcoming => 'Próximas';

  @override
  String get clientTripsSectionCurrent => 'En curso';

  @override
  String get clientTripsSectionCompleted => 'Completadas';

  @override
  String get clientTripsFinalCostLabel => 'Coste final';

  @override
  String get clientTripsDateUnknown => 'Fecha no disponible';

  @override
  String get clientTripsEmptyTitle => 'Aún no hay viajes';

  @override
  String get clientTripsEmptyBody =>
      'El historial aparecerá aquí cuando existan viajes.';

  @override
  String get clientTripsPickupLabel => 'Recogida';

  @override
  String get clientTripsDestinationLabel => 'Destino';

  @override
  String get clientTripPickupTitle => 'Lugar de recogida';

  @override
  String get clientTripPickupBackToMapTooltip => 'Volver al mapa';

  @override
  String get clientTripPickupEditManuallyTooltip =>
      'Editar recogida manualmente';

  @override
  String get clientTripPickupPreparingTitle => 'Preparando la recogida';

  @override
  String get clientTripPickupPreparingMessage =>
      'Obteniendo tu ubicación actual para sugerir un punto de recogida.';

  @override
  String get clientTripPickupRetry => 'Reintentar';

  @override
  String get clientTripPickupSearchLabel => '¿Dónde es la recogida?';

  @override
  String get clientTripLocationSearchHint => 'Escribe la dirección o el lugar';

  @override
  String get clientTripPickupEmptyMessage =>
      'Introduce la recogida para empezar.';

  @override
  String get clientTripLocationPermissionDenied =>
      'Permiso de ubicación denegado.';

  @override
  String get clientTripPickupConfirmLabel => 'Confirmar recogida';

  @override
  String get clientTripPickupCurrentLocationLabel => 'Tu posición actual';

  @override
  String get clientTripDestinationTitle => 'Destino';

  @override
  String get clientTripDestinationSearchLabel => '¿Adónde vamos?';

  @override
  String get clientTripRecentDestinationsTitle => 'Sugerencias de destino';

  @override
  String get clientTripDestinationEmptyMessage =>
      'Introduce un destino para empezar.';

  @override
  String get clientTripDestinationConfirmLabel => 'Confirmar destino';

  @override
  String get clientTripTransportTitle => 'Tipo de transporte';

  @override
  String get clientTripTransportSelectionTitle => 'Elige el tipo de transporte';

  @override
  String get clientTripTransportSelectionDescription =>
      'El precio se ajustará según el tipo seleccionado.';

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
  String get adminDriverRatingsClientUnknown => 'Cliente no disponible';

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
  String get tripRequestFailureDialogTitle => 'No se pudo solicitar el viaje';

  @override
  String tripRequestFailureDialogBody(Object reason) {
    return '$reason\n\nSi necesitas ayuda, contacta con soporte.';
  }

  @override
  String tripRequestFailureDialogBodyWithPhone(Object reason, Object phone) {
    return '$reason\n\nSi necesitas ayuda, contacta con soporte en $phone.';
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
      'Configuración de monitorización operativa';

  @override
  String get adminStatusMissingConfigCtaOperationalMonitoring =>
      'Configurar monitorización operativa';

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
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsDescription =>
      'Ajusta preferencias y mantén la aplicación lista para ti.';

  @override
  String get settingsCurrencySectionTitle => 'Moneda de visualización';

  @override
  String get settingsCurrencySectionDescription =>
      'Elige en qué moneda quieres ver los valores en la app.';

  @override
  String get settingsCurrencyCve => 'Escudo caboverdiano (CVE)';

  @override
  String get settingsCurrencyEur => 'Euro (€)';

  @override
  String get settingsCurrencyUsd => 'Dólar estadounidense (USD)';

  @override
  String get settingsLanguageSectionTitle => 'Idioma';

  @override
  String get settingsLanguageSectionDescription =>
      'Elige el idioma de la aplicación. Puedes volver al idioma del dispositivo en cualquier momento.';

  @override
  String get settingsLanguageEnglish => 'Inglés';

  @override
  String get settingsLanguagePortuguesePortugal => 'Portugués (Portugal)';

  @override
  String get settingsLanguageSpanish => 'Español';

  @override
  String settingsLanguageFollowingDevice(Object language) {
    return 'Siguiendo el idioma del dispositivo: $language.';
  }

  @override
  String settingsLanguageManualOverride(Object language) {
    return 'Idioma seleccionado manualmente: $language.';
  }

  @override
  String get settingsLanguageResetToDeviceAction =>
      'Restablecer al idioma del dispositivo';

  @override
  String get settingsLanguageResetToDeviceDone =>
      'Idioma restablecido al del dispositivo.';

  @override
  String get settingsAccountSection => 'Cuenta';

  @override
  String get settingsSignOutTitle => 'Cerrar sesión';

  @override
  String get settingsSignOutDescription => '¿Seguro que quieres cerrar sesión?';

  @override
  String get settingsSignOutCancel => 'Cancelar';

  @override
  String get settingsSignOutAction => 'Cerrar sesión';

  @override
  String get settingsSignOutLoading => 'Cerrando sesión...';

  @override
  String get settingsSignOutError =>
      'No se pudo cerrar sesión. Inténtalo de nuevo.';

  @override
  String get settingsDeveloperSection => 'Herramientas de desarrollo';

  @override
  String get settingsDriverLocationSimulationTitle =>
      'Simulación de ubicación (demo)';

  @override
  String get settingsDriverLocationSimulationDescription =>
      'Solo disponible en compilaciones de desarrollo. En el dispositivo del conductor, publica movimiento simulado hacia la recogida en el viaje activo, sin marcar llegada automáticamente.';

  @override
  String get settingsDriverLocationSimulationSwitchLabel =>
      'Simular movimiento del conductor';

  @override
  String get settingsResetOnboarding => 'Restablecer onboarding';

  @override
  String get settingsResetDone => 'Onboarding restablecido.';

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
  String get chatSendMessageFailedError => 'No se pudo enviar el mensaje.';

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
  String get settingsAction => 'Configuración';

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
  String get driverTripsStatusRequested => 'Solicitud recibida';

  @override
  String get driverTripsStatusAssigned => 'Asignada';

  @override
  String get driverTripsStatusAccepted => 'Aceptada';

  @override
  String get driverTripsStatusDeclined => 'Rechazada';

  @override
  String get driverTripsStatusEnRoute => 'En camino';

  @override
  String get driverTripsStatusArrived => 'Llegada al punto';

  @override
  String get driverTripsStatusInTrip => 'En viaje';

  @override
  String get driverTripsStatusArrivedDestination => 'Llegada al destino';

  @override
  String get driverTripsStatusExtensionWindow => 'Ventana de ampliación';

  @override
  String get driverTripsStatusCancelledByClient => 'Cancelada por el cliente';

  @override
  String get driverTripsStatusCancelledByDriver => 'Cancelada por el conductor';

  @override
  String get driverTripsStatusNoShow => 'El cliente no se presentó';

  @override
  String get driverTripsStatusCompleted => 'Completada';

  @override
  String get driverTripsStatusChargeApplied => 'Cobro aplicado';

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
      'Ver eventos del día, con pendientes';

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
  String get placeSelectionRecentFilter => 'Recientes';

  @override
  String get placeSelectionFavoritesFilter => 'Favoritos';

  @override
  String get placeSelectionFavoritesEmptyMessage =>
      'Aún no hay favoritos. Usa la estrella para guardar destinos.';

  @override
  String get placeSelectionFavoriteAddAction => 'Añadir a favoritos';

  @override
  String get placeSelectionFavoriteRemoveAction => 'Quitar de favoritos';

  @override
  String get listFiltersMoreAction => 'Más filtros';

  @override
  String get listFiltersClearAction => 'Limpiar';

  @override
  String get listFiltersResetAction => 'Restablecer filtros';

  @override
  String get listFiltersAdjustAction => 'Ajustar filtros avanzados';

  @override
  String get listFiltersApplyAction => 'Aplicar';

  @override
  String get listFiltersSortNewest => 'Más recientes';

  @override
  String get listFiltersSortOldest => 'Más antiguas';

  @override
  String get listFiltersSortNearest => 'Más próximas';

  @override
  String get listFiltersSortAlphabetical => 'A-Z';

  @override
  String get listFiltersSortReverseAlphabetical => 'Z-A';

  @override
  String get listFiltersSortHighestBalance => 'Mayor saldo';

  @override
  String get listFiltersSortLowestBalance => 'Menor saldo';

  @override
  String get listFiltersDateRange => 'Rango de fechas';

  @override
  String get listFiltersNoResultsTitle => 'Sin resultados';

  @override
  String get listFiltersNoResultsDescription =>
      'Ajusta los filtros para encontrar resultados.';

  @override
  String get listFiltersNoAdvancedFilters =>
      'No hay filtros avanzados activos.';

  @override
  String get listFiltersLoadMoreAction => 'Cargar más';

  @override
  String get listFiltersSearchClientTripsHint =>
      'Buscar por viaje, destino o conductor';

  @override
  String get listFiltersSearchDriverTripsHint =>
      'Buscar por viaje, cliente o ruta';

  @override
  String get listFiltersSearchManagerTripsHint =>
      'Buscar por viaje, cliente, conductor o ruta';

  @override
  String get listFiltersSearchReservationsHint =>
      'Buscar por reserva, destino o serie';

  @override
  String get listFiltersSearchAdminUsersHint =>
      'Buscar por nombre, correo, teléfono o ID';

  @override
  String get listFiltersSearchAdminFleetHint =>
      'Buscar por matrícula, modelo o conductor';

  @override
  String get listFiltersSearchAdminBalancesHint =>
      'Buscar por cliente, teléfono, correo o ID';

  @override
  String get listFiltersScopeAll => 'Todas';

  @override
  String get listFiltersScopeUpcoming => 'Próximas';

  @override
  String get listFiltersScopePast => 'Pasadas';

  @override
  String get listFiltersClearDateRangeAction => 'Limpiar rango';

  @override
  String get listFiltersStatusLabel => 'Estado';

  @override
  String get listFiltersAssignmentLabel => 'Asignación';

  @override
  String get listFiltersAssignmentAssigned => 'Con asignación';

  @override
  String get listFiltersAssignmentUnassigned => 'Sin asignación';

  @override
  String get listFiltersDebtNegative => 'Saldo negativo';

  @override
  String get listFiltersDebtOverLimit => 'En el límite';

  @override
  String get listFiltersWeekdayLabel => 'Día de la semana';

  @override
  String get adminReportsSortHighestCost => 'Maior custo';

  @override
  String get adminReportsSortMostTrips => 'Mais viagens';

  @override
  String get adminReportsSortLongestDuration => 'Maior duração';

  @override
  String get adminReportsSortAlphabetical => 'Ordem alfabética';

  @override
  String get identityReferenceLabel => 'Referencia';

  @override
  String get tripParticipantUnavailable => 'Indisponível';

  @override
  String get tripParticipantsSectionTitle => 'Participantes';

  @override
  String get tripParticipantClientLabel => 'Cliente';

  @override
  String get tripParticipantDriverLabel => 'Conductor';

  @override
  String get tripParticipantVehicleLabel => 'Vehículo';

  @override
  String get technicalDetailsTitle => 'Detalles técnicos';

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
  String get technicalDetailsUpdatedByLabel => 'Actualizado por';

  @override
  String get technicalDetailsAuditEntryIdLabel => 'Audit ID';

  @override
  String get technicalDetailsAdminIdLabel => 'Admin ID';

  @override
  String get technicalDetailsAuditSubjectRawLabel => 'Subject bruto';

  @override
  String get managerTripDetailTitle => 'Detalle operativo';

  @override
  String get managerTripTitleFallback => 'Viaje';

  @override
  String get managerTripStatusUpdatedAtLabel => 'Estado actualizado';

  @override
  String get managerSupportStatusFieldLabel => 'Estado de soporte';

  @override
  String get managerSupportStatusFieldRequired =>
      'Selecciona un estado de soporte.';

  @override
  String get managerSupportStatusOpen => 'Abierto';

  @override
  String get managerSupportStatusInAnalysis => 'En análisis';

  @override
  String get managerSupportStatusWaitingClient => 'Esperando al cliente';

  @override
  String get managerSupportStatusResolved => 'Resuelto';

  @override
  String get managerSupportStatusEscalated => 'Escalado';

  @override
  String get managerSupportStatusNotDefined => 'No definido';

  @override
  String managerSupportStatusLegacy(Object rawValue) {
    return 'Legado: $rawValue';
  }

  @override
  String managerSupportStatusLegacyNeedsSelection(Object rawValue) {
    return 'El valor legado \"$rawValue\" está fuera de la política. Selecciona un estado válido para guardar.';
  }

  @override
  String get managerSupportCancelNotAvailableInCurrentState =>
      'La cancelación no está disponible en el estado actual.';

  @override
  String get adminAuditSubjectTripLabel => 'Viaje';

  @override
  String get adminAuditSubjectClientLabel => 'Cliente';

  @override
  String get adminAuditSubjectTariffLabel => 'Tarifa';

  @override
  String get settingsChangePasswordAction => 'Cambiar contraseña';

  @override
  String get changePasswordSubtitle =>
      'Confirma tu contraseña actual y define una nueva contraseña segura.';

  @override
  String get changePasswordCurrentPasswordLabel => 'Contraseña actual';

  @override
  String get changePasswordNewPasswordLabel => 'Nueva contraseña';

  @override
  String get changePasswordConfirmPasswordLabel => 'Confirmar nueva contraseña';

  @override
  String get changePasswordSubmitAction => 'Guardar nueva contraseña';

  @override
  String get changePasswordLoading => 'Guardando…';

  @override
  String get changePasswordSuccessMessage =>
      'Contraseña actualizada con éxito.';

  @override
  String get changePasswordMissingFieldsError =>
      'Completa todos los campos obligatorios.';

  @override
  String changePasswordMinLengthError(int minLength) {
    return 'La nueva contraseña debe tener al menos $minLength caracteres.';
  }

  @override
  String get changePasswordMismatchError =>
      'La confirmación de la contraseña no coincide.';

  @override
  String get changePasswordWrongCurrentPasswordError =>
      'La contraseña actual es incorrecta.';

  @override
  String get changePasswordWeakPasswordError =>
      'La nueva contraseña no cumple la política de seguridad.';

  @override
  String get changePasswordRequiresRecentLoginError =>
      'Para continuar, confirma de nuevo la contraseña actual.';

  @override
  String get changePasswordProviderUnsupportedError =>
      'Esta cuenta no permite cambiar contraseña en este flujo.';

  @override
  String get changePasswordGenericError =>
      'No fue posible cambiar la contraseña. Inténtalo de nuevo.';

  @override
  String get forgotPasswordConfirmTitle => 'Confirmar solicitud de ayuda';

  @override
  String get forgotPasswordConfirmMessage =>
      '¿Estás seguro? Vamos a notificar al equipo operativo.';

  @override
  String get forgotPasswordConfirmAction => 'Pedir ayuda';

  @override
  String get forgotPasswordSubmitHelp => 'Pedir ayuda';

  @override
  String get forgotPasswordLoadingHelp => 'Enviando solicitud…';

  @override
  String get forgotPasswordRequestSentSupportNoticeWithoutPhone =>
      'Solicitud enviada. Dirígete al mostrador para recuperar el acceso.';

  @override
  String forgotPasswordRequestSentSupportNoticeWithPhone(Object supportPhone) {
    return 'Solicitud enviada. Dirígete al mostrador o contacta con el número $supportPhone.';
  }

  @override
  String get adminSupportRequestsTitle => 'Tickets de soporte';

  @override
  String get adminSupportRequestsDescription =>
      'Acompañar solicitudes de soporte abiertas por los usuarios.';

  @override
  String get adminSupportSettingsTitle => 'Contacto de soporte';

  @override
  String get adminSupportSettingsDescription =>
      'Define el número oficial usado en el flujo de recuperación de contraseña.';

  @override
  String get adminSupportSettingsHeadline =>
      'Configuración del contacto de soporte';

  @override
  String get adminSupportSettingsLoadError =>
      'No fue posible cargar la configuración de soporte.';

  @override
  String get adminSupportSettingsPhoneLabel => 'Número de soporte';

  @override
  String get adminSupportSettingsPhoneRequiredError =>
      'Introduce el número de soporte.';

  @override
  String get adminSupportSettingsPhoneInvalidError =>
      'Introduce un número de teléfono válido.';

  @override
  String get adminSupportSettingsSaveAction => 'Guardar número';

  @override
  String get adminSupportSettingsSaving => 'Guardando…';

  @override
  String get adminSupportSettingsSaveSuccess =>
      'Número de soporte actualizado con éxito.';

  @override
  String get adminSupportSettingsSaveError =>
      'No fue posible guardar el número de soporte.';

  @override
  String get adminSupportSettingsMissingAdminError =>
      'No fue posible identificar al usuario autenticado para guardar la configuración.';

  @override
  String get adminSupportSettingsLastUpdatedUnknown =>
      'Última actualización no disponible.';

  @override
  String adminSupportSettingsLastUpdated(Object updatedAt, Object updatedBy) {
    return 'Última actualización: $updatedAt por $updatedBy.';
  }

  @override
  String get supportRequestsTitle => 'Tickets de soporte';

  @override
  String get supportRequestsEmptyState =>
      'No hay tickets de soporte pendientes.';

  @override
  String get supportRequestsLoadError =>
      'No fue posible cargar los tickets de soporte.';

  @override
  String get supportRequestsResolveAction => 'Marcar como resuelto';

  @override
  String get supportRequestsResolving => 'Resolviendo…';

  @override
  String get supportRequestsResolveSuccess =>
      'Solicitud marcada como resuelta.';

  @override
  String get supportRequestsResolveError =>
      'No fue posible resolver la solicitud.';

  @override
  String get supportRequestsStatusOpen => 'Abierto';

  @override
  String get supportRequestsStatusResolved => 'Resuelto';

  @override
  String get supportRequestsStatusUnknown => 'Estado desconocido';

  @override
  String get supportRequestsUnknownUser => 'Usuario sin identificación';

  @override
  String get supportRequestsUnknownRole => 'Rol desconocido';

  @override
  String get supportRequestsUnknownDate => 'Fecha no disponible';

  @override
  String supportRequestsReference(Object value) {
    return 'Referencia $value';
  }

  @override
  String supportRequestsCardSubtitle(Object role, Object requestedAt) {
    return '$role · solicitado en $requestedAt';
  }

  @override
  String get adminUsersPasswordHelpOpenLabel => 'Solicitud de contraseña';

  @override
  String get adminUsersPasswordHelpResolvedLabel => 'Solicitud resuelta';

  @override
  String get adminStatusMissingConfigSupportPhone =>
      'Número de soporte no configurado';

  @override
  String get adminStatusMissingConfigCtaSupportPhone =>
      'Configurar contacto de soporte';

  @override
  String get managerNoPermissionTitle => 'Sin acceso al módulo';

  @override
  String get managerNoPermissionDescription =>
      'No tienes permisos para acceder a esta área. Actualiza los permisos o contacta con un administrador.';

  @override
  String get managerPermissionsRefreshAction => 'Actualizar permisos';

  @override
  String get managerPermissionsUnconfiguredDescription =>
      'Los permisos de este manager todavía no se han configurado. Pide a un administrador que aplique un preset y vuelve a actualizar.';

  @override
  String get adminManagerPermissionsTitle => 'Permisos de managers';

  @override
  String get adminManagerPermissionsDescription =>
      'Define por manager los módulos y acciones operativas permitidas.';

  @override
  String get adminManagerPermissionsHeadline =>
      'Configuración operativa de permisos';

  @override
  String get adminManagerPermissionsEmpty =>
      'No hay managers disponibles para configurar.';

  @override
  String get adminManagerPermissionsLoadError =>
      'No fue posible cargar managers para configurar permisos.';

  @override
  String get adminManagerPermissionsNeverUpdated => 'Nunca actualizado';

  @override
  String get adminManagerPermissionsUnknownActor => 'actor desconocido';

  @override
  String adminManagerPermissionsUpdatedBy(Object updatedAt, Object updatedBy) {
    return 'Actualizado en $updatedAt por $updatedBy';
  }

  @override
  String get adminManagerPermissionsPresetReadOnly =>
      'Aplicar preset de lectura';

  @override
  String get adminManagerPermissionsPresetOperational =>
      'Aplicar preset operativo';

  @override
  String get adminManagerPermissionsSaveAction => 'Guardar permisos';

  @override
  String get adminManagerPermissionsSaveSuccess =>
      'Permisos del manager actualizados con éxito.';

  @override
  String get adminManagerPermissionsSaveError =>
      'No fue posible guardar los permisos del manager.';

  @override
  String get adminManagerPermissionsBulkApplied =>
      'Preset operativo aplicado a managers no configurados.';

  @override
  String get adminManagerPermissionsConfigured => 'Configurado';

  @override
  String get adminManagerPermissionsUnconfigured => 'Sin configurar';

  @override
  String adminManagerPermissionsUnconfiguredCount(Object count) {
    return '$count manager(s) sin configuración de permisos.';
  }

  @override
  String get adminManagerPermissionsApplyOperationalToPending =>
      'Aplicar preset operativo a no configurados';

  @override
  String get managerPermissionViewTrips => 'Ver viajes';

  @override
  String get managerPermissionViewReports => 'Ver informes';

  @override
  String get managerPermissionViewAudit => 'Ver auditoría';

  @override
  String get managerPermissionViewDrivers => 'Ver conductores';

  @override
  String get managerPermissionViewClients => 'Ver clientes';

  @override
  String get managerPermissionViewSupportRequests =>
      'Ver solicitudes de soporte';

  @override
  String get managerPermissionCancelTripBySupport =>
      'Cancelar viaje por soporte';

  @override
  String get managerPermissionUpdateTripSupport =>
      'Actualizar soporte del viaje';

  @override
  String get managerPermissionResolvePasswordHelpRequest =>
      'Resolver solicitudes de contraseña';

  @override
  String get managerPermissionManageEvents => 'Gestionar eventos';

  @override
  String get managerPermissionAssignVehicleToDriver => 'Asignar vehículo';

  @override
  String get managerPermissionEditDriverStatus => 'Editar estado del conductor';

  @override
  String get retryAction => 'Reintentar';

  @override
  String get clientTripsLoadingTitle => 'Cargando historial';

  @override
  String get clientTripsLoadingMessage =>
      'Preparando tus viajes más recientes.';

  @override
  String get clientTripsEmptyAction => 'Pedir viaje';

  @override
  String get clientTripsLoadingMoreMessage => 'Cargando más viajes...';

  @override
  String get clientTripsMissingClientError =>
      'No se ha podido resolver el cliente autenticado.';

  @override
  String get clientTripsLoadError => 'No se han podido cargar los viajes.';

  @override
  String get commonEditAction => 'Editar';

  @override
  String get commonCancelAction => 'Cancelar';

  @override
  String get reservationStatusScheduled => 'Programada';

  @override
  String get reservationStatusPending => 'Pendiente';

  @override
  String get reservationStatusConfirmed => 'Confirmada';

  @override
  String get reservationStatusCancelled => 'Cancelada';

  @override
  String get reservationStatusFailed => 'Fallida';

  @override
  String get reservationStatusCompleted => 'Completada';

  @override
  String get weekdayMondayShort => 'Lun';

  @override
  String get weekdayTuesdayShort => 'Mar';

  @override
  String get weekdayWednesdayShort => 'Mié';

  @override
  String get weekdayThursdayShort => 'Jue';

  @override
  String get weekdayFridayShort => 'Vie';

  @override
  String get weekdaySaturdayShort => 'Sáb';

  @override
  String get weekdaySundayShort => 'Dom';

  @override
  String get weekdayMondayLong => 'Lunes';

  @override
  String get weekdayTuesdayLong => 'Martes';

  @override
  String get weekdayWednesdayLong => 'Miércoles';

  @override
  String get weekdayThursdayLong => 'Jueves';

  @override
  String get weekdayFridayLong => 'Viernes';

  @override
  String get weekdaySaturdayLong => 'Sábado';

  @override
  String get weekdaySundayLong => 'Domingo';

  @override
  String get placeSelectionLoadingDetails => 'Obteniendo detalles del lugar...';

  @override
  String get placeSelectionPickupPermissionRationale =>
      'Necesitamos tu ubicación para sugerir la recogida. Escribe la dirección manualmente.';

  @override
  String get placeSelectionCurrentLocationError =>
      'No se ha podido obtener la ubicación actual.';

  @override
  String get placeSelectionPickupSuggestionsError =>
      'No se han podido obtener sugerencias de recogida.';

  @override
  String get placeSelectionPickupSelectedPlaceError =>
      'No se ha podido obtener la recogida seleccionada.';

  @override
  String get placeSelectionPickupMapUpdateError =>
      'No se ha podido actualizar la recogida en el mapa.';

  @override
  String get placeSelectionDestinationSuggestionsError =>
      'No se han podido obtener sugerencias de destino.';

  @override
  String get placeSelectionDestinationSelectedPlaceError =>
      'No se ha podido obtener el destino seleccionado.';

  @override
  String get placeSelectionDestinationMapUpdateError =>
      'No se ha podido actualizar el destino en el mapa.';

  @override
  String get transportTypeLoadFailed =>
      'No se han podido cargar los tipos de transporte.';

  @override
  String get transportTypeStandardDescription =>
      'Viajes cómodos del día a día.';

  @override
  String get transportTypeXlVanDescription =>
      'Más espacio para grupos o equipaje.';

  @override
  String get transportTypePremiumDescription =>
      'Más comodidad y prioridad de servicio.';

  @override
  String transportTypeFallbackDescription(Object typeName) {
    return '$typeName disponible para este viaje.';
  }

  @override
  String get transportTypeEmptyTitle => 'Aún no hay tipos disponibles.';

  @override
  String get transportTypeEmptyDescription =>
      'Seguiremos con la opción estándar.';

  @override
  String transportTypeFallbackContinueWith(Object typeName) {
    return 'Seguiremos con $typeName.';
  }

  @override
  String get operationalReservationsTitle => 'Reservas operativas';

  @override
  String get operationalReservationsDescription =>
      'Programa viajes futuros para clientes y asigna un conductor.';

  @override
  String get operationalReservationsCreateAction => 'Nueva reserva';

  @override
  String get operationalReservationsEmptyTitle =>
      'No hay reservas operativas futuras.';

  @override
  String get operationalReservationsEmptyDescription =>
      'Las reservas programadas por el equipo interno aparecerán aquí.';

  @override
  String get operationalReservationsLoadError =>
      'No se han podido cargar las reservas operativas.';

  @override
  String get operationalReservationsCancelDialogTitle => '¿Cancelar reserva?';

  @override
  String get operationalReservationsCancelDialogDescription =>
      'La reserva se cancelará y dejará de poder activar un viaje.';

  @override
  String get operationalReservationsCancelAction => 'Cancelar reserva';

  @override
  String get operationalReservationsCancelled => 'Reserva cancelada.';

  @override
  String get operationalReservationsCancelError =>
      'No se ha podido cancelar la reserva.';

  @override
  String get operationalReservationsEditAction => 'Editar';

  @override
  String get operationalReservationsFormCreateTitle =>
      'Nueva reserva operativa';

  @override
  String get operationalReservationsFormEditTitle => 'Editar reserva operativa';

  @override
  String get operationalReservationsClientLabel => 'Cliente';

  @override
  String get operationalReservationsDriverLabel => 'Conductor';

  @override
  String get operationalReservationsScheduledAtLabel => 'Fecha y hora';

  @override
  String get operationalReservationsPickupLabel => 'Recogida';

  @override
  String get operationalReservationsDestinationLabel => 'Destino';

  @override
  String get operationalReservationsTransportTypeLabel => 'Tipo de transporte';

  @override
  String get operationalReservationsRequiredFieldError =>
      'Completa todos los campos obligatorios.';

  @override
  String get operationalReservationsAssignmentUnavailable =>
      'El conductor seleccionado no está disponible para este horario.';

  @override
  String get operationalReservationsSaveError =>
      'No se ha podido guardar la reserva.';

  @override
  String get operationalReservationsPickPlace => 'Seleccionar lugar';

  @override
  String get managerHomeTitle => 'Operaciones';

  @override
  String get managerHomeHeadline => 'Centro operativo';

  @override
  String get managerHomeDescription =>
      'Acceso rápido al soporte de viajes y a la gestión operativa de conductores.';

  @override
  String get managerHomeModulesTitle => 'Módulos';

  @override
  String get managerHomeModuleChatsTitle => 'Chats de viaje';

  @override
  String get managerHomeModuleChatsDescription =>
      'Bandeja operativa para chats de viajes.';

  @override
  String get managerHomeModuleTripsTitle => 'Viajes operativos';

  @override
  String get managerHomeModuleTripsDescription =>
      'Sigue los viajes y ejecuta acciones de soporte.';

  @override
  String get managerHomeModuleSupportRequestsTitle => 'Tickets de soporte';

  @override
  String get managerHomeModuleSupportRequestsDescription =>
      'Resuelve solicitudes operativas de recuperación de acceso.';

  @override
  String get managerHomeModuleDriversTitle => 'Conductores';

  @override
  String get managerHomeModuleDriversDescription =>
      'Gestiona el estado operativo y las asignaciones de vehículos.';

  @override
  String get managerDriversListTitle => 'Lista de conductores';

  @override
  String get managerDriversEmptyTitle => 'No hay conductores para mostrar.';

  @override
  String get managerDriversEmptyDescription =>
      'Cuando existan conductores configurados, aparecerán aquí para la gestión operativa.';

  @override
  String get managerHomeModuleReportsTitle => 'Informes';

  @override
  String get managerHomeModuleReportsDescription =>
      'Consulta indicadores operativos con filtros.';

  @override
  String get managerHomeModuleAuditTitle => 'Auditoría';

  @override
  String get managerHomeModuleAuditDescription =>
      'Consulta acciones administrativas auditables.';

  @override
  String get managerHomeModuleEventsTitle => 'Eventos';

  @override
  String get managerHomeModuleEventsDescription =>
      'Gestiona alertas y eventos operativos.';

  @override
  String get managerHomeModuleLockedNote => 'Bloqueado por el administrador';

  @override
  String get managerHomeLockedModuleDialogTitle => 'Acceso bloqueado';

  @override
  String get managerHomeLockedModuleDialogMessage =>
      'Bloqueado por el administrador. Contacta con el administrador para desbloquear este módulo.';

  @override
  String get managerHomePermissionsPendingTitle => 'Permisos por configurar';

  @override
  String get managerHomeNoModulesTitle => 'Sin acceso a módulos';

  @override
  String get managerHomeNoModulesDescription =>
      'Todos los módulos operativos están bloqueados por el administrador.';

  @override
  String get managerTripsTitle => 'Viajes operativos';

  @override
  String get managerTripsFilterOpen => 'En curso';

  @override
  String get managerTripsFilterFinalized => 'Finalizados';

  @override
  String get managerTripsFilterCancelled => 'Cancelados';

  @override
  String get managerTripsEmptyState => 'No hay viajes operativos para mostrar.';

  @override
  String get managerTripsLoadError =>
      'No se han podido cargar los viajes operativos.';

  @override
  String get managerTripSupportStatusLabel => 'Estado de soporte';

  @override
  String get managerTripNoteLabel => 'Nota';

  @override
  String get managerTripReasonLabel => 'Motivo';

  @override
  String get managerTripTechnicalCodeLabel => 'Código técnico';

  @override
  String get managerTripUnfulfilledReasonUnavailable => 'No disponible.';

  @override
  String managerTripUnfulfilledNoLocationsWithinKm(Object km) {
    return 'Sin ubicaciones de conductores en un radio de $km km.';
  }

  @override
  String managerTripUnfulfilledNoAvailableNearPickupWithinKm(Object km) {
    return 'Sin conductores disponibles cerca de la recogida en un radio de $km km.';
  }

  @override
  String get managerTripUnfulfilledPickupMissing =>
      'Punto de recogida inválido o ausente.';

  @override
  String get managerTripUnfulfilledDestinationMissing =>
      'Destino inválido o ausente.';

  @override
  String get managerTripUnfulfilledNoAvailableDriversStatus =>
      'No hay conductores disponibles en este momento.';

  @override
  String get managerTripUnfulfilledNoVehicleAssignmentForNearbyDrivers =>
      'Los conductores cercanos no tienen vehículo asignado.';

  @override
  String get managerTripUnfulfilledNearbyDriversBusy =>
      'Los conductores cercanos están ocupados.';

  @override
  String get managerTripUnfulfilledNearbyDriversReservationConflict =>
      'Los conductores cercanos tienen conflicto con reservas.';

  @override
  String get managerTripUnfulfilledNearbyDriversReservedInBatch =>
      'Los conductores cercanos quedaron reservados en otra asignación.';

  @override
  String get managerTripUnfulfilledNoAssignableCandidate =>
      'No se ha podido asignar un conductor y vehículo elegibles.';

  @override
  String get managerTripUnfulfilledNoEligibleCandidates =>
      'No se han encontrado candidatos elegibles para la asignación.';

  @override
  String get managerTripUnfulfilledDriverTimeout =>
      'El conductor asignado no aceptó dentro del tiempo límite.';

  @override
  String get managerTripUnfulfilledReasonUnknown =>
      'Sin conductor disponible (motivo operativo no mapeado).';

  @override
  String get driverBackgroundTrackingDisclosureTitle =>
      'Permitir ubicación en segundo plano';

  @override
  String get driverBackgroundTrackingDisclosureMessage =>
      'Durante un viaje activo, necesitamos tu ubicación en segundo plano para mantener actualizados al cliente y a la operación incluso con la app minimizada. Fuera de un viaje activo, la app no usa ubicación en segundo plano.';

  @override
  String get driverBackgroundTrackingDisclosureContinue => 'Continuar';

  @override
  String get driverBackgroundTrackingDisclosureDismiss => 'Ahora no';

  @override
  String get driverBackgroundTrackingDisabledTitle =>
      'Ubicación en segundo plano desactivada';

  @override
  String get driverBackgroundTrackingDisabledMessage =>
      'Con el permiso actual, el viaje solo se actualiza mientras la app está abierta. Permite “Siempre” en Ajustes para seguir compartiendo ubicación en segundo plano durante el viaje.';

  @override
  String get driverBackgroundTrackingPermissionMissingTitle =>
      'Ubicación del conductor desactivada';

  @override
  String get driverBackgroundTrackingPermissionMissingMessage =>
      'Permite el acceso a la ubicación para actualizar el viaje actual. Después activa la opción “Siempre” para seguir compartiendo ubicación en segundo plano con la app minimizada.';

  @override
  String get driverBackgroundTrackingPermissionAction => 'Permitir ubicación';

  @override
  String get driverBackgroundTrackingOpenSettingsAction => 'Abrir ajustes';

  @override
  String get saveActionLabel => 'Guardar';

  @override
  String get saveSuccessLabel => 'Cambios guardados.';

  @override
  String get saveErrorLabel => 'No se han podido guardar los cambios.';

  @override
  String get retryActionLabel => 'Reintentar';

  @override
  String get tripPackageManagementTitle => 'Paquetes de viaje';

  @override
  String get tripPackageManagementDescription =>
      'Crea y mantiene paquetes prepago con destino fijo, precio fijo y reserva operativa inmediata.';

  @override
  String get tripPackageManagementHeadline => 'Catálogo de paquetes';

  @override
  String get tripPackageManagementCreateAction => 'Crear paquete';

  @override
  String get tripPackageManagementEditAction => 'Editar pacote';

  @override
  String get tripPackageManagementPhotoAction => 'Elegir foto';

  @override
  String get tripPackageManagementNameLabel => 'Nombre del paquete';

  @override
  String get tripPackageManagementNameError =>
      'Introduce un nombre con al menos 3 caracteres.';

  @override
  String get tripPackageManagementDescriptionLabel => 'Descripción';

  @override
  String get tripPackageManagementDescriptionError =>
      'Introduce una descripción con al menos 10 caracteres.';

  @override
  String get tripPackageManagementOneWayPriceLabel => 'Precio solo ida';

  @override
  String get tripPackageManagementRoundTripPriceLabel => 'Precio ida y vuelta';

  @override
  String get tripPackageManagementPriceError => 'Introduce un precio válido.';

  @override
  String get tripPackageManagementRoundTripPriceError =>
      'El precio de ida y vuelta debe ser superior al precio solo ida.';

  @override
  String get tripPackageManagementTransportTypeLabel => 'Tipo de transporte';

  @override
  String get tripPackageManagementTransportTypeError =>
      'Selecciona un tipo de transporte.';

  @override
  String get tripPackageManagementDestinationLabel => 'Destino fijo';

  @override
  String get tripPackageManagementDestinationPlaceholder =>
      'Elige el destino del paquete';

  @override
  String get tripPackageManagementDestinationAction => 'Elegir destino';

  @override
  String get tripPackageManagementCheckoutCopyLabel => 'Texto del checkout';

  @override
  String get tripPackageManagementCheckoutCopyError =>
      'Introduce el texto mostrado en el checkout.';

  @override
  String get tripPackageManagementActiveLabel => 'Paquete activo';

  @override
  String get tripPackageManagementPhotoPlaceholder =>
      'Añade una foto para presentar el paquete.';

  @override
  String get tripPackageManagementEmpty =>
      'Todavía no hay paquetes configurados.';

  @override
  String get tripPackageManagementDeactivateAction => 'Desactivar';

  @override
  String get tripPackageManagementActivateAction => 'Activar';

  @override
  String get tripPackageManagementActiveChip => 'Activo';

  @override
  String get tripPackageManagementInactiveChip => 'Inactivo';

  @override
  String get tripPackageManagementLoadError =>
      'No se han podido cargar los paquetes.';

  @override
  String get tripPackageManagementTransportTypeLoadError =>
      'No se han podido cargar los tipos de transporte.';

  @override
  String get managerHomeModuleTripPackagesTitle => 'Paquetes';

  @override
  String get managerHomeModuleTripPackagesDescription =>
      'Gestiona catálogo, precios y estado operativo de los paquetes.';

  @override
  String get managerPermissionManageTripPackages =>
      'Gestionar paquetes de viaje';

  @override
  String get clientDashboardTripPackagesTitle => 'Paquetes';

  @override
  String get tripPackageLocationPickerEmpty =>
      'Busca una dirección para elegir la ubicación.';

  @override
  String get tripPackageLocationPickerError =>
      'No se han podido cargar las ubicaciones.';

  @override
  String get clientTripPackagesTitle => 'Paquetes de viaje';

  @override
  String get clientTripPackagesHeadline => 'Elige un paquete prepago.';

  @override
  String get clientTripPackagesDescription =>
      'Reserva ahora la ida o ida y vuelta con precio fijo y destino definido.';

  @override
  String get clientTripPackagesCatalogTitle => 'Catálogo disponible';

  @override
  String get clientTripPackagesEmpty =>
      'No hay paquetes activos en este momento.';

  @override
  String get clientTripPackagesBookingsTitle => 'Mis reservas de paquete';

  @override
  String get clientTripPackagesBookingsEmpty =>
      'Todavía no tienes ninguna reserva de paquete.';

  @override
  String get clientTripPackagesLoadError =>
      'No se han podido cargar los paquetes.';

  @override
  String get tripPackageBookingStatusConfirmed => 'Confirmado';

  @override
  String get tripPackageBookingStatusPartiallyUsed => 'Parcialmente usado';

  @override
  String get tripPackageBookingStatusPartiallyCancelled => 'Vuelta cancelada';

  @override
  String get tripPackageBookingStatusCompleted => 'Completado';

  @override
  String get tripPackageBookingStatusCancelled => 'Cancelado';

  @override
  String get tripPackageBookingStatusOpsException => 'Pendiente de operaciones';

  @override
  String get tripPackageBookingModeOneWay => 'Solo ida';

  @override
  String get tripPackageBookingModeRoundTrip => 'Ida y vuelta';

  @override
  String get clientTripPackageBookingSectionTitle => 'Detalles de la reserva';

  @override
  String get clientTripPackagePickupLocationLabel => 'Lugar de recogida';

  @override
  String get clientTripPackagePickupLocationPlaceholder =>
      'Elige el lugar de recogida';

  @override
  String get clientTripPackageOutboundTimeLabel => 'Hora de ida';

  @override
  String get clientTripPackageReturnTimeLabel => 'Hora de vuelta';

  @override
  String get clientTripPackageTimePlaceholder => 'Elige fecha y hora';

  @override
  String get clientTripPackageSelectedPriceLabel => 'Precio seleccionado';

  @override
  String get clientTripPackageConfirmAction => 'Confirmar paquete';

  @override
  String get clientTripPackageValidationError =>
      'Completa la recogida y los horarios obligatorios.';

  @override
  String get clientTripPackageConfirmError =>
      'No se ha podido confirmar el paquete.';

  @override
  String get clientTripPackageBookingDetailTitle => 'Detalle del paquete';

  @override
  String get clientTripPackageRefundedLabel => 'Importe reembolsado';

  @override
  String get clientTripPackageCancelBookingAction => 'Cancelar paquete';

  @override
  String get clientTripPackageCancelReturnAction => 'Cancelar vuelta';

  @override
  String get tripPackageLegStatusReserved => 'Reservado';

  @override
  String get tripPackageLegStatusActivating => 'Activando';

  @override
  String get tripPackageLegStatusTripCreated => 'Viaje creado';

  @override
  String get tripPackageLegStatusCancelled => 'Cancelado';

  @override
  String get tripPackageLegStatusCompleted => 'Completado';

  @override
  String get tripPackageLegStatusOpsException => 'Excepción operativa';

  @override
  String get clientTripPackageViewTripAction => 'Ver viaje';

  @override
  String get clientTripPackageIncludedBanner =>
      'Incluido en un paquete prepago. Este viaje no genera un nuevo cargo.';

  @override
  String get operationalIncidentsTitle => 'Incidentes operativos';

  @override
  String get operationalIncidentsDescription =>
      'Revise desvíos, movimiento posservicio y uso operativo no autorizado del vehículo.';

  @override
  String get operationalMonitoringSettingsTitle =>
      'Configuración de monitorización operativa';

  @override
  String get operationalMonitoringSettingsDescription =>
      'Ajusta radios, tolerancias y umbrales usados para detectar y revisar incidentes operativos.';

  @override
  String get operationalMonitoringSettingsHeadline =>
      'Parámetros operativos de los incidentes';

  @override
  String get operationalMonitoringSettingsLoadError =>
      'No fue posible cargar la configuración de monitorización operativa.';

  @override
  String get operationalMonitoringSettingsMissingConfigWarning =>
      'La configuración todavía no existe. Completa los campos para crear el documento canónico.';

  @override
  String get operationalMonitoringSettingsValidationRequired =>
      'Introduce un valor para este parámetro.';

  @override
  String get operationalMonitoringSettingsValidationInvalid =>
      'Introduce un número válido.';

  @override
  String get operationalMonitoringSettingsValidationOutOfRange =>
      'El valor está fuera del intervalo permitido para este parámetro.';

  @override
  String get operationalMonitoringSettingsSaveAction => 'Guardar parámetros';

  @override
  String get operationalMonitoringSettingsSaving => 'Guardando...';

  @override
  String get operationalMonitoringSettingsSaveSuccess =>
      'Configuración operativa actualizada con éxito.';

  @override
  String get operationalMonitoringSettingsSaveError =>
      'No fue posible guardar la configuración operativa.';

  @override
  String get operationalMonitoringSettingsMissingAdminError =>
      'No fue posible identificar al usuario autenticado para guardar la configuración.';

  @override
  String get operationalMonitoringSettingsLastUpdatedUnknown =>
      'Última actualización no disponible.';

  @override
  String operationalMonitoringSettingsLastUpdated(
    Object dateLabel,
    Object updatedBy,
  ) {
    return 'Última actualización: $dateLabel por $updatedBy';
  }

  @override
  String get operationalMonitoringSettingsGeofenceTitle =>
      'Geofences de contexto';

  @override
  String get operationalMonitoringSettingsGeofenceBody =>
      'Las geofences de base y de servicio siguen leyéndose del documento canónico. Esta pantalla expone los parámetros numéricos usados por la detección.';

  @override
  String get operationalMonitoringSettingsConfiguredLabel => 'Configurado';

  @override
  String get operationalMonitoringSettingsNotConfiguredLabel =>
      'No configurado';

  @override
  String operationalMonitoringSettingsBaseGeofenceStatus(Object statusLabel) {
    return 'Geofence base: $statusLabel';
  }

  @override
  String operationalMonitoringSettingsServiceGeofencesStatus(Object count) {
    return 'Geofences de servicio: $count';
  }

  @override
  String get operationalMonitoringSettingsSectionDeviationTitle =>
      'Desvío en viaje activo';

  @override
  String get operationalMonitoringSettingsSectionDeviationBody =>
      'Controla el corredor esperado, el tiempo sostenido de desvío y las tolerancias de distancia usadas como señal complementaria.';

  @override
  String get operationalMonitoringSettingsRouteDeviationCorridorLabel =>
      'Corredor de desvío de ruta (m)';

  @override
  String get operationalMonitoringSettingsRouteDeviationCorridorHelper =>
      'Distancia máxima al recorrido esperado antes de iniciar la cuenta de desvío.';

  @override
  String get operationalMonitoringSettingsSustainedDeviationThresholdLabel =>
      'Tiempo sostenido de desvío (s)';

  @override
  String get operationalMonitoringSettingsSustainedDeviationThresholdHelper =>
      'Tiempo mínimo fuera del corredor para abrir un incidente de viaje activo.';

  @override
  String get operationalMonitoringSettingsActiveTripVarianceKmLabel =>
      'Tolerancia de variancia en viaje (km)';

  @override
  String get operationalMonitoringSettingsActiveTripVarianceKmHelper =>
      'Señal de apoyo para comparar distancia esperada vs. real durante el viaje.';

  @override
  String get operationalMonitoringSettingsActiveTripVariancePctLabel =>
      'Tolerancia de variancia en viaje (%)';

  @override
  String get operationalMonitoringSettingsActiveTripVariancePctHelper =>
      'Porcentaje máximo de variancia usado como evidencia complementaria.';

  @override
  String get operationalMonitoringSettingsSectionPostDropoffTitle =>
      'Post drop-off';

  @override
  String get operationalMonitoringSettingsSectionPostDropoffBody =>
      'Define el radio de espera tras la entrega, el periodo de gracia y la tolerancia del regreso a base.';

  @override
  String get operationalMonitoringSettingsDropoffRadiusLabel =>
      'Radio de espera tras drop-off (m)';

  @override
  String get operationalMonitoringSettingsDropoffRadiusHelper =>
      'Zona considerada conforme mientras el conductor permanece cerca del punto de entrega.';

  @override
  String get operationalMonitoringSettingsPostDropoffGraceLabel =>
      'Periodo de gracia post drop-off (min)';

  @override
  String get operationalMonitoringSettingsPostDropoffGraceHelper =>
      'Tiempo concedido tras llegar al destino antes de evaluar incumplimiento.';

  @override
  String get operationalMonitoringSettingsPostDropoffAllowanceKmLabel =>
      'Movimiento local permitido tras drop-off (km)';

  @override
  String get operationalMonitoringSettingsPostDropoffAllowanceKmHelper =>
      'Margen local aceptado antes de considerar desvío operativo tras la entrega.';

  @override
  String get operationalMonitoringSettingsPostDropoffVarianceKmLabel =>
      'Tolerancia de regreso a base (km)';

  @override
  String get operationalMonitoringSettingsPostDropoffVarianceKmHelper =>
      'Diferencia máxima en km en el recorrido esperado de regreso.';

  @override
  String get operationalMonitoringSettingsPostDropoffVariancePctLabel =>
      'Tolerancia de regreso a base (%)';

  @override
  String get operationalMonitoringSettingsPostDropoffVariancePctHelper =>
      'Diferencia máxima en porcentaje en el recorrido esperado de regreso.';

  @override
  String get operationalMonitoringSettingsSectionNoTripTitle =>
      'Sin viaje activo';

  @override
  String get operationalMonitoringSettingsSectionNoTripBody =>
      'Se aplica al contexto operativo sin viaje activo ni nueva asignación inmediata.';

  @override
  String get operationalMonitoringSettingsNoTripAllowanceKmLabel =>
      'Movimiento local permitido sin viaje (km)';

  @override
  String get operationalMonitoringSettingsNoTripAllowanceKmHelper =>
      'Margen local tolerado antes de generar incidente sin viaje activo.';

  @override
  String get operationalMonitoringSettingsNoTripGraceLabel =>
      'Periodo de gracia sin viaje (min)';

  @override
  String get operationalMonitoringSettingsNoTripGraceHelper =>
      'Tiempo antes de vigilar movimiento operativo sin viaje activo.';

  @override
  String get operationalMonitoringSettingsNextAssignmentLookaheadLabel =>
      'Ventana para próxima asignación (min)';

  @override
  String get operationalMonitoringSettingsNextAssignmentLookaheadHelper =>
      'Suprime incidentes cuando existe una nueva asignación inminente dentro de esta ventana.';

  @override
  String get operationalMonitoringSettingsSectionTelemetryTitle =>
      'Telemetría y replay';

  @override
  String get operationalMonitoringSettingsSectionTelemetryBody =>
      'Controla stale telemetry, auto-resolución y la densidad del replay guardado como evidencia.';

  @override
  String get operationalMonitoringSettingsStaleTelemetryLabel =>
      'Límite de telemetría stale (s)';

  @override
  String get operationalMonitoringSettingsStaleTelemetryHelper =>
      'Si no llegan nuevas ubicaciones por encima de este límite, la monitorización se suprime.';

  @override
  String get operationalMonitoringSettingsIncidentClearanceLabel =>
      'Tiempo para auto-resolución (s)';

  @override
  String get operationalMonitoringSettingsIncidentClearanceHelper =>
      'Tiempo continuo en conformidad necesario para cerrar automáticamente el incidente.';

  @override
  String get operationalMonitoringSettingsReplayDistanceLabel =>
      'Distancia mínima entre muestras de replay (m)';

  @override
  String get operationalMonitoringSettingsReplayDistanceHelper =>
      'Downsampling mínimo por distancia en el rastro guardado como evidencia.';

  @override
  String get operationalMonitoringSettingsReplayIntervalLabel =>
      'Intervalo mínimo entre muestras de replay (s)';

  @override
  String get operationalMonitoringSettingsReplayIntervalHelper =>
      'Downsampling mínimo por tiempo en el rastro guardado como evidencia.';

  @override
  String get operationalMonitoringSettingsSectionApprovalsTitle =>
      'Aprobaciones operativas';

  @override
  String get operationalMonitoringSettingsSectionApprovalsBody =>
      'Ajusta la confirmación de llegada al destino en una aprobación temporal.';

  @override
  String get operationalMonitoringSettingsApprovalRadiusLabel =>
      'Radio de llegada al destino aprobado (m)';

  @override
  String get operationalMonitoringSettingsApprovalRadiusHelper =>
      'Distancia usada para completar una aprobación con destino específico.';

  @override
  String get operationalIncidentsEmptyState =>
      'No hay incidentes operativos en este momento.';

  @override
  String get operationalIncidentsLoadError =>
      'No se han podido cargar los incidentes operativos.';

  @override
  String get operationalIncidentStatusOpen => 'Abierto';

  @override
  String get operationalIncidentStatusAcknowledged => 'Reconocido';

  @override
  String get operationalIncidentStatusApproved => 'Excepción aprobada';

  @override
  String get operationalIncidentStatusDismissed => 'Descartado';

  @override
  String get operationalIncidentStatusConfirmed => 'Confirmado';

  @override
  String get operationalIncidentExpectedKmLabel => 'Km esperados';

  @override
  String get operationalIncidentActualKmLabel => 'Km reales';

  @override
  String get operationalIncidentExtraKmLabel => 'Km extra';

  @override
  String get operationalIncidentVariancePctLabel => 'Variación';

  @override
  String get operationalIncidentMapTitle => 'Resumen del trayecto';

  @override
  String get operationalIncidentMapSubtitle =>
      'Revise la ruta esperada, el movimiento registrado y la última posición disponible.';

  @override
  String get operationalIncidentMapSubtitleExpectedOnly =>
      'Revise la ruta esperada y la última posición disponible.';

  @override
  String get operationalIncidentMapSubtitleActualOnly =>
      'Revise el movimiento registrado y la última posición disponible.';

  @override
  String get operationalIncidentMapSubtitleLatestOnly =>
      'Revise la última posición disponible.';

  @override
  String get operationalIncidentMapStartMarker => 'Inicio';

  @override
  String get operationalIncidentMapLatestMarker => 'Última posición';

  @override
  String get operationalIncidentMapExpectedRouteMissing =>
      'No hay ruta esperada disponible.';

  @override
  String operationalIncidentMapExpectedRoutePoints(Object count) {
    return 'Ruta esperada: $count puntos';
  }

  @override
  String get operationalIncidentMapActualPathMissing =>
      'Todavía no hay trayecto registrado.';

  @override
  String operationalIncidentMapActualPathPoints(Object count) {
    return 'Movimiento registrado: $count puntos';
  }

  @override
  String get operationalIncidentMapOnlyLatestLocation =>
      'El mapa está centrado en la última posición conocida.';

  @override
  String get operationalIncidentMapLimitedDataHint =>
      'Todavía no hay puntos suficientes para dibujar el trayecto completo. El mapa muestra la última posición disponible.';

  @override
  String get operationalIncidentApproveRepositionTitle =>
      'Aprobar reposicionamiento';

  @override
  String get operationalIncidentApproveRepositionDescription =>
      'Registra una excepción operativa temporal con motivo y caducidad obligatorios.';

  @override
  String get operationalIncidentDriverFieldLabel => 'Conductor';

  @override
  String get operationalIncidentReasonFieldLabel => 'Motivo';

  @override
  String get operationalIncidentReasonFieldError =>
      'Indica el motivo de la aprobación.';

  @override
  String get operationalIncidentExpiryFieldLabel => 'Duración';

  @override
  String get operationalIncidentAllowedRadiusFieldLabel =>
      'Radio permitido (m)';

  @override
  String get operationalIncidentAllowedRadiusFieldHint => 'Opcional. Ej.: 300';

  @override
  String get operationalIncidentAllowedRadiusFieldError =>
      'Indica un radio válido en metros.';

  @override
  String get operationalIncidentAllowedRadiusMissingLocationError =>
      'No hay una ubicación reciente para crear el área permitida.';

  @override
  String get operationalIncidentAllowedRadiusHelper =>
      'Si indicas un radio, la aprobación permitirá movimiento dentro de un área circular centrada en la ubicación operativa actual.';

  @override
  String get operationalIncidentApproveAction => 'Aprobar excepción';

  @override
  String get operationalIncidentApproveDescription =>
      'La excepción queda auditada y exige motivo y caducidad limitada.';

  @override
  String get operationalIncidentApproveSuccess =>
      'Excepción operativa aprobada.';

  @override
  String get operationalIncidentApproveError =>
      'No se ha podido aprobar la excepción operativa.';

  @override
  String get operationalIncidentNoteFieldLabel => 'Nota';

  @override
  String get operationalIncidentNoteFieldError =>
      'Indica una nota para esta acción.';

  @override
  String get operationalIncidentAcknowledgeAction => 'Reconocer';

  @override
  String get operationalIncidentAcknowledgeDescription =>
      'Marca el incidente como visto por operaciones sin cerrarlo.';

  @override
  String get operationalIncidentDismissAction => 'Descartar falso positivo';

  @override
  String get operationalIncidentDismissDescription =>
      'Cierra el incidente como falso positivo y mantiene la decisión auditada.';

  @override
  String get operationalIncidentConfirmAction => 'Confirmar infracción';

  @override
  String get operationalIncidentConfirmDescription =>
      'Cierra el incidente como confirmado sin aplicar penalizaciones automáticas.';

  @override
  String get operationalIncidentNoCandidates =>
      'No hay ventanas operativas elegibles para aprobación preventiva.';

  @override
  String get operationalIncidentDetailTitle => 'Detalle del incidente';

  @override
  String get operationalIncidentInfoAction => 'Cómo funciona';

  @override
  String get operationalIncidentInfoTitle =>
      'Cómo se ha generado este incidente';

  @override
  String get operationalIncidentInfoDescription =>
      'Un incidente se abre cuando el vehículo entra en un contexto operativo monitorizado y el sistema detecta movimiento sostenido fuera del comportamiento esperado. Esto puede ocurrir durante un viaje activo, después del drop-off o cuando hay circulación sin viaje asignado.\n\nEn este detalle puede revisar la última posición recibida, la ruta esperada cuando exista, el movimiento registrado, los momentos clave y la decisión tomada por operaciones.\n\nEl incidente existe para revisión y auditoría. En este flujo no hay penalizaciones automáticas ni bloqueos inmediatos.';

  @override
  String get operationalIncidentInfoDismissAction => 'Entendido';

  @override
  String get operationalIncidentNotFound =>
      'El incidente ya no está disponible.';

  @override
  String get operationalIncidentReviewError =>
      'No se ha podido completar la acción sobre el incidente.';

  @override
  String get operationalIncidentReviewSuccess =>
      'Acción registrada correctamente.';

  @override
  String get operationalIncidentTripEvidenceTitle => 'Km del viaje activo';

  @override
  String get operationalIncidentPostDropoffEvidenceTitle =>
      'Km posdrop-off / retorno a base';

  @override
  String get operationalIncidentNoTripEvidenceTitle => 'Km sin viaje asignado';

  @override
  String get operationalIncidentTotalEvidenceTitle =>
      'Km totales del ciclo operativo';

  @override
  String get operationalIncidentLinkedApprovalTitle => 'Excepción vinculada';

  @override
  String get operationalIncidentReviewActionsTitle => 'Acciones de revisión';

  @override
  String get operationalIncidentAuditTrailTitle => 'Rastro de auditoría';

  @override
  String get operationalIncidentAuditTrailEmpty =>
      'Todavía no hay eventos registrados.';

  @override
  String get operationalIncidentTypeActiveTrip =>
      'Desvío sostenido en viaje activo';

  @override
  String get operationalIncidentTypeUnauthorizedMovement =>
      'Movimiento operativo no autorizado';

  @override
  String get operationalIncidentSubreasonAbandonedReturn =>
      'Retorno a base abandonado';

  @override
  String get operationalIncidentSubreasonNoTripMovement =>
      'Movimiento sin viaje asignado';

  @override
  String get operationalIncidentCurrentStateLabel => 'Estado actual';

  @override
  String get operationalIncidentTripContextLabel => 'Viaje';

  @override
  String get operationalIncidentStartedAtLabel => 'Inicio';

  @override
  String get operationalIncidentDurationLabel => 'Duración';

  @override
  String get operationalIncidentCurrentLocationLabel =>
      'Última posición recibida';

  @override
  String get operationalIncidentKmSummaryLabel => 'Resumen km';

  @override
  String get operationalIncidentNoTripLabel => 'Sin viaje asignado';

  @override
  String get operationalIncidentTripContextActiveTrip => 'Viaje en curso';

  @override
  String get operationalIncidentTripContextPostDropoff =>
      'Último viaje finalizado';

  @override
  String get operationalIncidentTripContextNoClientTrip =>
      'Sin viaje de cliente asociado';

  @override
  String get operationalIncidentOperationalWindowLabel => 'Contexto operativo';

  @override
  String get operationalIncidentVehicleLabel => 'Vehículo';

  @override
  String get operationalIncidentNoVehicleLabel => 'Sin vehículo identificado';

  @override
  String get operationalIncidentCoordinatesLabel => 'Coordenadas';

  @override
  String get operationalIncidentNoDataLabel => 'Sin registro';

  @override
  String get operationalIncidentOpenLabel => 'Pendiente de resolver';

  @override
  String get operationalIncidentWindowActiveTrip => 'Viaje activo';

  @override
  String get operationalIncidentWindowPostDropoff => 'Posdrop-off';

  @override
  String get operationalIncidentWindowNoTripOperational => 'Sin viaje asignado';

  @override
  String get operationalIncidentTripStartedAtLabel => 'Inicio del viaje';

  @override
  String get operationalIncidentDropoffAtLabel => 'Drop-off';

  @override
  String get operationalIncidentPostDropoffWindowLabel => 'Ventana posdrop-off';

  @override
  String get operationalIncidentResolvedAtLabel => 'Resolución';

  @override
  String get operationalIncidentStatusLabel => 'Estado';

  @override
  String get operationalIncidentTimelineTitle => 'Hitos temporales';

  @override
  String get operationalIncidentApprovalStatusActive => 'Activa';

  @override
  String get operationalIncidentApprovalStatusExpired => 'Caducada';

  @override
  String get operationalIncidentApprovalStatusCompleted => 'Concluida';

  @override
  String get operationalIncidentApprovalStatusRevoked => 'Revocada';

  @override
  String get operationalIncidentDecisionNotesTitle => 'Notas y decisión';

  @override
  String get operationalIncidentResolutionReasonLabel => 'Motivo de resolución';

  @override
  String get operationalIncidentReviewNoteLabel => 'Nota de revisión';

  @override
  String get operationalIncidentAuditEventCreated => 'Incidente creado';

  @override
  String get operationalIncidentAuditEventAcknowledged =>
      'Incidente reconocido por operaciones';

  @override
  String get operationalIncidentAuditEventDismissed =>
      'Incidente marcado como falso positivo';

  @override
  String get operationalIncidentAuditEventConfirmed =>
      'Incidente confirmado por operaciones';

  @override
  String get operationalIncidentAuditEventApprovedException =>
      'Excepción operativa aprobada';

  @override
  String get operationalIncidentAuditEventAutoResolved =>
      'Incidente resuelto automáticamente';

  @override
  String get operationalIncidentAuditEventApprovalCreated =>
      'Aprobación operativa creada';

  @override
  String get operationalIncidentAuditEventTelemetryEvidenceUpdated =>
      'Evidencia telemática actualizada';

  @override
  String get operationalIncidentResolutionDismissedByReviewer =>
      'Cerrado como falso positivo por operaciones';

  @override
  String get operationalIncidentResolutionConfirmedByReviewer =>
      'Cerrado como infracción confirmada por operaciones';

  @override
  String get operationalIncidentResolutionApprovedException =>
      'Cerrado con aprobación de excepción operativa';

  @override
  String get operationalIncidentResolutionReturnedToCompliantPath =>
      'El vehículo volvió a la ruta esperada';

  @override
  String get operationalIncidentResolutionEnteredWaitingZone =>
      'El vehículo regresó a la zona de espera permitida';

  @override
  String get operationalIncidentResolutionEnteredBase =>
      'El vehículo entró en la base';

  @override
  String get operationalIncidentResolutionEnteredServiceGeofence =>
      'El vehículo entró en una zona de servicio autorizada';

  @override
  String get operationalIncidentResolutionNextAssignmentStarted =>
      'Se inició una nueva asignación';

  @override
  String get operationalIncidentResolutionApprovalBecameActive =>
      'Entró en vigor una aprobación operativa';

  @override
  String get operationalIncidentResolutionWentOffDuty =>
      'La monitorización terminó porque el conductor quedó fuera de servicio';

  @override
  String get operationalIncidentResolutionStaleTelemetry =>
      'La monitorización se suspendió por falta de ubicación reciente';

  @override
  String operationalIncidentDurationMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String operationalIncidentDurationHoursMinutes(Object hours, Object minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get operationalStateOnActiveTrip => 'En viaje activo';

  @override
  String get operationalStatePostDropoffWaiting => 'Espera posdrop-off';

  @override
  String get operationalStateReturningToBase => 'Volviendo a base';

  @override
  String get operationalStateAtBase => 'En la base';

  @override
  String get operationalStateApprovedReposition => 'Reposicionamiento aprobado';

  @override
  String get operationalStateOperationalIdle => 'Operativo sin viaje';

  @override
  String get operationalStateOffDuty => 'Fuera de servicio';

  @override
  String get driverOperationalMonitoringTitle =>
      'Monitorización operativa del vehículo';

  @override
  String get driverOperationalMonitoringBody =>
      'Durante el periodo operativo y de disponibilidad, la empresa monitoriza el uso del vehículo de servicio para revisión operativa y auditoría. El acceso es restringido y no hay penalizaciones automáticas en este MVP.';

  @override
  String get placeSelectionRecentRemoveAction => 'Quitar de recientes';

  @override
  String get adminUsersEditPasswordLabel => 'Nueva contraseña';

  @override
  String get adminUsersEditPasswordHint =>
      'Opcional. Rellena solo si quieres cambiar la contraseña de este usuario.';

  @override
  String get tripRequestRepeatAction => 'Pedir de nuevo';

  @override
  String get tripRequestTimerRemainingSuffix => 'restante';

  @override
  String get tripRequestTimerElapsedSuffix => 'transcurrido';

  @override
  String get tripRequestTimerLoading => 'Cargando temporizador…';

  @override
  String get tripRequestTimerUnavailable => 'Temporizador no disponible.';

  @override
  String get tripRequestNoDriversDialogTitle =>
      'No hay conductores disponibles';

  @override
  String get tripRequestNoDriversDialogBody =>
      'No hemos encontrado un conductor disponible para este viaje. Si necesitas ayuda, contacta con soporte.';

  @override
  String tripRequestNoDriversDialogBodyWithPhone(Object phone) {
    return 'No hemos encontrado un conductor disponible para este viaje. Si necesitas ayuda, contacta con soporte en $phone.';
  }

  @override
  String get tripRequestSupportCallAction => 'Llamar a soporte';

  @override
  String get tripRequestSupportCallUnavailable =>
      'No fue posible iniciar la llamada al soporte.';

  @override
  String get tripPackageManagementCatalogDescription =>
      'Gestiona productos comerciales con destino fijo, precio fijo y tipos de transporte permitidos.';

  @override
  String get tripPackageManagementFixedPriceDestinationLabel => 'Destino fijo';

  @override
  String get tripPackageManagementDestinationPickerTitle =>
      'Seleccionar destino';

  @override
  String get tripPackageManagementDestinationPickerHint => 'Buscar destino';

  @override
  String get tripPackageManagementDestinationRequiredError =>
      'Selecciona el destino fijo del paquete.';

  @override
  String get tripPackageManagementPhotoRequiredError =>
      'La foto del paquete es obligatoria.';

  @override
  String get tripPackageManagementFixedPriceLabel => 'Precio fijo';

  @override
  String get tripPackageManagementSalesActiveLabel => 'Ventas activas';

  @override
  String get tripPackageManagementSalesActiveHint =>
      'Cuando esté desactivado, el paquete deja de aparecer para nuevas compras.';

  @override
  String get tripPackageManagementAllowedTransportTypesTitle =>
      'Tipos de transporte permitidos';

  @override
  String get tripPackageManagementAllowedTransportTypesHint =>
      'El cliente solo podrá comprar este paquete con uno de los tipos de transporte de abajo.';

  @override
  String get tripPackageManagementTransportTypeRequiredError =>
      'Selecciona al menos un tipo de transporte.';

  @override
  String get tripPackageManagementTransportTypeUnavailableError =>
      'Los tipos de transporte seleccionados ya no están disponibles.';

  @override
  String get tripPackageManagementDeleteAction => 'Eliminar';

  @override
  String get tripPackageManagementArchiveTitle => 'Archivar paquete';

  @override
  String get tripPackageManagementArchiveBody =>
      'El paquete deja de aparecer en el catálogo para nuevas compras. Las reservas ya aprobadas siguen siendo válidas.';

  @override
  String get tripPackageManagementArchiveSuccess =>
      'Paquete archivado con éxito.';

  @override
  String get tripPackageManagementArchiveError =>
      'No fue posible archivar el paquete.';

  @override
  String get tripPackageManagementDeleteTitle => 'Eliminar paquete';

  @override
  String get tripPackageManagementDeleteBody =>
      'Eliminar la plantilla bloquea nuevas ventas. Las reservas futuras ya aprobadas siguen siendo válidas hasta que exista una cancelación explícita.';

  @override
  String get tripPackageManagementDeleteSuccess =>
      'Paquete eliminado con éxito.';

  @override
  String tripPackageManagementDeleteSuccessWithRefunds(Object count) {
    return 'Paquete eliminado con éxito. Reservas reembolsadas: $count.';
  }

  @override
  String get tripPackageManagementDeleteError =>
      'No fue posible eliminar el paquete.';

  @override
  String get tripPackageManagementPermissionError =>
      'Sin permiso para gestionar paquetes. Actualiza la sesión y confirma el permiso de catálogo.';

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
  String get settingsSupportChatAction => 'Contactar con soporte';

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
  String get managerTripSupportSectionTitle => 'Soporte';

  @override
  String get managerTripOpenChatAction => 'Abrir chat del viaje';

  @override
  String get managerTripSaveSupportAction => 'Guardar soporte';

  @override
  String get managerTripCancelSupportAction => 'Cancelar viaje (soporte)';

  @override
  String get managerTripCancelDialogTitle => 'Cancelar viaje';

  @override
  String get managerTripOperationalStateSectionTitle => 'Estado operativo';

  @override
  String get managerTripDriverRefusalsSectionTitle => 'Rechazos de conductores';

  @override
  String get managerTripSupportSavedSuccess => 'Soporte actualizado.';

  @override
  String get managerTripNoDriverRefusals =>
      'Rechazos de conductores: sin registros.';

  @override
  String get managerTripInternalNoteLabel => 'Nota interna del equipo';

  @override
  String get validationMaxLength500 => 'Introduza no máximo 500 caracteres.';

  @override
  String get validationMinLength3 => 'Introduza pelo menos 3 caracteres.';

  @override
  String managerTripLastUpdatedLabel(Object value) {
    return 'Última actualización: $value';
  }

  @override
  String managerTripUpdatedByLabel(Object value) {
    return 'Actualizado por: $value';
  }

  @override
  String get managerTripDetailLoadError => 'No se pudo cargar el viaje.';

  @override
  String get authInvalidSessionReauthenticate =>
      'Sessão inválida. Reautentique-se.';

  @override
  String get managerTripSupportSaveError => 'No se pudo guardar el soporte.';

  @override
  String get managerTripCancelReasonLabel => 'Motivo obligatorio';

  @override
  String get managerTripCancelReasonRequired =>
      'Introduce el motivo de la cancelación.';

  @override
  String get managerTripCancelSuccess => 'Cancelación enviada correctamente.';

  @override
  String get managerTripCancelError => 'No se pudo cancelar el viaje.';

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
  String get adminOpsPanoramaViewFiltersTitle => 'Vista y filtros';

  @override
  String get adminOpsPanoramaClearFiltersTooltip => 'Limpiar filtros';

  @override
  String get adminOpsPanoramaDriverColumn => 'Conductor';

  @override
  String get adminOpsPanoramaVehicleColumn => 'Vehículo';

  @override
  String get adminOpsPanoramaStatusColumn => 'Estado';

  @override
  String get adminOpsPanoramaLimitWarning =>
      'El resultado supera las 5000 filas. La pantalla muestra el límite local actual, pero la exportación completa está bloqueada hasta refinar los filtros.';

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
