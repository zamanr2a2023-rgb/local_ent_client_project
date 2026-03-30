import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firebase_storage_service_provider.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../../../core/data/media/providers/image_compression_service_provider.dart';
import '../../domain/repositories/trip_package_repository.dart';
import '../mappers/trip_package_booking_firestore_mapper.dart';
import '../mappers/trip_package_firestore_mapper.dart';
import '../repositories/trip_package_repository_impl.dart';

final tripPackageRepositoryImplementationProvider =
    Provider<TripPackageRepository>((ref) {
      final packageMapper = const TripPackageFirestoreMapper();
      return TripPackageRepositoryImpl(
        firestoreService: ref.watch(firestoreServiceProvider),
        functionsService: ref.watch(functionsServiceProvider),
        storageService: ref.watch(firebaseStorageServiceProvider),
        compressionService: ref.watch(imageCompressionServiceProvider),
        packageMapper: packageMapper,
        bookingMapper: TripPackageBookingFirestoreMapper(
          packageMapper: packageMapper,
        ),
      );
    });
