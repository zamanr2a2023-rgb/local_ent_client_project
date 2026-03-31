import 'dart:async';

import 'package:local_transport/features/trip_packages/domain/entities/trip_package.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_booking_request.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_delete_result.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_draft.dart';
import 'package:local_transport/features/trip_packages/domain/repositories/trip_package_repository.dart';

class FakeTripPackageRepository implements TripPackageRepository {
  FakeTripPackageRepository({
    List<TripPackage> managementPackages = const <TripPackage>[],
    List<TripPackage>? activePackages,
    Map<String, TripPackage?> packagesById = const <String, TripPackage?>{},
    Map<String, List<TripPackageDeparture>> clientDeparturesByPackage =
        const <String, List<TripPackageDeparture>>{},
    Map<String, List<TripPackageDeparture>> managementDeparturesByPackage =
        const <String, List<TripPackageDeparture>>{},
    Map<String, TripPackageBooking?> bookingsById =
        const <String, TripPackageBooking?>{},
    this.confirmBookingResult = 'booking-1',
    this.deletePackageResult = const TripPackageDeleteResult.empty(),
  }) : _managementPackages = managementPackages,
       _activePackages = activePackages ?? managementPackages,
       _packagesById = packagesById,
       _clientDeparturesByPackage = clientDeparturesByPackage,
       _managementDeparturesByPackage = managementDeparturesByPackage,
       _bookingsById = bookingsById;

  final List<TripPackage> _managementPackages;
  final List<TripPackage> _activePackages;
  final Map<String, TripPackage?> _packagesById;
  final Map<String, List<TripPackageDeparture>> _clientDeparturesByPackage;
  final Map<String, List<TripPackageDeparture>> _managementDeparturesByPackage;
  final Map<String, TripPackageBooking?> _bookingsById;
  final String confirmBookingResult;
  final TripPackageDeleteResult deletePackageResult;

  final List<TripPackageBookingRequest> confirmRequests =
      <TripPackageBookingRequest>[];
  final List<String> deletedPackageIds = <String>[];

  @override
  Stream<List<TripPackage>> watchManagementPackages() =>
      Stream<List<TripPackage>>.value(_managementPackages);

  @override
  Stream<List<TripPackage>> watchActivePackages() =>
      Stream<List<TripPackage>>.value(_activePackages);

  @override
  Stream<TripPackage?> watchPackage(String packageId) =>
      Stream<TripPackage?>.value(_packagesById[packageId]);

  @override
  Stream<TripPackageDeparture?> watchDeparture(String departureId) {
    TripPackageDeparture? departure;
    for (final departures in _clientDeparturesByPackage.values) {
      departure = departures.cast<TripPackageDeparture?>().firstWhere(
        (item) => item?.id == departureId,
        orElse: () => null,
      );
      if (departure != null) {
        break;
      }
    }
    if (departure == null) {
      for (final departures in _managementDeparturesByPackage.values) {
        departure = departures.cast<TripPackageDeparture?>().firstWhere(
          (item) => item?.id == departureId,
          orElse: () => null,
        );
        if (departure != null) {
          break;
        }
      }
    }
    return Stream<TripPackageDeparture?>.value(departure);
  }

  @override
  Stream<List<TripPackageDeparture>> watchClientDeparturesForPackage(
    String packageId,
  ) => Stream<List<TripPackageDeparture>>.value(
    _clientDeparturesByPackage[packageId] ?? const <TripPackageDeparture>[],
  );

  @override
  Stream<List<TripPackageDeparture>> watchManagementDeparturesForPackage(
    String packageId,
  ) => Stream<List<TripPackageDeparture>>.value(
    _managementDeparturesByPackage[packageId] ?? const <TripPackageDeparture>[],
  );

  @override
  Stream<List<TripPackageBooking>> watchClientBookings(String clientId) =>
      const Stream<List<TripPackageBooking>>.empty();

  @override
  Stream<TripPackageBooking?> watchBooking(String bookingId) =>
      Stream<TripPackageBooking?>.value(_bookingsById[bookingId]);

  @override
  Future<String> savePackage(TripPackageDraft draft) async =>
      draft.id ?? 'package-1';

  @override
  Future<void> archivePackage(String packageId) async {}

  @override
  Future<TripPackageDeleteResult> deletePackage(String packageId) async {
    deletedPackageIds.add(packageId);
    return deletePackageResult;
  }

  @override
  Future<void> cancelDeparture(String departureId) async {}

  @override
  Future<void> publishDepartureMeetingPoint({
    required String departureId,
    required String label,
    double? latitude,
    double? longitude,
  }) async {}

  @override
  Future<String> confirmBooking(TripPackageBookingRequest request) async {
    confirmRequests.add(request);
    return confirmBookingResult;
  }

  @override
  Future<void> cancelBooking(String bookingId) async {}
}
