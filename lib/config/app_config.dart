// TraceX — App Configuration
//
// This file centralizes all configurable values for the template.
// Buyers should update these values to match their project requirements.

class AppConfig {
  AppConfig._(); // Prevent instantiation

  // ─── API Keys ─────────────────────────────────────────────────────────────────
  /// OpenRouteService API Key.
  /// Get your free key at: https://openrouteservice.org/dev/#/signup
  static const String orsApiKey = 'YOUR_ORS_API_KEY';

  // ─── App Identity ─────────────────────────────────────────────────────────────
  static const String appName = 'TraceX';
  static const String appVersion = '1.0.0';
  static const String packageName = 'com.tracex.app';

  // ─── Default Map Settings ─────────────────────────────────────────────────────
  /// Default center location when device GPS is unavailable.
  /// Change these to your preferred default location.
  static const double defaultLatitude = 51.509364; // London
  static const double defaultLongitude = -0.128928;
  static const double defaultZoom = 13.0;

  // ─── Map Tile Provider ────────────────────────────────────────────────────────
  /// OpenStreetMap tile URL template. You can swap this with any
  /// compatible tile server (e.g., Mapbox, Stadia Maps).
  static const String tileUrlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // ─── ORS Settings ─────────────────────────────────────────────────────────────
  static const String orsBaseUrl = 'https://api.openrouteservice.org';
  static const String defaultVehicleProfile = 'driving-car';
}
