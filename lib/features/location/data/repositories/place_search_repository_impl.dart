import 'dart:developer';

import '../../domain/entities/place_search_result.dart';
import '../../domain/repositories/place_search_repository.dart';
import '../datasources/google_place_search_data_source.dart';
import '../datasources/local_place_search_data_source.dart';

class PlaceSearchRepositoryImpl implements PlaceSearchRepository {
  PlaceSearchRepositoryImpl({
    required GooglePlaceSearchDataSource remoteDataSource,
    required LocalPlaceSearchDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  final GooglePlaceSearchDataSource _remoteDataSource;
  final LocalPlaceSearchDataSource _localDataSource;

  @override
  Future<List<PlaceSearchResult>> searchPlaces({
    required String query,
    required String locale,
  }) async {
    final remoteResults = await _remoteDataSource.searchPlaces(
      query: query,
      locale: locale,
    );
    if (remoteResults.isNotEmpty) {
      return remoteResults;
    }

    log(
      'Falling back to local place search for query="$query".',
      name: 'PlaceSearchRepositoryImpl',
    );
    return _localDataSource.searchPlaces(query: query, locale: locale);
  }
}
