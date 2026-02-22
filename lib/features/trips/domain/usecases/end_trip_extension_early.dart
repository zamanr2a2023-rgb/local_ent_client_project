import '../entities/post_charge_extension_action_result.dart';
import '../repositories/trip_repository.dart';

class EndTripExtensionEarly {
  const EndTripExtensionEarly(this._repository);

  final TripRepository _repository;

  Future<PostChargeExtensionActionResult> call({required String tripId}) {
    return _repository.endTripExtensionEarly(tripId: tripId);
  }
}
