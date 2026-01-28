import '../repositories/trip_assignment_repository.dart';

class CheckDriverAvailability {
  const CheckDriverAvailability(this._assignmentRepository);

  final TripAssignmentRepository _assignmentRepository;

  Future<bool> call() {
    return _assignmentRepository.hasAvailableDrivers();
  }
}
