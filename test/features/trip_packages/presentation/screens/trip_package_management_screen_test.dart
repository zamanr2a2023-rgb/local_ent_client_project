import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/trip_packages/application/providers/trip_package_domain_providers.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure.dart';
import 'package:local_transport/features/trip_packages/presentation/screens/trip_package_management_screen.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../test_support/fakes/fake_trip_package_repository.dart';
import '../../../../test_support/fixtures/test_trip_package_factory.dart';
import '../../../../test_support/http/fake_image_http_client.dart';

void main() {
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
}
