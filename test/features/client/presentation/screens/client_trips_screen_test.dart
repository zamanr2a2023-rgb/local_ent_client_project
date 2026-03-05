import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/core/domain/entities/sort_order.dart';
import 'package:local_transport/core/services/preferences/list_filters_preferences_service.dart';
import 'package:local_transport/features/auth/domain/entities/auth_status.dart';
import 'package:local_transport/features/auth/domain/entities/manager_permissions_snapshot.dart';
import 'package:local_transport/features/auth/domain/entities/password_help_request_result.dart';
import 'package:local_transport/features/auth/domain/entities/profile_role.dart';
import 'package:local_transport/features/auth/domain/repositories/auth_repository.dart';
import 'package:local_transport/features/auth/domain/usecases/get_current_user_id.dart';
import 'package:local_transport/features/client/presentation/providers/client_trips_overview_provider.dart';
import 'package:local_transport/features/client/presentation/screens/client_trips_screen.dart';
import 'package:local_transport/features/trips/domain/entities/client_trip_filter.dart';
import 'package:local_transport/features/trips/domain/entities/client_trip_overview.dart';
import 'package:local_transport/features/trips/domain/entities/client_trip_status.dart';
import 'package:local_transport/features/trips/domain/entities/trip.dart';
import 'package:local_transport/features/trips/domain/entities/trip_date_range.dart';
import 'package:local_transport/features/trips/domain/entities/trip_list_page.dart';
import 'package:local_transport/features/trips/domain/repositories/trip_repository.dart';
import 'package:local_transport/features/trips/domain/usecases/build_client_trip_overview.dart';
import 'package:local_transport/features/trips/domain/usecases/build_client_trip_summary.dart';
import 'package:local_transport/features/trips/domain/usecases/get_client_trips_page.dart';
import 'package:local_transport/l10n/app_localizations.dart';

void main() {
  testWidgets('shows filter bar and opens more filters sheet', (tester) async {
    final initialState = const ClientTripsOverviewState(
      isLoading: false,
      isLoadingMore: false,
      hasMore: false,
      sections: <ClientTripSection>[],
      statusFilter: null,
      dateRange: null,
      sortOrder: SortOrder.descending,
      searchQuery: '',
      errorMessage: null,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clientTripsOverviewProvider.overrideWith(
            (ref) => _TestClientTripsOverviewController(initialState),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ClientTripsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Viagens'), findsOneWidget);
    expect(find.text('Mais filtros'), findsOneWidget);

    await tester.tap(find.text('Mais filtros').first);
    await tester.pumpAndSettle();

    expect(find.text('Intervalo de datas'), findsOneWidget);
    expect(find.text('Limpar'), findsOneWidget);
    expect(find.text('Aplicar'), findsOneWidget);
  });
}

class _TestClientTripsOverviewController extends ClientTripsOverviewController {
  _TestClientTripsOverviewController(ClientTripsOverviewState initialState)
    : super(
        _FakeGetClientTripsPage(),
        const BuildClientTripOverview(BuildClientTripSummary()),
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
  Future<void> loadMore() async {}

  @override
  Future<void> updateStatus(ClientTripStatus? status) async {}

  @override
  Future<void> updateSearchQuery(String query) async {}

  @override
  Future<void> updateSortOrder(SortOrder sortOrder) async {}

  @override
  Future<void> updateDateRange(TripDateRange? range) async {}

  @override
  Future<void> resetFilters() async {}
}

class _FakeGetClientTripsPage extends GetClientTripsPage {
  _FakeGetClientTripsPage() : super(_FakeTripRepository());

  @override
  Future<TripListPage> call({
    required String clientId,
    ClientTripFilter? filter,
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

class _FakeTripRepository implements TripRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepository implements AuthRepository {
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
