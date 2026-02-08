import '../../../../core/services/connectivity_service.dart';

class CanExecuteCriticalTripAction {
  const CanExecuteCriticalTripAction(this._connectivityService);

  final ConnectivityService _connectivityService;

  bool call() {
    return _connectivityService.isOnline;
  }
}
