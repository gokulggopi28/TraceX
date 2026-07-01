// lib/views/mapscreen_view.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import '../../../../themes/app_theme.dart';
import '../../../../themes/theme_controller.dart';
import '../controllers/app_map_controller.dart';

class MapView extends GetView<AppMapController> {
  const MapView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeCtrl = Get.find<ThemeController>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AppBar(
              title: Text(
                'route_optimizer'.tr,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                ),
              ),
              backgroundColor: isDark
                  ? const Color(0xFF0F1923).withValues(alpha: 0.8)
                  : Colors.white.withValues(alpha: 0.85),
              elevation: 0,
              actions: [
                // My Location
                _buildAppBarButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'current_location'.tr,
                  onPressed: controller.getCurrentLocation,
                  isDark: isDark,
                ),

                // More Options Menu (GPS, Theme, Sample, Clear)
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: isDark ? Colors.white70 : const Color(0xFF5F6368),
                  ),
                  tooltip: 'More Options',
                  onSelected: (value) {
                    if (value == 'gps') {
                      final newVal = !controller.useDeviceLocation.value;
                      controller.setUseDeviceLocation(newVal);
                      Get.snackbar(
                        newVal ? 'gps_enabled'.tr : 'gps_disabled'.tr,
                        newVal ? 'gps_enabled_msg'.tr : 'gps_disabled_msg'.tr,
                        snackPosition: SnackPosition.BOTTOM,
                        margin: const EdgeInsets.all(12),
                        borderRadius: 12,
                        duration: const Duration(seconds: 2),
                      );
                      if (newVal) controller.getCurrentLocation();
                    } else if (value == 'sample') {
                      controller.loadSampleRoute();
                    } else if (value == 'theme') {
                      themeCtrl.toggleTheme();
                    } else if (value == 'clear') {
                      controller.clearWaypoints();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'gps',
                      child: Row(
                        children: [
                          Icon(
                            Icons.gps_fixed_rounded,
                            color: controller.useDeviceLocation.value
                                ? (isDark ? AppTheme.accentCyan : AppTheme.primaryBlue)
                                : (isDark ? Colors.white70 : const Color(0xFF5F6368)),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'GPS Location',
                              style: TextStyle(
                                fontWeight: controller.useDeviceLocation.value
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 24,
                            width: 36,
                            child: FittedBox(
                              child: IgnorePointer(
                                child: Switch.adaptive(
                                  value: controller.useDeviceLocation.value,
                                  activeTrackColor: isDark ? AppTheme.accentCyan : AppTheme.primaryBlue,
                                  onChanged: (_) {},
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'sample',
                      child: Row(
                        children: [
                          Icon(
                            Icons.science_rounded,
                            color: isDark ? Colors.white70 : const Color(0xFF5F6368),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text('load_sample'.tr),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'theme',
                      child: Row(
                        children: [
                          Icon(
                            themeCtrl.themeIcon,
                            color: isDark ? Colors.white70 : const Color(0xFF5F6368),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(themeCtrl.isDarkMode
                              ? 'switch_light'.tr
                              : 'switch_dark'.tr),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'clear',
                      child: Row(
                        children: [
                          Icon(
                            Icons.layers_clear_rounded,
                            color: AppTheme.error,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'clear_waypoints'.tr,
                            style: const TextStyle(color: AppTheme.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Container(
            decoration: BoxDecoration(
              gradient: isDark ? AppTheme.darkGradient : null,
              color: isDark ? null : const Color(0xFFF8FAFB),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: isDark ? AppTheme.accentCyan : AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Loading...',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Container(
            decoration: BoxDecoration(
              gradient: isDark ? AppTheme.darkGradient : null,
              color: isDark ? null : const Color(0xFFF8FAFB),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline_rounded,
                        size: 48, color: AppTheme.error),
                    const SizedBox(height: 16),
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black54,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: controller.getCurrentLocation,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text('retry'.tr),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Stack(
          children: [
            // ─── Map ─────────────────────────────────────────────────
            FlutterMap(
              mapController: controller.mapController,
              options: MapOptions(
                initialCenter: controller.currentLocation.value,
                initialZoom: controller.currentZoom.value,
                onTap: (tapPosition, point) {
                  controller.addWaypoint(point);
                  Get.snackbar(
                    'waypoint_added'.tr,
                    'Lat: ${point.latitude.toStringAsFixed(5)}, Lng: ${point.longitude.toStringAsFixed(5)}',
                    snackPosition: SnackPosition.BOTTOM,
                    margin: const EdgeInsets.all(12),
                    borderRadius: 12,
                    duration: const Duration(seconds: 2),
                  );
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.tracex.app',
                ),

                // Route polyline
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: controller.optimizedRoutePoints,
                      strokeWidth: 5.0,
                      color: isDark
                          ? AppTheme.routePolyline
                          : AppTheme.primaryBlue,
                      borderStrokeWidth: 2.0,
                      borderColor: isDark
                          ? AppTheme.routePolyline.withValues(alpha: 0.3)
                          : AppTheme.primaryBlue.withValues(alpha: 0.3),
                    ),
                  ],
                ),

                // Markers
                MarkerLayer(
                  markers: [
                    // Current location pulse marker
                    if (controller.locationAvailable.value)
                      Marker(
                        point: controller.currentLocation.value,
                        width: 44,
                        height: 44,
                        child: _buildCurrentLocationMarker(),
                      ),

                    // Numbered waypoints
                    ...controller.waypoints.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final pt = entry.value;
                      return Marker(
                        point: pt,
                        width: 44,
                        height: 52,
                        child: _buildWaypointMarker(idx, pt, isDark),
                      );
                    }),
                  ],
                ),
              ],
            ),

            // ─── Route Summary Card ──────────────────────────────────
            Positioned(
              left: 16,
              right: 80,
              bottom: 24,
              child: Obx(() {
                final km = controller.totalDistanceKm.value;
                final durationSec = controller.totalDurationSec.value;
                final visible = km > 0 || durationSec > 0;
                return AnimatedSlide(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  offset: visible ? Offset.zero : const Offset(0, 1.5),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: visible ? 1.0 : 0.0,
                    child: visible
                        ? _buildRouteSummaryCard(km, durationSec, isDark)
                        : const SizedBox.shrink(),
                  ),
                );
              }),
            ),

            // ─── Waypoint Count Badge ────────────────────────────────
            Positioned(
              top: kToolbarHeight + MediaQuery.of(context).padding.top + 12,
              left: 16,
              child: Obx(() {
                final count = controller.waypoints.length;
                if (count == 0) return const SizedBox.shrink();
                return ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.15)
                              : Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.place_rounded,
                            size: 16,
                            color: AppTheme.waypointOrange,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$count ${count == 1 ? 'waypoint' : 'waypoints'}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      }),

      // ─── FABs ──────────────────────────────────────────────────────
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Optimize FAB
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              onPressed: controller.optimizeAndDraw,
              heroTag: 'optimize',
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              icon: Obx(() => controller.isOptimizing.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.alt_route_rounded)),
              label: Text(
                'optimize'.tr,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Zoom In
          FloatingActionButton.small(
            onPressed: controller.zoomIn,
            heroTag: 'zoomIn',
            child: const Icon(Icons.add_rounded),
          ),
          const SizedBox(height: 8),

          // Zoom Out
          FloatingActionButton.small(
            onPressed: controller.zoomOut,
            heroTag: 'zoomOut',
            child: const Icon(Icons.remove_rounded),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  Widget _buildAppBarButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    required bool isDark,
  }) {
    return IconButton(
      icon: Icon(icon, size: 21),
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        foregroundColor: isDark ? Colors.white70 : const Color(0xFF5F6368),
      ),
    );
  }



  Widget _buildCurrentLocationMarker() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Pulse ring
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.currentLocationRed.withValues(alpha: 0.15),
          ),
        ),
        // Inner dot
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.currentLocationRed,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppTheme.currentLocationRed.withValues(alpha: 0.4),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWaypointMarker(int idx, dynamic pt, bool isDark) {
    return GestureDetector(
      onTap: () {
        Get.defaultDialog(
          title: '${'waypoint'.tr} ${idx + 1}',
          middleText:
              'Lat: ${pt.latitude.toStringAsFixed(6)}\nLng: ${pt.longitude.toStringAsFixed(6)}',
          titleStyle: const TextStyle(fontWeight: FontWeight.w700),
          backgroundColor:
              isDark ? const Color(0xFF1E2D3D) : Colors.white,
          titlePadding: const EdgeInsets.only(top: 20),
          contentPadding: const EdgeInsets.all(16),
          actions: [
            TextButton.icon(
              onPressed: () {
                controller.removeWaypointAt(idx);
                Get.back();
              },
              icon: Icon(Icons.delete_outline_rounded,
                  size: 18, color: AppTheme.error),
              label: Text('remove'.tr,
                  style: TextStyle(color: AppTheme.error)),
            ),
            TextButton(
              onPressed: () => Get.back(),
              child: Text('close'.tr),
            ),
          ],
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '${idx + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          // Pin stem
          Container(
            width: 2,
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          // Pin shadow dot
          Container(
            width: 6,
            height: 3,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteSummaryCard(double km, int durationSec, bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF1E2D3D).withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.06),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.1),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top accent bar
              Container(
                height: 3,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Stats row
              Row(
                children: [
                  // Distance
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.straighten_rounded,
                      label: 'distance'.tr,
                      value: '${km.toStringAsFixed(2)} km',
                      color:
                          isDark ? AppTheme.accentCyan : AppTheme.primaryBlue,
                      isDark: isDark,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.08),
                  ),
                  // Duration
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.schedule_rounded,
                      label: 'duration'.tr,
                      value: durationSec > 0
                          ? controller.formatDuration(durationSec)
                          : '--:--',
                      color: AppTheme.primaryTeal,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Details button
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () => _showRouteDetails(km, durationSec, isDark),
                  icon: Icon(Icons.info_outline_rounded, size: 18),
                  label: Text('details'.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white54 : Colors.black45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showRouteDetails(double km, int durationSec, bool isDark) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2D3D) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.2)
                      : Colors.black.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'route_summary'.tr,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 16),

            // Distance detail
            _buildDetailRow(
              icon: Icons.straighten_rounded,
              label: 'distance'.tr,
              value: '${km.toStringAsFixed(3)} km',
              color: isDark ? AppTheme.accentCyan : AppTheme.primaryBlue,
              isDark: isDark,
            ),
            const SizedBox(height: 12),

            // Duration detail
            _buildDetailRow(
              icon: Icons.schedule_rounded,
              label: 'duration'.tr,
              value: durationSec > 0
                  ? controller.formatDuration(durationSec)
                  : '--:--',
              color: AppTheme.primaryTeal,
              isDark: isDark,
            ),
            const SizedBox(height: 12),

            // Waypoints count
            _buildDetailRow(
              icon: Icons.place_rounded,
              label: 'Waypoints',
              value: '${controller.waypoints.length}',
              color: AppTheme.waypointOrange,
              isDark: isDark,
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                child: Text('close'.tr),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      isDismissible: true,
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF1A1A2E),
          ),
        ),
      ],
    );
  }
}
