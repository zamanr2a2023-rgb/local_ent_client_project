import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:local_transport/features/trip_packages/application/providers/trip_package_domain_providers.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure.dart';
import 'package:local_transport/features/trip_packages/presentation/screens/client_trip_package_detail_screen.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../test_support/fakes/fake_trip_package_repository.dart';
import '../../../../test_support/fixtures/test_trip_package_factory.dart';
import '../../../../test_support/http/fake_image_http_client.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  testWidgets(
    'keeps the booking CTA visible while the user switches departures',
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
          seatsBooked: 2,
        ),
        buildTestTripPackageDeparture(
          id: 'departure-2',
          packageId: package.id,
          slotId: 'afternoon',
          slotLabel: 'Tarde',
          startsAt: DateTime(2026, 4, 4, 15),
          seatsBooked: 5,
        ),
      ];
      final repository = FakeTripPackageRepository(
        packagesById: <String, TripPackage?>{package.id: package},
        clientDeparturesByPackage: <String, List<TripPackageDeparture>>{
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
              home: ClientTripPackageDetailScreen(packageId: package.id),
            ),
          ),
        );

        await tester.pumpAndSettle();

        final bookingBar = find.byKey(
          const Key('client_trip_package_booking_bar'),
        );
        expect(bookingBar, findsOneWidget);
        expect(
          find.descendant(
            of: bookingBar,
            matching: find.textContaining('Manha'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: bookingBar,
            matching: find.text('Reservar 1 lugar'),
          ),
          findsOneWidget,
        );

        final secondDepartureLabel = find.text('Tarde');
        await tester.scrollUntilVisible(secondDepartureLabel, 200);
        await tester.tap(secondDepartureLabel.first);
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: bookingBar,
            matching: find.textContaining('Tarde'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: bookingBar,
            matching: find.textContaining('5 lugares restantes'),
          ),
          findsOneWidget,
        );
      }, createHttpClient: (_) => FakeImageHttpClient());
    },
  );
}
