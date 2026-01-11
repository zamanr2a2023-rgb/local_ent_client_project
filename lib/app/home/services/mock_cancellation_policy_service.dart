import 'dart:developer';

import '../../../features/home/domain/entities/trip_preview.dart';
import '../controller/home_trip_controller.dart';

class MockCancellationPolicyService implements CancellationPolicyService {
  const MockCancellationPolicyService({
    this.freeCancellationWindow = const Duration(minutes: 2),
  });

  final Duration freeCancellationWindow;

  @override
  Future<HomeTripCancellationPolicy> fetchPolicy() async {
    log(
      'MockCancellationPolicyService: fetching cancellation policy.',
      name: 'MockCancellationPolicyService',
    );
    return HomeTripCancellationPolicy(
      freeCancellationWindow: freeCancellationWindow,
    );
  }
}
