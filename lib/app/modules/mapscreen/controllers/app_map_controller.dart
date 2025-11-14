// lib/controllers/app_map_controller.dart
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../services/routing_service.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:flutter_map/flutter_map.dart';

class AppMapController extends GetxController {
  // Loading / errors
  var isLoading = true.obs;
  var errorMessage = ''.obs;

  // Map state
  var currentLocation = LatLng(0, 0).obs;
  var currentZoom = 13.0.obs;
  final Location _location = Location();

  // Waypoints & route
  var waypoints = <LatLng>[].obs;
  var optimizedRoutePoints = <LatLng>[].obs;
  var isOptimizing = false.obs;

  // Route summary
  var totalDistanceKm = 0.0.obs; // kilometers
  var totalDurationSec = 0.obs; // seconds

  // Whether to use device GPS. If false -> app will NOT request location and will
  // use first waypoint (if available) or default location as route start.
  var useDeviceLocation = true.obs;

  // Whether we actually have a valid device location (true only when getCurrentLocation succeeded)
  var locationAvailable = false.obs;

  // Map controller for moving/zooming
  final MapController mapController = MapController();

  late RoutingService routingService;

  @override
  void onInit() {
    super.onInit();
    // TODO: replace with secure retrieval of your ORS key
    routingService = RoutingService('YOUR_ORS_API_KEY');

    // try to obtain current location if user allows using device location
    if (useDeviceLocation.value) {
      getCurrentLocation();
    } else {
      _setDefaultLocation();
      locationAvailable.value = false;
    }
  }

  @override
  void onReady() {
    super.onReady();
    // Ensure initial map position after the map widget is created
    Future.delayed(const Duration(milliseconds: 300), () {
      try {
        mapController.move(currentLocation.value, currentZoom.value);
      } catch (_) {}
    });
  }

  // -----------------------
  // Location methods
  // -----------------------
  Future<void> getCurrentLocation() async {
    // Reset availability until success
    locationAvailable.value = false;

    // If user disabled device location usage, skip getting location
    if (!useDeviceLocation.value) {
      errorMessage.value = 'Device location usage disabled by user';
      locationAvailable.value = false;
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          errorMessage.value = 'Location services are disabled';
          _setDefaultLocation();
          locationAvailable.value = false;
          return;
        }
      }

      final status = await Permission.location.request();

