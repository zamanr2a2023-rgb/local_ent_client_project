import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/trip_packages/application/providers/trip_package_domain_providers.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_delete_result.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure.dart';
import 'package:local_transport/features/trip_packages/presentation/screens/trip_package_management_screen.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../test_support/fakes/fake_trip_package_repository.dart';
import '../../../../test_support/fixtures/test_trip_package_factory.dart';
import '../../../../test_support/http/fake_image_http_client.dart';

void main() {
  testWidgets(
    'shows a contrast-safe package actions trigger and opens the menu',
    (tester) async {
      final package = buildTestTripPackage();
      final repository = FakeTripPackageRepository(
        managementPackages: <TripPackage>[package],
      );

      await HttpOverrides.runZoned(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              tripPackageRepositoryProvider.overrideWithValue(repository),
            ],
            child: MaterialApp(
              locale: const Locale('pt', 'PT'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const TripPackageManagementScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        final actionsButton = find.byKey(
          const ValueKey<String>('trip_package_package_actions_package-1'),
        );
        expect(actionsButton, findsOneWidget);

        await tester.tap(actionsButton);
        await tester.pumpAndSettle();

        expect(find.text('Desativar'), findsOneWidget);
        expect(find.text('Arquivar'), findsOneWidget);
        expect(find.text('Eliminar'), findsOneWidget);
      }, createHttpClient: (_) => FakeImageHttpClient());
    },
  );

  testWidgets(
    'shows a compact departure preview and opens the full management sheet on demand',
    (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final package = buildTestTripPackage();
      final departures = <TripPackageDeparture>[
        buildTestTripPackageDeparture(
          id: 'departure-1',
          packageId: package.id,
          slotId: 'morning',
          slotLabel: 'Manha',
          startsAt: DateTime(2026, 4, 4, 10),
        ),
        buildTestTripPackageDeparture(
          id: 'departure-2',
          packageId: package.id,
          slotId: 'afternoon',
          slotLabel: 'Tarde',
          startsAt: DateTime(2026, 4, 5, 10),
        ),
        buildTestTripPackageDeparture(
          id: 'departure-3',
          packageId: package.id,
          slotId: 'morning',
          slotLabel: 'Manha',
          startsAt: DateTime(2026, 4, 6, 10),
        ),
        buildTestTripPackageDeparture(
          id: 'departure-4',
          packageId: package.id,
          slotId: 'afternoon',
          slotLabel: 'Tarde',
          startsAt: DateTime(2026, 4, 7, 10),
        ),
      ];
      final repository = FakeTripPackageRepository(
        managementPackages: <TripPackage>[package],
        managementDeparturesByPackage: <String, List<TripPackageDeparture>>{
          package.id: departures,
        },
      );

      await HttpOverrides.runZoned(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              tripPackageRepositoryProvider.overrideWithValue(repository),
            ],
            child: MaterialApp(
              locale: const Locale('pt', 'PT'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const TripPackageManagementScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.textContaining('07/04/2026'), findsNothing);

        final manageButton = find.byKey(
          const ValueKey<String>('trip_package_manage_departures_package-1'),
        );
        await tester.dragUntilVisible(
          manageButton,
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await tester.tap(manageButton, warnIfMissed: false);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('trip_package_departure_management_sheet')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.textContaining('07/04/2026'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.textContaining('07/04/2026'), findsOneWidget);
      }, createHttpClient: (_) => FakeImageHttpClient());
    },
  );

  testWidgets(
    'deletes a package while preserving history and reports reconciliation totals',
    (tester) async {
      final package = buildTestTripPackage();
      final repository = FakeTripPackageRepository(
        managementPackages: <TripPackage>[package],
        deletePackageResult: const TripPackageDeleteResult(
          cancelledDeparturesCount: 2,
          refundedBookingsCount: 1,
        ),
      );

      await HttpOverrides.runZoned(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              tripPackageRepositoryProvider.overrideWithValue(repository),
            ],
            child: MaterialApp(
              locale: const Locale('pt', 'PT'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const TripPackageManagementScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(
            const ValueKey<String>('trip_package_package_actions_package-1'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Eliminar'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining(
            'As saidas futuras serao canceladas e as reservas futuras afetadas serao reembolsadas automaticamente.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Continuar'));
        await tester.pumpAndSettle();

        expect(repository.deletedPackageIds, <String>[package.id]);
        expect(
          find.text(
            'Pacote eliminado. 2 saidas futuras canceladas e 1 reserva reembolsada.',
          ),
          findsOneWidget,
        );
      }, createHttpClient: (_) => FakeImageHttpClient());
    },
  );
}
