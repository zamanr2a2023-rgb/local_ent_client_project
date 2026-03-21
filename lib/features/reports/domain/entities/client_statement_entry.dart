import '../../../../core/domain/value_objects/money.dart';

enum ClientStatementEntryType {
  tripCharge,
  extensionCharge,
  manualAdjustment,
  otherCredit,
  otherDebit,
}

class ClientStatementEntry {
  const ClientStatementEntry({
    required this.operational,
    required this.financial,
    required this.relational,
    required this.audit,
  });

  final ClientStatementOperationalBlock operational;
  final ClientStatementFinancialBlock financial;
  final ClientStatementRelationalBlock relational;
  final ClientStatementAuditBlock audit;
}

class ClientStatementOperationalBlock {
  const ClientStatementOperationalBlock({
    required this.entryId,
    required this.createdAt,
    required this.type,
    required this.reason,
    required this.isLinkedToTrip,
  });

  final String entryId;
  final DateTime? createdAt;
  final ClientStatementEntryType type;
  final String reason;
  final bool isLinkedToTrip;
}

class ClientStatementFinancialBlock {
  const ClientStatementFinancialBlock({
    required this.delta,
    required this.isCredit,
    required this.isDebit,
    required this.runningBalanceAfterEntry,
    required this.tripFinalCost,
    required this.extensionChargedAmount,
    required this.manualAdjustmentAmount,
  });

  final Money delta;
  final bool isCredit;
  final bool isDebit;
  final Money? runningBalanceAfterEntry;
  final Money? tripFinalCost;
  final Money? extensionChargedAmount;
  final Money? manualAdjustmentAmount;
}

class ClientStatementRelationalBlock {
  const ClientStatementRelationalBlock({
    required this.clientId,
    required this.clientName,
    required this.tripId,
    required this.driverId,
    required this.driverName,
    required this.vehicleId,
    required this.vehicleName,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.extensionCycleIndex,
  });

  final String clientId;
  final String clientName;
  final String? tripId;
  final String? driverId;
  final String? driverName;
  final String? vehicleId;
  final String? vehicleName;
  final String? pickupAddress;
  final String? destinationAddress;
  final int? extensionCycleIndex;
}

class ClientStatementAuditBlock {
  const ClientStatementAuditBlock({
    required this.adminId,
    required this.adminName,
    required this.source,
    required this.referenceLabel,
  });

  final String? adminId;
  final String? adminName;
  final String? source;
  final String? referenceLabel;
}
