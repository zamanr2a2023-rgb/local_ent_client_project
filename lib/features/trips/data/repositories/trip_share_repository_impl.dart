import 'dart:developer';

import '../../domain/repositories/trip_share_repository.dart';
import '../datasources/trip_share_data_source.dart';

class TripShareRepositoryImpl implements TripShareRepository {
  TripShareRepositoryImpl(this._dataSource);

  final TripShareDataSource _dataSource;

  @override
  Future<void> shareEta({
    required String message,
    String? subject,
  }) async {
    log(
      'TripShareRepositoryImpl: sharing ETA message.',
      name: 'TripShareRepositoryImpl',
    );
    await _dataSource.shareText(text: message, subject: subject);
  }
}
