import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/core/domain/entities/sort_order.dart';
import 'package:local_transport/core/services/preferences/list_filters_preferences_service.dart';
import 'package:local_transport/features/admin/presentation/screens/admin_reports_screen.dart';
import 'package:local_transport/features/reports/domain/entities/report_date_range.dart';
import 'package:local_transport/features/reports/domain/entities/report_debt_filter.dart';
import 'package:local_transport/features/reports/domain/entities/report_metrics.dart';
import 'package:local_transport/features/reports/domain/entities/report_query.dart';
import 'package:local_transport/features/reports/domain/entities/report_result.dart';
import 'package:local_transport/features/reports/domain/entities/report_row.dart';
import 'package:local_transport/features/reports/domain/entities/report_sort.dart';
import 'package:local_transport/features/reports/domain/entities/report_type.dart';
import 'package:local_transport/features/reports/presentation/providers/reports_filter_controller.dart';
import 'package:local_transport/features/reports/presentation/providers/reports_filter_state.dart';
import 'package:local_transport/features/reports/presentation/providers/reports_results_provider.dart';
import 'package:local_transport/l10n/app_localizations.dart';

void main() {
  testWidgets('renders top filter bar and opens advanced filters sheet', (
    tester,
  ) async {
    final controller = await _pumpReportsScreen(tester);

    expect(find.text('Relatórios'), findsOneWidget);
    expect(find.text('Mais filtros'), findsOneWidget);
    expect(find.text('Maior custo'), findsOneWidget);
    expect(find.text('Relatórios operacionais'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Mais filtros').first);
    await tester.pumpAndSettle();

    expect(find.text('Intervalo de datas'), findsWidgets);
    expect(find.text('Limpar'), findsOneWidget);
    expect(find.text('Aplicar'), findsOneWidget);

    await tester.tap(find.text('Limpar').first);
    await tester.pumpAndSettle();

    expect(controller.didClearFilters, isTrue);
    expect(find.text('Relatórios'), findsOneWidget);
  });

  testWidgets('uses a single vertical scroll on compact viewports', (
    tester,
  ) async {
    await _pumpReportsScreen(tester);

    final scrollable = find.byType(CustomScrollView);
    final headline = find.text('Relatórios operacionais');

    expect(scrollable, findsOneWidget);

    final initialDy = tester.getTopLeft(headline).dy;

    await tester.drag(scrollable, const Offset(0, -500));
    await tester.pumpAndSettle();

    final scrolledDy = tester.getTopLeft(headline).dy;

    expect(scrolledDy, lessThan(initialDy));
    expect(scrolledDy, lessThan(0));
    expect(find.text('Cliente A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<_TestReportsFilterController> _pumpReportsScreen(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final filterState = ReportsFilterState(
    type: ReportType.client,
    dateRange: DateTimeRange(
      start: DateTime(2026, 2, 1),
      end: DateTime(2026, 2, 28),
    ),
    debtFilter: ReportDebtFilter.all,
    driverSearchText: '',
    vehicleSearchText: '',
    sortBy: ReportSortBy.totalCost,
    sortOrder: SortOrder.descending,
  );

  final controller = _TestReportsFilterController(filterState);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reportsFilterProvider.overrideWith((ref) => controller),
        reportsResultsProvider.overrideWith((ref) async => _reportResult()),
      ],
      child: MaterialApp(
        locale: const Locale('pt', 'PT'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AdminReportsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

class _TestReportsFilterController extends ReportsFilterController {
  _TestReportsFilterController(ReportsFilterState initialState)
    : super(ListFiltersPreferencesService()) {
    state = initialState;
  }

  bool didClearFilters = false;

  @override
  Future<void> initialize() async {}

  @override
  void clearFilters() {
    didClearFilters = true;
    super.clearFilters();
  }
}

ReportResult _reportResult() {
  final query = ReportQuery(
    type: ReportType.client,
    dateRange: ReportDateRange(
      start: DateTime(2026, 2, 1),
      end: DateTime(2026, 2, 28),
    ),
    sort: const ReportSort(
      by: ReportSortBy.totalCost,
      order: SortOrder.descending,
    ),
  );

  return ReportResult(
    query: query,
    generatedAt: DateTime(2026, 2, 28, 12),
    rows: const <ReportRow>[
      ReportRow(
        label: 'Cliente A',
        metrics: ReportMetrics(
          tripCount: 4,
          totalDuration: Duration(minutes: 56),
          totalDistanceKm: 23.4,
          totalCostMinor: 5600,
          totalDebtMinor: 0,
        ),
      ),
      ReportRow(
        label: 'Cliente B',
        metrics: ReportMetrics(
          tripCount: 3,
          totalDuration: Duration(minutes: 48),
          totalDistanceKm: 18.1,
          totalCostMinor: 4200,
          totalDebtMinor: 800,
        ),
      ),
      ReportRow(
        label: 'Cliente C',
        metrics: ReportMetrics(
          tripCount: 2,
          totalDuration: Duration(minutes: 35),
          totalDistanceKm: 11.2,
          totalCostMinor: 2900,
          totalDebtMinor: 0,
        ),
      ),
      ReportRow(
        label: 'Cliente D',
        metrics: ReportMetrics(
          tripCount: 1,
          totalDuration: Duration(minutes: 22),
          totalDistanceKm: 7.5,
          totalCostMinor: 1500,
          totalDebtMinor: 200,
        ),
      ),
    ],
  );
}
