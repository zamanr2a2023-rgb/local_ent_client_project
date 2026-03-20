import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/app/presentation/providers/display_currency_controller.dart';
import 'package:local_transport/core/domain/value_objects/money.dart';
import 'package:local_transport/features/currency/application/providers/currency_fx_domain_providers.dart';
import 'package:local_transport/features/currency/domain/entities/currency_fx_snapshot.dart';
import 'package:local_transport/core/domain/entities/share_anchor_bounds.dart';
import 'package:local_transport/core/domain/entities/sort_order.dart';
import 'package:local_transport/core/services/preferences/list_filters_preferences_service.dart';
import 'package:local_transport/features/admin/presentation/screens/admin_reports_screen.dart';
import 'package:local_transport/features/reports/application/providers/reports_domain_providers.dart';
import 'package:local_transport/features/reports/domain/entities/report_date_range.dart';
import 'package:local_transport/features/reports/domain/entities/report_csv_share_outcome.dart';
import 'package:local_transport/features/reports/domain/entities/report_debt_filter.dart';
import 'package:local_transport/features/reports/domain/entities/report_metrics.dart';
import 'package:local_transport/features/reports/domain/entities/report_query.dart';
import 'package:local_transport/features/reports/domain/entities/report_result.dart';
import 'package:local_transport/features/reports/domain/entities/report_row.dart';
import 'package:local_transport/features/reports/domain/entities/report_sort.dart';
import 'package:local_transport/features/reports/domain/entities/report_type.dart';
import 'package:local_transport/features/reports/domain/entities/reports_status.dart';
import 'package:local_transport/features/reports/domain/repositories/reports_repository.dart';
import 'package:local_transport/features/reports/domain/services/report_csv_share_service.dart';
import 'package:local_transport/features/reports/presentation/providers/reports_export_controller.dart';
import 'package:local_transport/features/reports/presentation/providers/reports_filter_controller.dart';
import 'package:local_transport/features/reports/presentation/providers/reports_filter_state.dart';
import 'package:local_transport/features/reports/presentation/providers/reports_results_provider.dart';
import 'package:local_transport/l10n/app_localizations.dart';

