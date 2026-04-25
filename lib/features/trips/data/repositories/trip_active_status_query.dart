class TripActiveStatusQuery {
  const TripActiveStatusQuery._();

  static const List<String> driverStatuses = <String>[
    'DRIVER_ACCEPTED',
    'DRIVER_EN_ROUTE',
    'DRIVER_ARRIVED',
    'IN_TRIP',
    'ARRIVED_DESTINATION',
    'EXTENSION_WINDOW',
  ];

  static const List<String> clientStatuses = <String>[
    'REQUESTED',
    'DRIVER_ASSIGNED_WAITING_ACCEPTANCE',
    'DRIVER_ACCEPTED',
    'DRIVER_EN_ROUTE',
    'DRIVER_ARRIVED',
    'IN_TRIP',
    'ARRIVED_DESTINATION',
    'EXTENSION_WINDOW',
  ];
}
