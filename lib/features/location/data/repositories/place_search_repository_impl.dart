import 'dart:developer';

import '../../domain/entities/place_search_response.dart';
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
  Future<PlaceSearchResponse> searchPlaces({
    required String query,
    required String locale,
  }) async {
    try {
      final remoteResults = await _remoteDataSource.searchPlaces(
        query: query,
        locale: locale,
      );
      if (remoteResults.isNotEmpty) {
        return PlaceSearchResponse(results: remoteResults);
      }
    } catch (error, stackTrace) {
      log(
        'Remote place search failed, treating as offline.',
        name: 'PlaceSearchRepositoryImpl',
        error: error,
        stackTrace: stackTrace,
      );
      return const PlaceSearchResponse(results: [], isOffline: true);
    }

    log(
      'Falling back to local place search for query="$query".',
      name: 'PlaceSearchRepositoryImpl',
    );
    final localResults = _localDataSource.searchPlaces(
      query: query,
      locale: locale,
    );
    return PlaceSearchResponse(results: localResults);
  }
}
