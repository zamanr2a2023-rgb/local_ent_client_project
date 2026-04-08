import '../entities/trip_package.dart';
import '../entities/trip_package_booking.dart';
import '../entities/trip_package_booking_request.dart';
import '../entities/trip_package_delete_result.dart';
import '../entities/trip_package_draft.dart';

abstract class TripPackageRepository {
  Stream<List<TripPackage>> watchManagementPackages();
  Stream<List<TripPackage>> watchActivePackages();
  Stream<TripPackage?> watchPackage(String packageId);
  Stream<List<TripPackageBooking>> watchOpsQueueBookings();
  Stream<List<TripPackageBooking>> watchClientBookings(String clientId);
  Stream<TripPackageBooking?> watchBooking(String bookingId);
  Future<String> savePackage(TripPackageDraft draft);
  Future<void> archivePackage(String packageId);
  Future<TripPackageDeleteResult> deletePackage(String packageId);
  Future<String> confirmBooking(TripPackageBookingRequest request);
  Future<void> approveBooking(String bookingId);
  Future<void> rejectBooking({
    required String bookingId,
    required String reason,
  });
  Future<void> cancelBooking(String bookingId);
}
