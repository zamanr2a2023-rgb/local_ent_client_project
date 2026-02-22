import '../entities/post_charge_extension_action_result.dart';
import '../repositories/trip_repository.dart';

class CloseTripExtensionFlow {
  const CloseTripExtensionFlow(this._repository);

  final TripRepository _repository;

  Future<PostChargeExtensionActionResult> call({required String tripId}) {
    return _repository.closeTripExtensionFlow(tripId: tripId);
  }
}
