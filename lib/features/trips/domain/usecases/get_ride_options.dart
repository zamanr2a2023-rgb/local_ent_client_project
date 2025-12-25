import '../entities/ride_option.dart';
import '../repositories/ride_options_repository.dart';

class GetRideOptionsUseCase {
  GetRideOptionsUseCase(this._repository);

  final RideOptionsRepository _repository;

  Future<List<RideOption>> execute() {
    return _repository.getRideOptions();
  }
}
