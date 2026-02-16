import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/trip_cancellation_settings_repository.dart';
import '../repositories/trip_cancellation_settings_repository_impl.dart';

final tripCancellationSettingsRepositoryImplementationProvider =
    Provider<TripCancellationSettingsRepository>((ref) {
      return TripCancellationSettingsRepositoryImpl(
        ref.watch(firestoreServiceProvider),
      );
    });
