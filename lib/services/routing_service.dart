// lib/services/routing_service.dart
import 'package:dio/dio.dart';
import '../config/app_config.dart';

class RoutingService {
  final Dio _dio;
  final String orsApiKey;

  RoutingService(this.orsApiKey)
      : _dio = Dio(BaseOptions(
          baseUrl: AppConfig.orsBaseUrl,
          headers: {
            'Authorization': orsApiKey,
            'Content-Type': 'application/json',
            'User-Agent': '${AppConfig.appName}/${AppConfig.appVersion}',
          },
        ));

  /// ORS Optimization API
  /// jobs: list of [lon, lat] pairs
  /// vehicleStart: [lon, lat]
  /// vehicleProfile: ORS profile string such as "driving-car", "driving-hgv", "cycling-regular", "foot-walking"
  /// vehicleEnd: optional [lon, lat] to set vehicle end location
  Future<Map<String, dynamic>> optimizeRoute({
    required List<List<double>> jobs,
    required List<double> vehicleStart,
    String vehicleProfile = 'driving-car',
    List<double>? vehicleEnd,
    int vehicleId = 1,
  }) async {
    final url = '/optimization';

    // Build vehicle object with optional fields
    final vehicleObj = {
      "id": vehicleId,
      "profile": vehicleProfile,
      "start": vehicleStart,
      if (vehicleEnd != null) "end": vehicleEnd,
      // you can add other vehicle constraints here later, such as "capacity", "time_window", etc.
    };

    final payload = {
      "jobs": jobs.asMap().entries.map((e) {
        return {"id": e.key + 1, "location": e.value};
      }).toList(),
      "vehicles": [vehicleObj]
    };

    try {
      // debug print if you need to inspect payload during development:
      // print('ORS optimize payload: $payload');

      final resp = await _dio.post(url, data: payload);
      return resp.data as Map<String, dynamic>;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      throw Exception('ORS optimize error: $status — $data');
    }
  }

  /// ORS Directions (optional) — to get turn-by-turn for a given ordered list of coords
  Future<Map<String, dynamic>> getDirections({
    required List<List<double>> coordinates, // [[lon,lat], ...]
  }) async {
    final url = '/v2/directions/driving-car/geojson';
    final payload = {"coordinates": coordinates};
    try {
      final resp = await _dio.post(url, data: payload);
      return resp.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception('ORS directions error: ${e.response?.statusCode} ${e.response?.data}');
    }
  }
}
