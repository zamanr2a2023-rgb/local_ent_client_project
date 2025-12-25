import 'dart:developer';

import '../../domain/entities/ride_option.dart';
import '../../domain/repositories/ride_options_repository.dart';
import '../datasources/local_ride_options_data_source.dart';

class RideOptionsRepositoryFakeImpl implements RideOptionsRepository {
  RideOptionsRepositoryFakeImpl(this._dataSource);

  final LocalRideOptionsDataSource _dataSource;

  @override
  Future<List<RideOption>> getRideOptions() async {
    log('Fetching ride options.', name: 'RideOptionsRepository');
    return _dataSource.loadRideOptions();
  }
}
