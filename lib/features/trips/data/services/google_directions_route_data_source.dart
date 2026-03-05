import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../../../../core/localization/app_locale_runtime.dart';
import '../../domain/entities/trip_route_estimate.dart';
import '../../domain/entities/trip_route_point.dart';

class GoogleDirectionsRouteDataSource {
  GoogleDirectionsRouteDataSource({
    required http.Client client,
    required String apiKey,
    this.language,
    this.mode = 'driving',
  }) : _client = client,
       _apiKey = apiKey;

  final http.Client _client;
  final String _apiKey;
  final String? language;
  final String mode;

  Future<TripRouteEstimate> fetchRoute({
    required TripRoutePoint origin,
    required TripRoutePoint destination,
  }) async {
    if (_apiKey.isEmpty) {
      developer.log(
        'Chave da API de direções em falta.',
        name: 'GoogleDirectionsRouteDataSource',
      );
      throw Exception('Chave da API de direções em falta.');
    }
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/directions/json',
      <String, String>{
        'origin': '${origin.latitude},${origin.longitude}',
        'destination': '${destination.latitude},${destination.longitude}',
        'mode': mode,
        'language': language ?? AppLocaleRuntime.apiLanguageTag,
        'key': _apiKey,
      },
    );
    developer.log(
      'A solicitar rota de direções.',
      name: 'GoogleDirectionsRouteDataSource',
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      developer.log(
        'Erro HTTP ${response.statusCode} ao obter direções.',
        name: 'GoogleDirectionsRouteDataSource',
      );
      throw Exception('Erro ao obter direções.');
    }
    final Map<String, dynamic> payload =
        json.decode(response.body) as Map<String, dynamic>;
    if (payload['status'] != 'OK') {
      developer.log(
        'Resposta inválida do Directions API: ${payload['status']}.',
        name: 'GoogleDirectionsRouteDataSource',
      );
      throw Exception('Erro no serviço de rotas.');
    }
    final routes = payload['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) {
      developer.log(
        'Nenhuma rota disponível no Directions API.',
        name: 'GoogleDirectionsRouteDataSource',
      );
      throw Exception('Sem rotas disponíveis.');
    }
    final route = routes.first as Map<String, dynamic>;
    final legList = route['legs'] as List<dynamic>?;
    final leg = legList != null && legList.isNotEmpty
        ? legList.first as Map<String, dynamic>
        : null;
    final distanceMeters =
        (leg?['distance'] as Map<String, dynamic>?)?['value'] as num?;
    final durationSeconds =
        (leg?['duration'] as Map<String, dynamic>?)?['value'] as num?;
    if (distanceMeters == null || durationSeconds == null) {
      developer.log(
        'Distância ou duração em falta no Directions API.',
        name: 'GoogleDirectionsRouteDataSource',
      );
      throw Exception('Dados de rota incompletos.');
    }
    final polyline =
        (route['overview_polyline'] as Map<String, dynamic>?)?['points']
            as String?;
    if (polyline == null || polyline.isEmpty) {
      developer.log(
        'Geometria de rota em falta no Directions API.',
        name: 'GoogleDirectionsRouteDataSource',
      );
      throw Exception('Geometria de rota em falta.');
    }
    final points = _decodePolyline(polyline);
    if (points.isEmpty) {
      developer.log(
        'Polilinha sem pontos após decodificação.',
        name: 'GoogleDirectionsRouteDataSource',
      );
      throw Exception('Polilinha inválida.');
    }
    return TripRouteEstimate(
      distanceKm: distanceMeters / 1000,
      durationMinutes: (durationSeconds / 60).ceil(),
      polylinePoints: points,
      isFallback: false,
    );
  }

  List<TripRoutePoint> _decodePolyline(String encoded) {
    final points = <TripRoutePoint>[];
    var index = 0;
    var latitude = 0;
    var longitude = 0;
    while (index < encoded.length) {
      var result = 0;
      var shift = 0;
      int byte;
      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1f) << shift;
        shift += 5;
      } while (byte >= 0x20 && index < encoded.length);
      final deltaLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      latitude += deltaLat;
      result = 0;
      shift = 0;
      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1f) << shift;
        shift += 5;
      } while (byte >= 0x20 && index < encoded.length);
      final deltaLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      longitude += deltaLng;
      points.add(
        TripRoutePoint(
          latitude: latitude / 1e5,
          longitude: longitude / 1e5,
        ),
      );
    }
    return points;
  }
}
