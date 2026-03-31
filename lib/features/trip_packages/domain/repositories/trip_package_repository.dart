import '../entities/trip_package.dart';
import '../entities/trip_package_booking.dart';
import '../entities/trip_package_booking_request.dart';
import '../entities/trip_package_delete_result.dart';
import '../entities/trip_package_departure.dart';
import '../entities/trip_package_draft.dart';

abstract class TripPackageRepository {
  Stream<List<TripPackage>> watchManagementPackages();
  Stream<List<TripPackage>> watchActivePackages();
  Stream<TripPackage?> watchPackage(String packageId);
  Stream<TripPackageDeparture?> watchDeparture(String departureId);
  Stream<List<TripPackageDeparture>> watchClientDeparturesForPackage(
    String packageId,
  );
  Stream<List<TripPackageDeparture>> watchManagementDeparturesForPackage(
    String packageId,
  );
  Stream<List<TripPackageBooking>> watchClientBookings(String clientId);
  Stream<TripPackageBooking?> watchBooking(String bookingId);
  Future<String> savePackage(TripPackageDraft draft);
  Future<void> archivePackage(String packageId);
  Future<TripPackageDeleteResult> deletePackage(String packageId);
  Future<void> cancelDeparture(String departureId);
  Future<void> publishDepartureMeetingPoint({
    required String departureId,
    required String label,
    double? latitude,
    double? longitude,
  });
  Future<String> confirmBooking(TripPackageBookingRequest request);
  Future<void> cancelBooking(String bookingId);
}
