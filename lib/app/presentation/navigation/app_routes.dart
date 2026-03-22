class AppRoutes {
  const AppRoutes._();

  static const String adminAudit = '/admin/audit';
  static const String adminBalances = '/admin/balances';
  static const String adminCurrencySettings = '/admin/currency-settings';
  static const String adminEvents = '/admin/events';
  static const String adminFleet = '/admin/fleet';
  static const String adminHome = '/admin/home';
  static const String adminManagerPermissions = '/admin/manager-permissions';
  static const String adminReports = '/admin/reports';
  static const String adminTariffs = '/admin/tariffs';
  static const String adminTripPackages = '/admin/trip-packages';
  static const String adminTransportTypes = '/admin/transport-types';
  static const String adminUsers = '/admin/users';

  static const String clientDashboard = '/client/dashboard';
  static const String clientTripPackages = '/client/trip-packages';
  static const String clientReservations = '/client/reservations';
  static const String clientReservationsNew = '/client/reservations/new';
  static const String clientReservationsEdit = '/client/reservations/edit';
  static const String clientReservationsPickup = '/client/reservations/pickup';
  static const String clientReservationsDestination =
      '/client/reservations/destination';
  static const String clientReservationsTransport =
      '/client/reservations/transport';

  static const String clientTrips = '/client/trips';
  static const String clientTripCurrent = '/client/trip/current';
  static const String clientTripDestination = '/client/trip/destination';
  static const String clientTripPickup = '/client/trip/pickup';
  static const String clientTripTransport = '/client/trip/transport';
  static const String clientTripPreview = '/client/trip/preview';
  static const String clientTripConfirm = '/client/trip/confirm';
  static const String clientTripWaiting = '/client/trip/waiting';

  static const String driverDailyEvents = '/driver/daily-events';
  static const String driverHome = '/driver/home';
  static const String driverTripCurrent = '/driver/trip/current';
  static const String driverTrips = '/driver/trips';

  static const String managerHome = '/manager/home';
  static const String managerAudit = '/manager/audit';
  static const String managerTrips = '/manager/trips';
  static const String managerDrivers = '/manager/drivers';
  static const String managerEvents = '/manager/events';
  static const String managerReports = '/manager/reports';
  static const String managerTripPackages = '/manager/trip-packages';

  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String changePassword = '/change-password';
  static const String settings = '/settings';
  static const String adminSupportSettings = '/admin/support-settings';
  static const String supportRequests = '/ops/support-requests';
  static const String roleRouter = '/role-router';

  static const String _clientTripDetailPrefix = '/client/trips/';
  static const String _clientTripPackageDetailPrefix =
      '/client/trip-packages/package/';
  static const String _clientTripPackageBookingDetailPrefix =
      '/client/trip-package-bookings/';
  static const String _driverTripDetailPrefix = '/driver/trips/';
  static const String _managerTripDetailPrefix = '/manager/trips/';

  static String clientTripDetail(String tripId) =>
      '$_clientTripDetailPrefix$tripId';

  static String clientTripPackageDetail(String packageId) =>
      '$_clientTripPackageDetailPrefix$packageId';

  static String clientTripPackageBookingDetail(String bookingId) =>
      '$_clientTripPackageBookingDetailPrefix$bookingId';

  static String driverTripDetail(String tripId) =>
      '$_driverTripDetailPrefix$tripId';

  static String managerTripDetail(String tripId) =>
      '$_managerTripDetailPrefix$tripId';

  static String? parseClientTripDetail(String? routeName) =>
      _parseTripId(routeName, _clientTripDetailPrefix);

  static String? parseClientTripPackageDetail(String? routeName) =>
      _parseTripId(routeName, _clientTripPackageDetailPrefix);

  static String? parseClientTripPackageBookingDetail(String? routeName) =>
      _parseTripId(routeName, _clientTripPackageBookingDetailPrefix);

  static String? parseDriverTripDetail(String? routeName) =>
      _parseTripId(routeName, _driverTripDetailPrefix);

  static String? parseManagerTripDetail(String? routeName) =>
      _parseTripId(routeName, _managerTripDetailPrefix);

  static String? _parseTripId(String? routeName, String routePrefix) {
    if (routeName == null || !routeName.startsWith(routePrefix)) {
      return null;
    }
    final tripId = routeName.substring(routePrefix.length);
    return tripId.isEmpty ? null : tripId;
  }
}