      if (status.isGranted) {
        final locationData = await _location.getLocation();

        if (locationData.latitude != null && locationData.longitude != null) {
          currentLocation.value = LatLng(
            locationData.latitude!,
            locationData.longitude!,
          );
          // mark location available
          locationAvailable.value = true;

          // move map to current location
          try {
            mapController.move(currentLocation.value, currentZoom.value);
          } catch (_) {}
        } else {
          errorMessage.value = 'Unable to get location data';
          _setDefaultLocation();
          locationAvailable.value = false;
        }
      } else {
        // permission denied -> fallback behavior (do NOT use device location)
        errorMessage.value = 'Location permission denied';
        _setDefaultLocation();
        locationAvailable.value = false;
      }
    } catch (e) {
      errorMessage.value = 'Error getting location: $e';
      _setDefaultLocation();
      locationAvailable.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  void _setDefaultLocation() {
    currentLocation.value = LatLng(51.509364, -0.128928); // default (London)
    try {
      mapController.move(currentLocation.value, currentZoom.value);
    } catch (_) {}
  }

  void setUseDeviceLocation(bool value) {
    useDeviceLocation.value = value;
    if (value) {
      // user enabled device GPS usage -> try to get location
      getCurrentLocation();
    } else {
      // user disabled device GPS usage -> ensure we do not try to use device location
      locationAvailable.value = false;
      try {
        mapController.move(currentLocation.value, currentZoom.value);
      } catch (_) {}
    }
  }

  void zoomIn() {
    currentZoom.value = currentZoom.value + 1;
    try {
      mapController.move(currentLocation.value, currentZoom.value);
    } catch (e) {
      print('mapController.move error (zoomIn): $e');
    }
  }

  void zoomOut() {
    if (currentZoom.value > 1) {
      currentZoom.value = currentZoom.value - 1;
      try {
        mapController.move(currentLocation.value, currentZoom.value);
      } catch (e) {
        print('mapController.move error (zoomOut): $e');
      }
    }
  }

  // -----------------------
  // Waypoint management
  // -----------------------
  void addWaypoint(LatLng p) => waypoints.add(p);

  void removeWaypointAt(int idx) {
    if (idx >= 0 && idx < waypoints.length) waypoints.removeAt(idx);
  }

  void clearWaypoints() {
    waypoints.clear();
    optimizedRoutePoints.clear();
    totalDistanceKm.value = 0.0;
    totalDurationSec.value = 0;
  }

  // -----------------------
  // Polyline decode helper
  // -----------------------
  List<LatLng> decodePolyline(String encoded) {
    final polylinePoints = PolylinePoints();
    final points = polylinePoints.decodePolyline(encoded);
    return points.map((p) => LatLng(p.latitude, p.longitude)).toList();
  }

  // -----------------------
  // Distance & duration helpers
  // -----------------------
  double computeTotalDistanceKm(List<LatLng> points) {
    if (points.length < 2) return 0.0;
    final Distance dist = Distance();
    double meters = 0.0;
    for (int i = 0; i < points.length - 1; i++) {
      meters += dist.distance(points[i], points[i + 1]);
    }
    return meters / 1000.0;
  }

  String formatDuration(int seconds) {
    if (seconds <= 0) return '--:--';
    final dur = Duration(seconds: seconds);
    String two(int n) => n.toString().padLeft(2, '0');
    if (dur.inHours > 0) {
      return '${two(dur.inHours)}:${two(dur.inMinutes.remainder(60))}:${two(dur.inSeconds.remainder(60))}';
    } else {
      return '${two(dur.inMinutes)}:${two(dur.inSeconds.remainder(60))}';
    }
  }

  // -----------------------
  // Helper: decide the route start (lon, lat)
  // -----------------------
  List<double> _getStartLonLat() {
    List<double> toLonLat(LatLng p) => [p.longitude, p.latitude];

    if (useDeviceLocation.value && locationAvailable.value) {
      return toLonLat(currentLocation.value);
    }

    if (waypoints.isNotEmpty) {
      final f = waypoints.first;
      return toLonLat(f);
    }

    // fallback (should be rare)
    return toLonLat(currentLocation.value);
  }

  // -----------------------
  // Optimize & draw
  // -----------------------
  Future<void> optimizeAndDraw() async {
    if (waypoints.isEmpty) {
      Get.snackbar('No waypoints', 'Tap on map to add waypoints first.');
      return;
    }
    isOptimizing.value = true;

    try {
      final jobs = waypoints.map((w) => [w.longitude, w.latitude]).toList();

      // Determine vehicle start using helper
      final start = _getStartLonLat();

      // Notify user if we aren't using live device location
      if (!(useDeviceLocation.value && locationAvailable.value)) {
        Get.snackbar(
          'Using waypoint as start',
          'Device location unavailable; using first waypoint as route start.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      final result = await routingService.optimizeRoute(
        jobs: jobs,
        vehicleStart: start,
        vehicleProfile: 'driving-car',
      );

      // If optimization response includes route geometry, handle it
      if (result.containsKey('routes') && (result['routes'] as List).isNotEmpty) {
        final routes = result['routes'] as List<dynamic>;
        final first = routes.first as Map<String, dynamic>;

        // GeoJSON geometry
        if (first.containsKey('geometry') && first['geometry'] is Map) {
          final geometry = first['geometry'] as Map<String, dynamic>;
          if (geometry.containsKey('coordinates')) {
            final coords = geometry['coordinates'] as List<dynamic>;
            final points = coords
                .map<LatLng>((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
                .toList();
            _setRoute(points, result);
            return;
          }
        }

        // Encoded polyline string (rare)
        if (first.containsKey('geometry') && first['geometry'] is String) {
          final encoded = first['geometry'] as String;
          final points = decodePolyline(encoded);
          _setRoute(points, result);
          return;
        }
      }

      // Otherwise parse ordered stops from optimization result then request directions
      await processOptimizationResult(result);
    } catch (e) {
      print('Optimize error: $e');
      Get.snackbar('Optimize error', e.toString());
    } finally {
      isOptimizing.value = false;
    }
  }

  // sets route points and updates summary from optional ORS summary
  void _setRoute(List<LatLng> points, Map<String, dynamic>? result) {
    optimizedRoutePoints.assignAll(points);
    totalDistanceKm.value = double.parse(computeTotalDistanceKm(points).toStringAsFixed(3));

    // Prefer duration from ORS summary if available (seconds)
    if (result != null && result.containsKey('summary') && result['summary'] is Map && result['summary']['duration'] != null) {
      final sec = (result['summary']['duration'] as num).toInt();
      totalDurationSec.value = sec;
    } else {
      // if not available, leave as 0 or will be set from directions response
      totalDurationSec.value = 0;
    }
  }

  /// Parses optimization result, builds ordered coords and requests directions for geometry.
  Future<void> processOptimizationResult(Map<String, dynamic> result) async {
    try {
      List<List<double>> orderedCoords = [];

      // Try result['routes'][0]['steps']
      if (result.containsKey('routes') && (result['routes'] as List).isNotEmpty) {
        final firstRoute = (result['routes'] as List).first as Map<String, dynamic>;
        if (firstRoute.containsKey('steps')) {
          final steps = firstRoute['steps'] as List<dynamic>;
          for (final s in steps) {
            final step = s as Map<String, dynamic>;
            if (step.containsKey('location')) {
              final loc = step['location'] as List<dynamic>;
              orderedCoords.add([(loc[0] as num).toDouble(), (loc[1] as num).toDouble()]);
            }
          }
        }
      }

      // Fallback to solution.routes[].stops
      if (orderedCoords.isEmpty && result.containsKey('solution')) {
        final sol = result['solution'] as Map<String, dynamic>;
        if (sol.containsKey('routes')) {
          final solRoutes = sol['routes'] as List<dynamic>;
          if (solRoutes.isNotEmpty) {
            final solFirst = solRoutes.first as Map<String, dynamic>;
            if (solFirst.containsKey('stops')) {
              final stops = solFirst['stops'] as List<dynamic>;
              for (final s in stops) {
                final stop = s as Map<String, dynamic>;
                if (stop.containsKey('location')) {
                  final loc = stop['location'] as List<dynamic>;
                  orderedCoords.add([(loc[0] as num).toDouble(), (loc[1] as num).toDouble()]);
                } else if (stop.containsKey('job')) {
                  final jobId = stop['job'];
                  final jobs = (result['jobs'] as List<dynamic>?) ?? [];
                  final job = jobs.firstWhere((j) => j['id'] == jobId, orElse: () => null);
                  if (job != null && job['location'] != null) {
                    final loc = job['location'] as List<dynamic>;
                    orderedCoords.add([(loc[0] as num).toDouble(), (loc[1] as num).toDouble()]);
                  }
                }
              }
            }
          }
        }
      }

      if (orderedCoords.isNotEmpty) {
        final coordsForDirections = <List<double>>[];
        coordsForDirections.add(_getStartLonLat()); // use helper (first waypoint if no device location)
        coordsForDirections.addAll(orderedCoords);

        // remove consecutive duplicates
        final cleaned = <List<double>>[];
        for (final c in coordsForDirections) {
          if (cleaned.isEmpty || cleaned.last[0] != c[0] || cleaned.last[1] != c[1]) {
            cleaned.add(c);
          }
        }

        if (cleaned.length >= 2) {
          final directions = await routingService.getDirections(coordinates: cleaned);

          // Read GeoJSON geometry: features[0].geometry.coordinates -> [[lon,lat],...]
          if (directions.containsKey('features')) {
            final features = directions['features'] as List<dynamic>;
            if (features.isNotEmpty) {
              final geom = features[0]['geometry'] as Map<String, dynamic>;
              final coords = geom['coordinates'] as List<dynamic>;
              final points = coords
                  .map<LatLng>((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
                  .toList();

              // set route and compute totals
              optimizedRoutePoints.assignAll(points);
              totalDistanceKm.value = double.parse(computeTotalDistanceKm(points).toStringAsFixed(3));

              // try to read duration from properties.summary.duration if present
              final maybeProps = features[0]['properties'] as Map<String, dynamic>?;
              if (maybeProps != null && maybeProps.containsKey('summary') && maybeProps['summary'] is Map) {
                final sec = (maybeProps['summary']['duration'] as num?)?.toInt();
                if (sec != null) totalDurationSec.value = sec;
              } else if (result.containsKey('summary') && result['summary'] is Map && result['summary']['duration'] != null) {
                totalDurationSec.value = (result['summary']['duration'] as num).toInt();
              } else {
                totalDurationSec.value = 0;
              }

              return;
            }
          }

          // fallback: directions may have routes[0].geometry encoded
          if (directions.containsKey('routes')) {
            final r = directions['routes'] as List<dynamic>;
            if (r.isNotEmpty && r[0] is Map && r[0].containsKey('geometry')) {
              final enc = r[0]['geometry'] as String;
              final pts = decodePolyline(enc);
              optimizedRoutePoints.assignAll(pts);
              totalDistanceKm.value = double.parse(computeTotalDistanceKm(pts).toStringAsFixed(3));
              // attempt to read duration from routes[0].summary.duration
              final maybeSummary = (r[0] as Map<String, dynamic>)['summary'] as Map<String, dynamic>?;
              if (maybeSummary != null && maybeSummary['duration'] != null) {
                totalDurationSec.value = (maybeSummary['duration'] as num).toInt();
              } else {
                totalDurationSec.value = 0;
              }
              return;
            }
          }
        } else {
          optimizedRoutePoints.clear();
          totalDistanceKm.value = 0.0;
          totalDurationSec.value = 0;
          return;
        }
      }

      // nothing parsed => log for debugging
      print('Unable to derive route geometry from ORS optimization result: $result');
      Get.snackbar('Optimize', 'Could not obtain route geometry — check logs.');
    } catch (e) {
      print('processOptimizationResult error: $e');
      Get.snackbar('Error', e.toString());
    }
  }
  void setLocationToDubai() {
    // 1. Define Dubai's coordinates (Lat/Lon)
    final dubaiLatLng = LatLng(25.2697, 55.3095); 

    // 2. Update the observable state
    currentLocation.value = dubaiLatLng;
    currentZoom.value = 12.0; // Optionally set a good starting zoom level for a city

    // 3. Move the FlutterMap camera
    try {
      mapController.move(currentLocation.value, currentZoom.value);
      // Ensure other location states are handled
      locationAvailable.value = false;
      useDeviceLocation.value = false; // Usually, manual set means turning GPS off
      errorMessage.value = '';
      Get.snackbar('Location Changed', 'Map center set to Dubai', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      print('mapController.move error (set to Dubai): $e');
    }
  }
}
