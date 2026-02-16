import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/trip_navigation_repository.dart';
import '../repositories/trip_navigation_repository_impl.dart';

final tripNavigationRepositoryImplementationProvider =
    Provider<TripNavigationRepository>((ref) {
      return TripNavigationRepositoryImpl();
    });
