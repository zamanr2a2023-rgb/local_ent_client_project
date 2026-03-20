import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:local_transport/core/domain/entities/sort_order.dart';
import 'package:local_transport/core/services/preferences/list_filters_preferences_service.dart';
import 'package:local_transport/core/time/clock.dart';
import 'package:local_transport/features/auth/domain/entities/auth_status.dart';
import 'package:local_transport/features/auth/domain/entities/manager_permission.dart';
import 'package:local_transport/features/auth/domain/entities/manager_permissions_snapshot.dart';
import 'package:local_transport/features/auth/domain/entities/password_help_request_result.dart';
import 'package:local_transport/features/auth/domain/entities/profile_role.dart';
import 'package:local_transport/features/auth/domain/repositories/auth_repository.dart';
import 'package:local_transport/features/auth/domain/usecases/get_current_user_id.dart';
import 'package:local_transport/features/auth/domain/usecases/get_manager_permissions.dart';
import 'package:local_transport/features/auth/presentation/providers/manager_permissions_controller.dart';
import 'package:local_transport/features/client/application/policies/place_autocomplete_policy.dart';
import 'package:local_transport/features/client/domain/entities/place_suggestion.dart';
import 'package:local_transport/features/client/domain/entities/transport_type.dart';
import 'package:local_transport/features/client/domain/repositories/location_repository.dart';
import 'package:local_transport/features/client/domain/repositories/places_repository.dart';
import 'package:local_transport/features/client/domain/repositories/transport_type_repository.dart';
import 'package:local_transport/features/client/domain/usecases/get_current_location_if_authorized.dart';
import 'package:local_transport/features/client/domain/usecases/get_current_location_place.dart';
import 'package:local_transport/features/client/domain/usecases/get_default_transport_type.dart';
import 'package:local_transport/features/client/domain/usecases/get_place_details.dart';
import 'package:local_transport/features/client/domain/usecases/get_place_details_from_coordinates.dart';
import 'package:local_transport/features/client/domain/usecases/get_place_suggestions.dart';
import 'package:local_transport/features/client/domain/usecases/get_transport_types.dart';
import 'package:local_transport/features/client/presentation/providers/pickup_step_provider.dart';
import 'package:local_transport/features/client/presentation/providers/reservation_action_provider.dart';
import 'package:local_transport/features/client/presentation/providers/reservation_draft_provider.dart';
import 'package:local_transport/features/client/presentation/providers/reservation_overview_provider.dart';
import 'package:local_transport/features/client/presentation/providers/transport_step_provider.dart';
import 'package:local_transport/features/client/presentation/screens/client_reservation_form_screen.dart';
import 'package:local_transport/features/client/presentation/screens/client_reservation_pickup_screen.dart';
import 'package:local_transport/features/client/presentation/screens/client_reservation_transport_screen.dart';
import 'package:local_transport/features/client/presentation/screens/client_reservations_screen.dart';
import 'package:local_transport/features/manager/presentation/screens/manager_home_shell.dart';
import 'package:local_transport/features/manager/presentation/providers/manager_operational_trips_provider.dart';
import 'package:local_transport/features/manager/presentation/screens/manager_trips_screen.dart';
import 'package:local_transport/features/trips/domain/entities/client_reservation_filter.dart';
import 'package:local_transport/features/trips/domain/entities/operational_trip_filter.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_draft.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_overview.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_recurring_series_draft.dart';
import 'package:local_transport/features/trips/domain/entities/reservation_status.dart';
import 'package:local_transport/features/trips/domain/entities/trip.dart';
import 'package:local_transport/features/trips/domain/entities/trip_date_range.dart';
import 'package:local_transport/features/trips/domain/entities/trip_list_page.dart';
import 'package:local_transport/features/trips/domain/entities/trip_location.dart';
import 'package:local_transport/features/trips/domain/entities/trip_transport_type.dart';
import 'package:local_transport/features/trips/domain/repositories/reservation_repository.dart';
import 'package:local_transport/features/trips/domain/repositories/trip_repository.dart';
import 'package:local_transport/features/trips/domain/services/reservation_id_generator.dart';
import 'package:local_transport/features/trips/domain/services/reservation_policy.dart';
import 'package:local_transport/features/trips/domain/usecases/build_reservation_overview.dart';
import 'package:local_transport/features/trips/domain/usecases/cancel_recurring_reservation_series.dart';
import 'package:local_transport/features/trips/domain/usecases/cancel_reservation.dart';
import 'package:local_transport/features/trips/domain/usecases/create_recurring_reservation_series.dart';
import 'package:local_transport/features/trips/domain/usecases/create_reservation.dart';
import 'package:local_transport/features/trips/domain/usecases/get_client_reservations.dart';
import 'package:local_transport/features/trips/domain/usecases/get_operational_trips_page.dart';
import 'package:local_transport/features/trips/domain/usecases/update_recurring_reservation_series.dart';
import 'package:local_transport/features/trips/domain/usecases/update_reservation.dart';
import 'package:local_transport/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  testWidgets('manager home copy reacts to locale changes', (tester) async {
    final locale = ValueNotifier<Locale>(const Locale('pt', 'PT'));
    final controller = _StaticManagerPermissionsController(
      ManagerPermissionsState(
        snapshot: ManagerPermissionsSnapshot(
          isConfigured: true,
          grants: <ManagerPermission, bool>{
            for (final permission in ManagerPermission.values)
              permission: permission == ManagerPermission.viewTrips,
          },
        ),
        isLoading: false,
        revision: 0,
        lastRefreshAt: null,
        failure: null,
      ),
    );

    await _pumpLocalizedScreen(
      tester,
      locale: locale,
      overrides: <Override>[
        managerPermissionsControllerProvider.overrideWith((ref) => controller),
      ],
      child: const ManagerHomeShell(),
    );

    expect(find.text('Operações'), findsOneWidget);
    expect(find.text('Viagens Operacionais'), findsOneWidget);

    locale.value = const Locale('en');
    await tester.pumpAndSettle();

    expect(find.text('Operations'), findsOneWidget);
    expect(find.text('Operational trips'), findsOneWidget);

    locale.value = const Locale('es');
    await tester.pumpAndSettle();

    expect(find.text('Operaciones'), findsOneWidget);
    expect(find.text('Viajes operativos'), findsOneWidget);
  });

  testWidgets('manager trips error state reacts to locale changes', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale>(const Locale('pt', 'PT'));
    final controller = _StaticManagerOperationalTripsController(
      const ManagerOperationalTripsState(
        isLoading: false,
        isLoadingMore: false,
        hasMore: false,
        trips: <Trip>[],
        dateRange: null,
        status: OperationalTripStatusFilter.all,
        sortOrder: SortOrder.descending,
        searchQuery: '',
        failure: ManagerOperationalTripsFailure.loadFailed,
      ),
    );

    await _pumpLocalizedScreen(
      tester,
      locale: locale,
      overrides: <Override>[
        managerOperationalTripsProvider.overrideWith((ref) => controller),
      ],
      child: const ManagerTripsScreen(),
    );

    expect(
      find.text('Não foi possível carregar as viagens operacionais.'),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);

    locale.value = const Locale('en');
    await tester.pumpAndSettle();

    expect(find.text('Could not load operational trips.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    locale.value = const Locale('es');
    await tester.pumpAndSettle();

    expect(
      find.text('No se han podido cargar los viajes operativos.'),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('client reservations error state reacts to locale changes', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale>(const Locale('pt', 'PT'));
    final overviewController = _StaticReservationOverviewController(
      const ReservationOverviewState(
        isLoading: false,
        upcoming: <ReservationOverview>[],
        past: <ReservationOverview>[],
        scope: ClientReservationScopeFilter.all,
        status: null,
        dateRange: null,
        weekday: null,
        sortOrder: SortOrder.ascending,
        searchQuery: '',
        failure: ReservationOverviewFailure.loadFailed,
      ),
    );
    final actionController = _StaticReservationActionController(
      const ReservationActionState(
        isSubmitting: false,
        failure: null,
      ),
    );

    await _pumpLocalizedScreen(
      tester,
      locale: locale,
      overrides: <Override>[
        reservationOverviewProvider.overrideWith((ref) => overviewController),
        reservationActionProvider.overrideWith((ref) => actionController),
      ],
      child: const ClientReservationsScreen(),
    );

    expect(find.text('Reservas'), findsOneWidget);
    expect(
      find.text('Não foi possível carregar as reservas.'),
      findsOneWidget,
    );

    locale.value = const Locale('en');
    await tester.pumpAndSettle();

    expect(find.text('Reservations'), findsOneWidget);
    expect(find.text('Could not load reservations.'), findsOneWidget);

    locale.value = const Locale('es');
    await tester.pumpAndSettle();

    expect(
      find.text('No se han podido cargar las reservas.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'client reservation form updates title, weekday labels and date formatting',
    (tester) async {
      final locale = ValueNotifier<Locale>(const Locale('pt', 'PT'));
      final draftController = _StaticReservationDraftController(
        ReservationDraft(
          scheduledAt: DateTime(2026, 3, 6, 14, 30),
          pickup: const TripLocation(
            latitude: 0,
            longitude: 0,
            address: 'Rua A',
          ),
          destination: const TripLocation(
            latitude: 1,
            longitude: 1,
            address: 'Rua B',
          ),
          transportType: const TripTransportType(
            id: 'standard',
            name: 'Standard',
          ),
          recurringSeries: ReservationRecurringSeriesDraft(
            name: '',
            timeZone: 'Europe/Lisbon',
            daysOfWeek: const <int>[1, 3],
            endDate: DateTime(2026, 6, 1),
            reminderOffsetsMinutes: const <int>[15],
            notifyAtStart: true,
          ),
        ),
        keepStateOnClear: true,
      );
      final actionController = _StaticReservationActionController(
        const ReservationActionState(
          isSubmitting: false,
          failure: null,
        ),
      );

      await _pumpLocalizedScreen(
        tester,
        locale: locale,
        overrides: <Override>[
          reservationDraftProvider.overrideWith((ref) => draftController),
          reservationActionProvider.overrideWith((ref) => actionController),
        ],
        child: const ClientReservationFormScreen(),
      );

      expect(find.text('Nova reserva'), findsOneWidget);
      expect(find.textContaining('março'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Seg'), findsOneWidget);

      locale.value = const Locale('en');
      await tester.pumpAndSettle();

      expect(find.text('New reservation'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.textContaining('March'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Mon'), findsOneWidget);

      locale.value = const Locale('es');
      await tester.pumpAndSettle();

      expect(find.text('Nueva reserva'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.textContaining('marzo'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Lun'), findsOneWidget);
    },
  );

  testWidgets('client reservation pickup copy reacts to locale changes', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale>(const Locale('pt', 'PT'));
    final pickupController = _StaticPickupStepController(
      const PickupStepState(
        query: '',
        isLoadingSuggestions: false,
        isLoadingDetails: false,
        isLoadingCurrentLocation: false,
        isLoadingReverseGeocode: false,
        suggestions: <PlaceSuggestion>[],
        selectedPlace: null,
        failure: PickupStepFailure.currentLocationFailed,
        isPermissionDenied: false,
        isManualEntry: true,
      ),
    );

    await _pumpLocalizedScreen(
      tester,
      locale: locale,
      overrides: <Override>[
        pickupStepProvider.overrideWith((ref) => pickupController),
        reservationDraftProvider.overrideWith(
          (ref) => _StaticReservationDraftController(
            ReservationDraft(scheduledAt: DateTime(2026, 3, 6, 14, 30)),
          ),
        ),
      ],
      child: const ClientReservationPickupScreen(),
    );

    expect(find.text('Local de recolha'), findsOneWidget);
    expect(
      find.text('Não foi possível obter a localização atual.'),
      findsOneWidget,
    );

    locale.value = const Locale('en');
    await tester.pumpAndSettle();

    expect(find.text('Pickup location'), findsOneWidget);
    expect(find.text('Could not get the current location.'), findsOneWidget);

    locale.value = const Locale('es');
    await tester.pumpAndSettle();

    expect(find.text('Lugar de recogida'), findsOneWidget);
    expect(
      find.text('No se ha podido obtener la ubicación actual.'),
      findsOneWidget,
    );
  });

  testWidgets('client reservation transport fallback copy reacts to locale', (
    tester,
  ) async {
    final locale = ValueNotifier<Locale>(const Locale('pt', 'PT'));
    final transportController = _StaticTransportStepController(
      const TransportStepState(
        isLoading: false,
        types: <TransportType>[],
        selectedType: null,
        fallbackType: TransportType(
          id: 'wheelchair',
          name: 'Acessível',
          description: '',
          multiplier: 1,
        ),
        shouldApplyFallback: false,
        failure: null,
      ),
    );

    await _pumpLocalizedScreen(
      tester,
      locale: locale,
      overrides: <Override>[
        transportStepProvider.overrideWith((ref) => transportController),
        reservationDraftProvider.overrideWith(
          (ref) => _StaticReservationDraftController(
            ReservationDraft(scheduledAt: DateTime(2026, 3, 6, 14, 30)),
          ),
        ),
      ],
      child: const ClientReservationTransportScreen(),
    );

    expect(find.text('Escolhe o tipo de transporte'), findsOneWidget);
    expect(
      find.text('Vamos continuar com Acessível.'),
      findsOneWidget,
    );

    locale.value = const Locale('en');
    await tester.pumpAndSettle();

    expect(find.text('Choose transport type'), findsOneWidget);
    expect(
      find.text("We'll continue with Acessível."),
      findsOneWidget,
    );

    locale.value = const Locale('es');
    await tester.pumpAndSettle();

    expect(find.text('Elige el tipo de transporte'), findsOneWidget);
    expect(
      find.text('Seguiremos con Acessível.'),
      findsOneWidget,
    );
  });
}

Future<void> _pumpLocalizedScreen(
  WidgetTester tester, {
  required ValueNotifier<Locale> locale,
  required List<Override> overrides,
  required Widget child,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, currentLocale, _) {
          return MaterialApp(
            locale: currentLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _StaticManagerPermissionsController extends ManagerPermissionsController {
  _StaticManagerPermissionsController(ManagerPermissionsState initialState)
    : super(const GetManagerPermissions(_FakeAuthRepository())) {
    state = initialState;
  }

  @override
  Future<void> initialize() async {}

  @override
  Future<void> refreshManual() async {}

  @override
  Future<void> refreshOnForeground() async {}
}

class _StaticManagerOperationalTripsController
    extends ManagerOperationalTripsController {
  _StaticManagerOperationalTripsController(
    ManagerOperationalTripsState initialState,
  ) : super(_FakeGetOperationalTripsPage()) {
    state = initialState;
  }

  @override
  Future<void> load() async {}

  @override
  Future<void> loadMore() async {}

  @override
  Future<void> updateDateRange(TripDateRange? range) async {}

  @override
  Future<void> clearDateRange() async {}

  @override
  Future<void> updateStatus(OperationalTripStatusFilter status) async {}

  @override
  Future<void> updateSortOrder(SortOrder sortOrder) async {}

  @override
  void updateSearchQuery(String query) {}

  @override
  Future<void> resetFilters() async {}
}

class _StaticReservationOverviewController
    extends ReservationOverviewController {
  _StaticReservationOverviewController(ReservationOverviewState initialState)
    : super(
        GetClientReservations(_FakeReservationRepository()),
        BuildReservationOverview(const ReservationPolicy(), _FixedClock()),
        GetCurrentUserId(_FakeAuthRepository()),
        ListFiltersPreferencesService(),
      ) {
    state = initialState;
  }

  @override
  Future<void> initialize() async {}

  @override
  Future<void> load() async {}

  @override
  Future<void> updateScope(ClientReservationScopeFilter scope) async {}

  @override
  Future<void> updateStatus(ReservationStatus? status) async {}

  @override
  Future<void> updateDateRange(TripDateRange? range) async {}

  @override
  Future<void> clearDateRange() async {}

  @override
  Future<void> updateWeekday(int? weekday) async {}

  @override
  Future<void> applyAdvancedFilters({
    required ReservationStatus? status,
    required TripDateRange? dateRange,
    required int? weekday,
  }) async {}

  @override
  Future<void> updateSortOrder(SortOrder sortOrder) async {}

  @override
  Future<void> updateSearchQuery(String query) async {}

  @override
  Future<void> resetFilters() async {}
}

class _StaticReservationActionController extends ReservationActionController {
  _StaticReservationActionController(ReservationActionState initialState)
    : super(
        CreateReservation(
          _FakeReservationRepository(),
          const _FakeReservationIdGenerator(),
        ),
        CreateRecurringReservationSeries(_FakeReservationRepository()),
        UpdateReservation(_FakeReservationRepository()),
        UpdateRecurringReservationSeries(_FakeReservationRepository()),
        CancelReservation(_FakeReservationRepository()),
        CancelRecurringReservationSeries(_FakeReservationRepository()),
        GetCurrentUserId(_FakeAuthRepository()),
      ) {
    state = initialState;
  }
}

class _StaticReservationDraftController extends ReservationDraftController {
  _StaticReservationDraftController(
    ReservationDraft initialState, {
    this.keepStateOnClear = false,
  }) {
    state = initialState;
  }

  final bool keepStateOnClear;

  @override
  void clear() {
    if (keepStateOnClear) {
      return;
    }
    super.clear();
  }
}

class _StaticPickupStepController extends PickupStepController {
  _StaticPickupStepController(PickupStepState initialState)
    : super(
        const GetPlaceSuggestions(_FakePlacesRepository()),
        const GetPlaceDetails(_FakePlacesRepository()),
        const GetPlaceDetailsFromCoordinates(_FakePlacesRepository()),
        GetCurrentLocationPlace(
          _FakeLocationRepository(),
          _FakePlacesRepository(),
        ),
        GetCurrentLocationIfAuthorized(_FakeLocationRepository()),
        const PlaceAutocompletePolicy(
          countryCodes: <String>['CV'],
          usesLocationBias: true,
        ),
      ) {
    state = initialState;
  }

  @override
  Future<void> loadCurrentLocation() async {}
}

class _StaticTransportStepController extends TransportStepController {
  _StaticTransportStepController(TransportStepState initialState)
    : super(
        GetTransportTypes(_FakeTransportTypeRepository()),
        GetDefaultTransportType(_FakeTransportTypeRepository()),
      ) {
    state = initialState;
  }

  @override
  Future<void> loadTypes(TransportType? currentSelection) async {}
}

class _FakeGetOperationalTripsPage extends GetOperationalTripsPage {
  _FakeGetOperationalTripsPage() : super(_FakeTripRepository());

  @override
  Future<TripListPage> call({
    TripDateRange? dateRange,
    OperationalTripFilter? filter,
    String? cursorTripId,
    int pageSize = 20,
  }) async {
    return const TripListPage(
      trips: <Trip>[],
      hasMore: false,
      nextCursorTripId: null,
    );
  }
}

class _FixedClock implements Clock {
  @override
  DateTime now() => DateTime(2026, 1, 1, 12);
}

class _FakeReservationIdGenerator implements ReservationIdGenerator {
  const _FakeReservationIdGenerator();

  @override
  String generateReservationId() => 'reservation_test';
}

class _FakeAuthRepository implements AuthRepository {
  const _FakeAuthRepository();

  @override
  Future<AuthStatus> fetchStatus() async =>
      const AuthStatus(isAvailable: false, role: ProfileRole.client);

  @override
  Stream<AuthStatus> watchStatus() => Stream<AuthStatus>.value(
    const AuthStatus(isAvailable: false, role: ProfileRole.client),
  );

  @override
  Future<ProfileRole> fetchProfileRole() async => ProfileRole.client;

  @override
  Future<ManagerPermissionsSnapshot> fetchManagerPermissions({
    bool forceRefresh = false,
  }) async {
    return ManagerPermissionsSnapshot.managerBlocked();
  }

  @override
  String? currentUserId() => 'client_1';

  @override
  String? currentUserEmail() => 'client_1@example.com';

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<PasswordHelpRequestResult> requestPasswordHelp({
    required String emailOrLogin,
  }) async => const PasswordHelpRequestResult(ok: true);

  @override
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}

class _FakeTripRepository implements TripRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeReservationRepository implements ReservationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePlacesRepository implements PlacesRepository {
  const _FakePlacesRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocationRepository implements LocationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTransportTypeRepository implements TransportTypeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
