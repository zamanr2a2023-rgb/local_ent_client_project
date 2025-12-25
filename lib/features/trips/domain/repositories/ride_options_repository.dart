import '../entities/ride_option.dart';

abstract class RideOptionsRepository {
  Future<List<RideOption>> getRideOptions();
}
