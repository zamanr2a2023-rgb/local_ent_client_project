import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../application/providers/trip_package_domain_providers.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_leg.dart';

final managementTripPackagesProvider = StreamProvider<List<TripPackage>>((ref) {
  return ref.watch(tripPackageRepositoryProvider).watchManagementPackages();
});

final activeTripPackagesProvider = StreamProvider<List<TripPackage>>((ref) {
  return ref.watch(tripPackageRepositoryProvider).watchActivePackages();
});

final tripPackageProvider = StreamProvider.family<TripPackage?, String>((
  ref,
  packageId,
) {
  return ref.watch(tripPackageRepositoryProvider).watchPackage(packageId);
});

final clientTripPackageBookingsProvider =
    StreamProvider<List<TripPackageBooking>>((ref) {
      final clientId = ref.watch(getCurrentUserIdProvider)();
      if (clientId == null || clientId.trim().isEmpty) {
        return const Stream<List<TripPackageBooking>>.empty();
      }
      return ref
          .watch(tripPackageRepositoryProvider)
          .watchClientBookings(clientId.trim());
    });

final tripPackageBookingProvider =
    StreamProvider.family<TripPackageBooking?, String>((ref, bookingId) {
      return ref.watch(tripPackageRepositoryProvider).watchBooking(bookingId);
    });

final tripPackageBookingLegsProvider =
    StreamProvider.family<List<TripPackageBookingLeg>, String>((
      ref,
      bookingId,
    ) {
      return ref
          .watch(tripPackageRepositoryProvider)
          .watchBookingLegs(bookingId);
    });
