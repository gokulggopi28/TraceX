// lib/views/mapscreen_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import '../controllers/app_map_controller.dart';

class MapView extends GetView<AppMapController> {
  const MapView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text('OSM Map - Route Optimization'),
  backgroundColor: Colors.blue,
  foregroundColor: Colors.white,
  actions: [
    IconButton(
      icon: const Icon(Icons.location_city),
      onPressed: controller.setLocationToDubai, 
      tooltip: 'Set to Dubai',
    ),
    Obx(() {
      return Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.0),
            child: Icon(Icons.gps_fixed, size: 20, color: Colors.white70),
          ),
          Switch(
            value: controller.useDeviceLocation.value,
            activeColor: Colors.white,
            activeTrackColor: Colors.lightBlueAccent,
            onChanged: (v) {
              controller.setUseDeviceLocation(v);
              if (!v) {
                Get.snackbar('GPS Disabled', 'App will use the first waypoint as route start.', snackPosition: SnackPosition.BOTTOM);
              } else {
                Get.snackbar('GPS Enabled', 'App will use device location as route start.', snackPosition: SnackPosition.BOTTOM);
                // attempt to get location
                controller.getCurrentLocation();
              }
            },
          ),
          const SizedBox(width: 6),
        ],
      );
    }),

    IconButton(
      icon: const Icon(Icons.my_location),
      onPressed: controller.getCurrentLocation,
      tooltip: 'Current Location',
    ),
    IconButton(
      icon: const Icon(Icons.clear_all),
      onPressed: controller.clearWaypoints,
      tooltip: 'Clear Waypoints',
    ),
  ],
),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(controller.errorMessage.value, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: controller.getCurrentLocation, child: const Text('Retry')),
              ],
            ),
          );
        }

        return Stack(
          children: [
            FlutterMap(
               mapController: controller.mapController,
              options: MapOptions(
                center: controller.currentLocation.value,
                zoom: controller.currentZoom.value,
                onTap: (tapPosition, point) {
                  controller.addWaypoint(point);
                  Get.snackbar('Waypoint added',
                      'Lat: ${point.latitude.toStringAsFixed(5)}, Lng: ${point.longitude.toStringAsFixed(5)}',
                      snackPosition: SnackPosition.BOTTOM);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.osm_getx_map',
                ),

                // optimized route polyline
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: controller.optimizedRoutePoints,
                      strokeWidth: 5.0,
                      color: Colors.blueAccent,
                    ),
                  ],
                ),

                // markers: current location and waypoints (numbered)
                MarkerLayer(
                  markers: [
                    // Current location
                    if (controller.locationAvailable.value)
                    Marker(
                      point: controller.currentLocation.value,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
                    ),

                    // Waypoints
                    ...controller.waypoints.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final pt = entry.value;
                      return Marker(
                        point: pt,
                        width: 48,
                        height: 48,
                        child: GestureDetector(
                          onTap: () {
                            Get.defaultDialog(
                              title: 'Waypoint ${idx + 1}',
                              middleText:
                                  'Lat: ${pt.latitude.toStringAsFixed(6)}\nLng: ${pt.longitude.toStringAsFixed(6)}',
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    controller.removeWaypointAt(idx);
                                    Get.back();
                                  },
                                  child: const Text('Remove'),
                                ),
                                TextButton(onPressed: () => Get.back(), child: const Text('Close')),
                              ],
                            );
                          },
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(Icons.place, color: Colors.orange, size: 36),
                              Positioned(
                                top: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 3)],
                                  ),
                                  child: Text(
                                    '${idx + 1}',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ],
            ),

           Positioned(
  left: 16,
  right: 150,
  bottom: 30,
  child: Obx(() {
    final km = controller.totalDistanceKm.value;
    final durationSec = controller.totalDurationSec.value;
    final visible = km > 0 || durationSec > 0;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: visible ? 1.0 : 0.0,
      child: Visibility(
        visible: visible,
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: Colors.white.withOpacity(0.95),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: const [
                    Icon(Icons.map_outlined, color: Colors.blue),
                    SizedBox(width: 10),
                    Text(
                      'Route',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Distance
                Text(
                  'Distance: ${km.toStringAsFixed(2)} km',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),

                const SizedBox(height: 6),

                // Duration
                Text(
                  'Duration: ${durationSec > 0 ? controller.formatDuration(durationSec) : "--:--"}',
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),

                const SizedBox(height: 10),

            
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        Get.bottomSheet(
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            height: 180,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Route summary', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text('Distance: ${km.toStringAsFixed(3)} km'),
                                const SizedBox(height: 6),
                                Text('Duration: ${durationSec > 0 ? controller.formatDuration(durationSec) : "--:--"}'),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: () => Get.back(),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          ),
                          isDismissible: true,
                        );
                      },
                      child: const Text('Details'),
                    ),

                    const SizedBox(width: 8),
                    // Example second button (optional). Remove if not needed.
                    // TextButton(
                    //   onPressed: () {},
                    //   child: const Text('Share'),
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }),
),

          ],
        );
      }),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            onPressed: controller.optimizeAndDraw,
            heroTag: 'optimize',
            icon: Obx(() => controller.isOptimizing.value
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.alt_route)),
            label: const Text('Optimize'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            onPressed: controller.zoomIn,
            heroTag: 'zoomIn',
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            onPressed: controller.zoomOut,
            heroTag: 'zoomOut',
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}
