import 'dart:developer';

import '../../domain/entities/ride_option.dart';

class LocalRideOptionsDataSource {
  List<RideOption> loadRideOptions() {
    log('Loading local ride options.', name: 'RideOptionsDataSource');
    return const [
      RideOption(
        type: RideOptionType.basic,
        price: 6.5,
        eta: Duration(minutes: 4),
      ),
      RideOption(
        type: RideOptionType.premium,
        price: 9.8,
        eta: Duration(minutes: 3),
      ),
      RideOption(
        type: RideOptionType.shared,
        price: 4.2,
        eta: Duration(minutes: 6),
      ),
    ];
  }
}