void main() {
  test('stores fallback CSV when native share requires fallback', () async {
    final container = _createContainer(
      reportsRepository: _FakeReportsRepository(csv: 'a;b\r\n1;2'),
      shareService: _FakeReportCsvShareService(
        outcome: ReportCsvShareOutcome.fallbackRequired,
      ),
    );
    addTearDown(container.dispose);

    await container
        .read(reportsExportControllerProvider.notifier)
        .export(
          _reportQuery(),
          locale: 'pt_PT',
        );

    final state = container.read(reportsExportControllerProvider);

    expect(state.status, ReportsExportStatus.fallbackReady);
    expect(state.fallbackCsv, 'a;b\r\n1;2');
    expect(state.hasError, isFalse);
  });

  test('marks export as error when native share fails', () async {
    final container = _createContainer(
      reportsRepository: _FakeReportsRepository(csv: 'a;b\r\n1;2'),
      shareService: _FakeReportCsvShareService(
        outcome: ReportCsvShareOutcome.failed,
      ),
    );
    addTearDown(container.dispose);

    await container
        .read(reportsExportControllerProvider.notifier)
        .export(
          _reportQuery(),
          locale: 'pt_PT',
        );

    final state = container.read(reportsExportControllerProvider);

    expect(state.status, ReportsExportStatus.error);
    expect(state.fallbackCsv, isNull);
    expect(state.hasError, isTrue);
  });

  test('clears transient state when share sheet is dismissed', () async {
    final container = _createContainer(
      reportsRepository: _FakeReportsRepository(csv: 'a;b\r\n1;2'),
      shareService: _FakeReportCsvShareService(
        outcome: ReportCsvShareOutcome.dismissed,
      ),
    );
    addTearDown(container.dispose);

    await container
        .read(reportsExportControllerProvider.notifier)
        .export(
          _reportQuery(),
          locale: 'pt_PT',
        );

    final state = container.read(reportsExportControllerProvider);

    expect(state.status, ReportsExportStatus.idle);
    expect(state.fallbackCsv, isNull);
    expect(state.hasError, isFalse);
  });

  testWidgets('renders top filter bar and opens advanced filters sheet', (
    tester,
  ) async {
    final controller = await _pumpReportsScreen(tester);

    expect(find.text('Relatórios'), findsOneWidget);
    expect(find.text('Mais filtros'), findsOneWidget);
    expect(find.text('Maior custo'), findsOneWidget);
    expect(find.text('Relatórios operacionais'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Mais filtros').first);
    await tester.pumpAndSettle();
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

  testWidgets('uses the summary tab list as the vertical scroll container', (
    tester,
  ) async {
    await _pumpReportsScreen(tester);

    final scrollable = find.byKey(
      const PageStorageKey<String>('admin-reports-summary-tab'),
    );
    final headline = find.text('Relatórios operacionais');

    expect(scrollable, findsOneWidget);

    final initialDy = tester.getTopLeft(headline).dy;

    await tester.drag(scrollable, const Offset(0, -500));
    await tester.pumpAndSettle();

    final scrolledDy = tester.getTopLeft(headline).dy;

    expect(scrolledDy, equals(initialDy));
    expect(find.text('Cliente A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disables export when there are no report rows', (tester) async {
    await _pumpReportsScreen(
      tester,
      viewport: const Size(390, 1000),
      reportResult: _reportResult(rows: const <ReportRow>[]),
    );

    final exportButtonFinder = _findExportButton();
    expect(exportButtonFinder, findsOneWidget);

    final exportButton = tester.widget<TextButton>(
      exportButtonFinder,
    );

    expect(exportButton.onPressed, isNull);
  });

  testWidgets('opens fallback dialog when native file share is unavailable', (
    tester,
  ) async {
    await _pumpReportsScreen(
      tester,
      viewport: const Size(390, 1000),
      reportsRepository: _FakeReportsRepository(csv: 'a;b\r\n1;2'),
      shareService: _FakeReportCsvShareService(
        outcome: ReportCsvShareOutcome.fallbackRequired,
      ),
    );

    await tester.tap(_findExportButton());
    await tester.pumpAndSettle();

    expect(find.text('Exportação CSV'), findsOneWidget);
    expect(find.text('a;b\r\n1;2'), findsOneWidget);
  });

  testWidgets(
    'does not open fallback dialog when share returns sharedUnknown',
    (
      tester,
    ) async {
      await _pumpReportsScreen(
        tester,
        viewport: const Size(390, 1000),
        reportsRepository: _FakeReportsRepository(csv: 'a;b\r\n1;2'),
        shareService: _FakeReportCsvShareService(
          outcome: ReportCsvShareOutcome.sharedUnknown,
        ),
      );

      await tester.tap(_findExportButton());
      await tester.pumpAndSettle();

      expect(find.text('Exportação CSV'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('disables export button while export is in progress', (
    tester,
  ) async {
    final exportCompleter = Completer<String>();

    await _pumpReportsScreen(
      tester,
      viewport: const Size(390, 1000),
      reportsRepository: _FakeReportsRepository(
        exportFuture: exportCompleter.future,
      ),
      shareService: _FakeReportCsvShareService(
        outcome: ReportCsvShareOutcome.dismissed,
      ),
    );

    await tester.tap(_findExportButton());
    await tester.pump();

    final exportButtonFinder = _findExportButton();
    expect(exportButtonFinder, findsOneWidget);

    final exportButton = tester.widget<TextButton>(
      exportButtonFinder,
    );

    expect(exportButton.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    exportCompleter.complete('a;b\r\n1;2');
    await tester.pumpAndSettle();
  });
}

Future<_TestReportsFilterController> _pumpReportsScreen(
  WidgetTester tester, {
  Size viewport = const Size(360, 640),
  ReportResult? reportResult,
  ReportsRepository? reportsRepository,
  ReportCsvShareService? shareService,
}) async {
  tester.view.physicalSize = viewport;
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
    searchText: '',
    clientSearchText: '',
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
        reportsResultsProvider.overrideWith(
          (ref) async => reportResult ?? _reportResult(),
        ),
        reportsRepositoryProvider.overrideWith((ref) {
          return reportsRepository ?? _FakeReportsRepository();
        }),
        reportCsvShareServiceProvider.overrideWith((ref) {
          return shareService ??
              _FakeReportCsvShareService(
                outcome: ReportCsvShareOutcome.dismissed,
              );
        }),
        displayCurrencyControllerProvider.overrideWith(
          _TestDisplayCurrencyController.new,
        ),
        currencyFxSnapshotProvider.overrideWith(
          (ref) => const AsyncValue.data(
            CurrencyFxSnapshot(
              config: null,
              rates: null,
              isValid: false,
              fallbackReason: CurrencyFxFallbackReason.missingConfig,
            ),
          ),
        ),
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

Finder _findExportLabel() {
  return find.text('Exportar CSV');
}

Finder _findExportButton() {
  return find.ancestor(
    of: _findExportLabel(),
    matching: find.byWidgetPredicate(
      (widget) => widget is TextButton,
      description: 'TextButton',
    ),
  );
}

ProviderContainer _createContainer({
  required ReportsRepository reportsRepository,
  required ReportCsvShareService shareService,
}) {
  return ProviderContainer(
    overrides: [
      reportsRepositoryProvider.overrideWith((ref) => reportsRepository),
      reportCsvShareServiceProvider.overrideWith((ref) => shareService),
      displayCurrencyControllerProvider.overrideWith(
        _TestDisplayCurrencyController.new,
      ),
      currencyFxSnapshotProvider.overrideWith(
        (ref) => const AsyncValue.data(
          CurrencyFxSnapshot(
            config: null,
            rates: null,
            isValid: false,
            fallbackReason: CurrencyFxFallbackReason.missingConfig,
          ),
        ),
      ),
    ],
  );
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

class _TestDisplayCurrencyController extends DisplayCurrencyController {
  @override
  Future<CurrencyCode> build() async {
    return CurrencyCode.cve;
  }
}

class _FakeReportsRepository implements ReportsRepository {
  _FakeReportsRepository({
    this.csv = 'cliente;total\r\nCliente A;5600',
    this.exportFuture,
  });

  final String csv;
  final Future<String>? exportFuture;

  @override
  Future<String> exportReportCsv(
    ReportQuery query, {
    required String locale,
    required CurrencyCode displayCurrency,
    required String? cveToEur,
    required String? cveToUsd,
  }) {
    return exportFuture ?? Future<String>.value(csv);
  }

  @override
  Future<ReportResult> fetchReport(ReportQuery query) async {
    return _reportResult();
  }

  @override
  Future<ReportsStatus> fetchStatus() async {
    return const ReportsStatus(isAvailable: true);
  }
}

class _FakeReportCsvShareService implements ReportCsvShareService {
  _FakeReportCsvShareService({required this.outcome});

  final ReportCsvShareOutcome outcome;

  @override
  Future<ReportCsvShareOutcome> shareCsv({
    required String csvContent,
    required String baseFileName,
    String? subject,
    String? text,
    ShareAnchorBounds? shareAnchorBounds,
  }) async {
    return outcome;
  }
}

ReportQuery _reportQuery() {
  return ReportQuery(
    type: ReportType.client,
    dateRange: ReportDateRange(
      start: DateTime(2026, 2, 1),
      end: DateTime(2026, 2, 28),
    ),
  );
}

ReportResult _reportResult({
  List<ReportRow> rows = const <ReportRow>[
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
}) {
  return ReportResult(
    query: ReportQuery(
      type: ReportType.client,
      dateRange: ReportDateRange(
        start: DateTime(2026, 2, 1),
        end: DateTime(2026, 2, 28),
      ),
      sort: const ReportSort(
        by: ReportSortBy.totalCost,
        order: SortOrder.descending,
      ),
    ),
    generatedAt: DateTime(2026, 2, 28, 12),
    rows: rows,
  );
}
