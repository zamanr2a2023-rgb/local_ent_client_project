import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/app/theme/app_theme.dart';
import 'package:local_transport/core/domain/value_objects/money.dart';
import 'package:local_transport/features/trip_packages/application/providers/trip_package_domain_providers.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking_leg.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking_request.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_draft.dart';
import 'package:local_transport/features/trip_packages/domain/repositories/trip_package_repository.dart';
import 'package:local_transport/features/trip_packages/presentation/screens/client_trip_package_booking_detail_screen.dart';
import 'package:local_transport/features/trips/domain/entities/trip_location.dart';
import 'package:local_transport/features/trips/domain/entities/trip_transport_type.dart';
import 'package:local_transport/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'shows full cancel action for confirmed booking with reserved outbound',
    (tester) async {
      final repository = _FakeTripPackageRepository(
        booking: _booking(status: TripPackageBookingStatus.confirmed),
        legs: [
          _leg(
            id: 'outbound',
            legType: TripPackageLegType.outbound,
            status: TripPackageLegStatus.reserved,
          ),
        ],
      );

      await _pumpScreen(tester, repository: repository);

      expect(find.text('Cancelar pacote'), findsOneWidget);
      expect(find.text('Cancelar volta'), findsNothing);

      await tester.tap(find.text('Cancelar pacote'));
      await tester.pumpAndSettle();

      expect(repository.cancelBookingCalls, 1);
      expect(repository.cancelReturnLegCalls, 0);
    },
  );

  testWidgets(
    'shows return cancel action only after outbound completion',
    (tester) async {
      final repository = _FakeTripPackageRepository(
        booking: _booking(
          mode: TripPackageBookingMode.roundTrip,
          status: TripPackageBookingStatus.partiallyUsed,
        ),
        legs: [
          _leg(
            id: 'outbound',
            legType: TripPackageLegType.outbound,
            status: TripPackageLegStatus.completed,
          ),
          _leg(
            id: 'return',
            legType: TripPackageLegType.returnLeg,
            status: TripPackageLegStatus.reserved,
          ),
        ],
      );

      await _pumpScreen(tester, repository: repository);

      expect(find.text('Cancelar pacote'), findsNothing);
      expect(find.text('Cancelar volta'), findsOneWidget);

      await tester.tap(find.text('Cancelar volta'));
      await tester.pumpAndSettle();

      expect(repository.cancelBookingCalls, 0);
      expect(repository.cancelReturnLegCalls, 1);
    },
  );
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required _FakeTripPackageRepository repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tripPackageRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('pt', 'PT'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ClientTripPackageBookingDetailScreen(
          bookingId: 'booking_1',
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeTripPackageRepository implements TripPackageRepository {
  _FakeTripPackageRepository({
    required this.booking,
    required this.legs,
  });

  final TripPackageBooking booking;
  final List<TripPackageBookingLeg> legs;

  int cancelBookingCalls = 0;
  int cancelReturnLegCalls = 0;

  @override
  Future<void> cancelBooking(String bookingId) async {
    cancelBookingCalls += 1;
  }

  @override
  Future<void> cancelReturnLeg(String bookingId) async {
    cancelReturnLegCalls += 1;
  }

  @override
  Future<String> confirmBooking(TripPackageBookingRequest request) async {
    return 'booking_1';
  }

  @override
  Future<void> savePackage(TripPackageDraft draft) async {}

  @override
  Stream<List<TripPackage>> watchActivePackages() {
    return Stream<List<TripPackage>>.value(const []);
  }

  @override
  Stream<TripPackageBooking?> watchBooking(String bookingId) {
    return Stream<TripPackageBooking?>.value(booking);
  }

  @override
  Stream<List<TripPackageBookingLeg>> watchBookingLegs(String bookingId) {
    return Stream<List<TripPackageBookingLeg>>.value(legs);
  }

  @override
  Stream<List<TripPackageBooking>> watchClientBookings(String clientId) {
    return Stream<List<TripPackageBooking>>.value([booking]);
  }

  @override
  Stream<List<TripPackage>> watchManagementPackages() {
    return Stream<List<TripPackage>>.value(const []);
  }

  @override
  Stream<TripPackage?> watchPackage(String packageId) {
    return Stream<TripPackage?>.value(null);
  }
}

TripPackageBooking _booking({
  TripPackageBookingMode mode = TripPackageBookingMode.oneWay,
  required TripPackageBookingStatus status,
}) {
  return TripPackageBooking(
    id: 'booking_1',
    clientId: 'client_1',
    packageId: 'package_1',
    packageSnapshot: _package(),
    pickup: const TripLocation(
      latitude: 14.9,
      longitude: -23.5,
      address: 'Hotel',
    ),
    outboundPickupAt: DateTime.utc(2026, 6, 1, 10),
    returnPickupAt: mode == TripPackageBookingMode.roundTrip
        ? DateTime.utc(2026, 6, 1, 12)
        : null,
    mode: mode,
    status: status,
    refundStatus: TripPackageRefundStatus.none,
    chargedAmount: const Money(amountMinor: 4200, currency: CurrencyCode.eur),
    refundedAmount: const Money(amountMinor: 0, currency: CurrencyCode.eur),
  );
}

TripPackageBookingLeg _leg({
  required String id,
  required TripPackageLegType legType,
  required TripPackageLegStatus status,
}) {
  return TripPackageBookingLeg(
    id: id,
    legType: legType,
    status: status,
    pickupAt: DateTime.utc(
      2026,
      6,
      1,
      legType == TripPackageLegType.outbound ? 10 : 12,
    ),
    pickup: TripLocation(
      latitude: legType == TripPackageLegType.outbound ? 14.9 : 14.91,
      longitude: legType == TripPackageLegType.outbound ? -23.5 : -23.52,
      address: legType == TripPackageLegType.outbound
          ? 'Hotel'
          : 'Praia central',
    ),
    dropoff: TripLocation(
      latitude: legType == TripPackageLegType.outbound ? 14.91 : 14.9,
      longitude: legType == TripPackageLegType.outbound ? -23.52 : -23.5,
      address: legType == TripPackageLegType.outbound
          ? 'Praia central'
          : 'Hotel',
    ),
    transportType: const TripTransportType(id: 'standard', name: 'Standard'),
    assignedDriverId: 'driver_1',
    vehicleId: 'vehicle_1',
    activationAt: DateTime.utc(
      2026,
      6,
      1,
      legType == TripPackageLegType.outbound ? 9 : 11,
      45,
    ),
  );
}

TripPackage _package() {
  return const TripPackage(
    id: 'package_1',
    name: 'Pacote Praia',
    description: 'Ida e volta para a praia.',
    photoUrl: 'https://example.com/package.jpg',
    destination: TripLocation(
      latitude: 14.91,
      longitude: -23.52,
      address: 'Praia central',
    ),
    transportType: TripTransportType(id: 'standard', name: 'Standard'),
    oneWayPrice: Money(amountMinor: 2500, currency: CurrencyCode.eur),
    roundTripPrice: Money(amountMinor: 4200, currency: CurrencyCode.eur),
    isActive: true,
    minimumLeadTimeMinutes: 15,
    minimumReturnGapMinutes: 30,
    activationLeadTimeMinutes: 15,
    snapshotVersion: 1,
    checkoutCopy: 'Reserva imediata com preço fixo.',
  );
}
