enum OperationalWindowType {
  activeTrip,
  postDropoff,
  noTripOperational,
}

enum OperationalState {
  onActiveTrip,
  postDropoffWaiting,
  returningToBase,
  atBase,
  approvedReposition,
  operationalIdle,
  offDuty,
}

enum OperationalIncidentType {
  activeTripRouteDeviation,
  postDropoffUnauthorizedMovement,
}

enum OperationalIncidentStatus {
  open,
  acknowledged,
  approved,
  dismissed,
  confirmed,
}

enum OperationalIncidentReviewAction {
  acknowledge,
  dismiss,
  confirm,
  approveException,
}

enum OperationalApprovalStatus {
  active,
  expired,
  completed,
  revoked,
}
