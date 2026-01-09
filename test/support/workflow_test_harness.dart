import 'package:local_transport/features/admin/data/repositories/mock_admin_repository.dart';
import 'package:local_transport/features/admin/domain/use_cases/update_client_balance.dart';
import 'package:local_transport/features/audit/data/repositories/mock_audit_repository.dart';
import 'package:local_transport/features/billing/data/repositories/mock_balance_repository.dart';
import 'package:local_transport/features/billing/data/repositories/mock_pricing_repository.dart';
import 'package:local_transport/features/billing/domain/rules/debt_limit_rule.dart';
import 'package:local_transport/features/billing/domain/use_cases/can_client_request_trip.dart';
import 'package:local_transport/features/profiles/data/repositories/mock_user_repository.dart';
import 'package:local_transport/features/reservations/data/repositories/mock_reservations_repository.dart';
import 'package:local_transport/features/reservations/domain/use_cases/create_reservation.dart';
import 'package:local_transport/features/reservations/domain/use_cases/run_reservation_dispatcher.dart';
import 'package:local_transport/features/shared/data/mock_data_store.dart';
import 'package:local_transport/features/tariffs/data/repositories/mock_tariff_repository.dart';
import 'package:local_transport/features/trips/data/repositories/mock_trip_repository.dart';
import 'package:local_transport/features/trips/domain/use_cases/assign_driver.dart';
import 'package:local_transport/features/trips/domain/use_cases/cancel_trip_by_client.dart';
import 'package:local_transport/features/trips/domain/use_cases/create_immediate_trip_request.dart';
import 'package:local_transport/features/trips/domain/use_cases/driver_respond_to_trip.dart';
import 'package:local_transport/features/trips/domain/use_cases/mark_trip_no_show.dart';
import 'package:local_transport/features/trips/domain/use_cases/update_trip_status.dart';

import 'mutable_clock.dart';

class WorkflowTestHarness {
  WorkflowTestHarness({required DateTime seedNow})
      : clock = MutableClock(seedNow),
        _pricingRepository = MockPricingRepository() {
    store = MockDataStore(
      nowProvider: () => clock.now(),
      seedNow: seedNow,
    );
    final seededStore = store;
    _tariffRepository = MockTariffRepository(seededStore);
    balanceRepository = MockBalanceRepository(seededStore);
    reservationsRepository = MockReservationsRepository(seededStore);
    adminRepository = MockAdminRepository(seededStore);
    auditRepository = MockAuditRepository(seededStore);
    userRepository = MockUserRepository(seededStore);
    tripsRepository = MockTripRepository(
      seededStore,
      clock,
      _tariffRepository,
      _pricingRepository,
      balanceRepository,
    );

    canClientRequestTripUseCase = CanClientRequestTripUseCase(
      balanceRepository,
      const DebtLimitRule(),
    );
    createTripRequestUseCase = CreateImmediateTripRequestUseCase(
      tripsRepository,
      canClientRequestTripUseCase,
    );
    assignDriverUseCase = AssignDriverUseCase(tripsRepository);
    driverRespondUseCase = DriverRespondToTripUseCase(tripsRepository);
    updateTripStatusUseCase = UpdateTripStatusUseCase(tripsRepository);
    cancelTripByClientUseCase = CancelTripByClientUseCase(
      tripsRepository,
      _tariffRepository,
      balanceRepository,
      auditRepository,
      clock,
    );
    markTripNoShowUseCase = MarkTripNoShowUseCase(
      tripsRepository,
      _tariffRepository,
      balanceRepository,
      auditRepository,
      clock,
    );
    createReservationUseCase = CreateReservationUseCase(
      reservationsRepository,
      clock,
    );
    runReservationDispatcherUseCase = RunReservationDispatcherUseCase(
      reservationsRepository,
      tripsRepository,
      clock,
    );
    updateClientBalanceUseCase = UpdateClientBalanceUseCase(adminRepository);
  }

  final MutableClock clock;
  late final MockDataStore store;
  late final MockTariffRepository _tariffRepository;
  final MockPricingRepository _pricingRepository;

  late final MockBalanceRepository balanceRepository;
  late final MockReservationsRepository reservationsRepository;
  late final MockAdminRepository adminRepository;
  late final MockAuditRepository auditRepository;
  late final MockUserRepository userRepository;
  late final MockTripRepository tripsRepository;

  late final CreateImmediateTripRequestUseCase createTripRequestUseCase;
  late final AssignDriverUseCase assignDriverUseCase;
  late final DriverRespondToTripUseCase driverRespondUseCase;
  late final UpdateTripStatusUseCase updateTripStatusUseCase;
  late final CancelTripByClientUseCase cancelTripByClientUseCase;
  late final MarkTripNoShowUseCase markTripNoShowUseCase;
  late final CreateReservationUseCase createReservationUseCase;
  late final RunReservationDispatcherUseCase runReservationDispatcherUseCase;
  late final UpdateClientBalanceUseCase updateClientBalanceUseCase;
  late final CanClientRequestTripUseCase canClientRequestTripUseCase;
}
