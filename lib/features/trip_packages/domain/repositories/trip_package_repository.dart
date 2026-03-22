import '../entities/trip_package.dart';
import '../entities/trip_package_booking.dart';
import '../entities/trip_package_booking_leg.dart';
import '../entities/trip_package_booking_request.dart';
import '../entities/trip_package_draft.dart';

abstract class TripPackageRepository {
  Stream<List<TripPackage>> watchManagementPackages();
  Stream<List<TripPackage>> watchActivePackages();
  Stream<TripPackage?> watchPackage(String packageId);
  Stream<List<TripPackageBooking>> watchClientBookings(String clientId);
  Stream<TripPackageBooking?> watchBooking(String bookingId);
  Stream<List<TripPackageBookingLeg>> watchBookingLegs(String bookingId);
  Future<void> savePackage(TripPackageDraft draft);
  Future<String> confirmBooking(TripPackageBookingRequest request);
  Future<void> cancelBooking(String bookingId);
  Future<void> cancelReturnLeg(String bookingId);
}
