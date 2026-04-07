import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_approval.dart';
import '../../domain/entities/trip_package_ops_issue_code.dart';
import '../../domain/entities/trip_package_ops_queue_bucket.dart';

String tripPackageBookingStatusLabel(TripPackageBookingStatus status) {
  return switch (status) {
    TripPackageBookingStatus.pendingApproval => 'Aguarda aprovação',
    TripPackageBookingStatus.approved => 'Aprovado',
    TripPackageBookingStatus.awaitingDriverAcceptance =>
      'À espera de aceitação do motorista',
    TripPackageBookingStatus.driverAssigned => 'Motorista atribuído',
    TripPackageBookingStatus.activationInProgress => 'Ativação em curso',
    TripPackageBookingStatus.cancelled => 'Cancelado',
    TripPackageBookingStatus.rejected => 'Rejeitado',
    TripPackageBookingStatus.completed => 'Concluído',
  };
}

String tripPackageApprovalDecisionLabel(
  TripPackageBookingApprovalDecision decision,
) {
  return switch (decision) {
    TripPackageBookingApprovalDecision.pending => 'Pendente',
    TripPackageBookingApprovalDecision.approved => 'Aprovado',
    TripPackageBookingApprovalDecision.rejected => 'Rejeitado',
  };
}

String tripPackageOpsQueueBucketLabel(TripPackageOpsQueueBucket bucket) {
  return switch (bucket) {
    TripPackageOpsQueueBucket.pendingApproval => 'Pendentes de aprovação',
    TripPackageOpsQueueBucket.approvedWaitingOpsWindow =>
      'Aprovados fora da janela operacional',
    TripPackageOpsQueueBucket.awaitingDriverAcceptance =>
      'À espera de motorista',
    TripPackageOpsQueueBucket.activationIssues => 'Incidentes operacionais',
    TripPackageOpsQueueBucket.finalized => 'Finalizados',
  };
}

String tripPackageOpsIssueCodeLabel(TripPackageOpsIssueCode issueCode) {
  return switch (issueCode) {
    TripPackageOpsIssueCode.none => 'Sem incidentes',
    TripPackageOpsIssueCode.noEligibleDriversFound =>
      'Sem motoristas elegíveis',
    TripPackageOpsIssueCode.driverAcceptanceTimedOut =>
      'Aceitação do motorista expirou',
    TripPackageOpsIssueCode.driverAcceptanceDeclinedAll =>
      'Todos os motoristas recusaram',
    TripPackageOpsIssueCode.activationWindowMissed =>
      'Janela de ativação falhada',
    TripPackageOpsIssueCode.activationCreationFailed =>
      'Falha na criação operacional',
    TripPackageOpsIssueCode.operationalPreExecutionFailed =>
      'Falha operacional antes da execução',
  };
}

String tripPackageOperationalStatusLabel(TripPackageBooking booking) {
  switch (booking.status) {
    case TripPackageBookingStatus.pendingApproval:
      return 'Sem ação operacional até existir decisão da equipa.';
    case TripPackageBookingStatus.approved:
      return 'Aprovado. Aguarda abertura da janela operacional.';
    case TripPackageBookingStatus.awaitingDriverAcceptance:
      return 'Operação aberta. À espera de aceitação do motorista.';
    case TripPackageBookingStatus.driverAssigned:
      if (booking.tripId != null) {
        return 'Motorista atribuído e viagem criada.';
      }
      return 'Motorista atribuído. A criação da viagem está pendente.';
    case TripPackageBookingStatus.activationInProgress:
      return 'Equipa a preparar a ativação da viagem.';
    case TripPackageBookingStatus.cancelled:
      return 'Operação cancelada.';
    case TripPackageBookingStatus.rejected:
      return 'Booking rejeitado pela equipa.';
    case TripPackageBookingStatus.completed:
      return 'Operação concluída.';
  }
}
