import 'package:latlong2/latlong.dart';

/// Sample route data for demo purposes.
/// Uses notable London landmarks so buyers can see the app working immediately.
class SampleRoutes {
  SampleRoutes._();

  /// London landmarks sample route.
  /// Each entry is a [LatLng] with a label for display purposes.
  static final List<SampleWaypoint> londonLandmarks = [
    SampleWaypoint(
      label: 'Big Ben',
      location: LatLng(51.5007, -0.1246),
    ),
    SampleWaypoint(
      label: 'Tower Bridge',
      location: LatLng(51.5055, -0.0754),
    ),
    SampleWaypoint(
      label: 'London Eye',
      location: LatLng(51.5033, -0.1195),
    ),
    SampleWaypoint(
      label: 'Buckingham Palace',
      location: LatLng(51.5014, -0.1419),
    ),
    SampleWaypoint(
      label: 'British Museum',
      location: LatLng(51.5194, -0.1270),
    ),
    SampleWaypoint(
      label: 'St Paul\'s Cathedral',
      location: LatLng(51.5138, -0.0984),
    ),
  ];
}

/// A named waypoint for sample/demo data.
class SampleWaypoint {
  final String label;
  final LatLng location;

  const SampleWaypoint({
    required this.label,
    required this.location,
  });
}
