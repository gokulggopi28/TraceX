# 🗺️ TraceX — Flutter Route Optimization Template

> **Production-ready Flutter template** for building route optimization apps with GetX, OpenStreetMap & OpenRouteService.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![GetX](https://img.shields.io/badge/GetX-State_Management-purple)](https://pub.dev/packages/get)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## ✨ Features

| Feature | Status |
|---------|--------|
| Flutter 3.x | ✅ |
| GetX State Management | ✅ |
| Clean MVC Architecture | ✅ |
| OpenStreetMap (Free, no billing) | ✅ |
| Route Optimization (ORS API) | ✅ |
| Turn-by-Turn Directions | ✅ |
| Live Device GPS Location | ✅ |
| Permission Handling | ✅ |
| Interactive Waypoint Management | ✅ |
| Route Distance & Duration | ✅ |
| Polyline Route Rendering | ✅ |
| GPS Toggle (Device / Manual) | ✅ |
| Zoom Controls | ✅ |
| Material 3 Design | ✅ |
| Centralized Configuration | ✅ |
| Easy Customization | ✅ |

---

## 📸 Screenshots

<!-- Add your screenshots here -->
| Home Screen | Map View | Route Optimized |
|-------------|----------|-----------------|
| ![Home](screenshots/home_screen.png) | ![Map](screenshots/map_view.png) | ![Route](screenshots/route_optimized.png) |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.x or later)
- Android Studio / VS Code
- A free [OpenRouteService API Key](https://openrouteservice.org/dev/#/signup)

### Installation

1. **Unzip** the template into your desired directory

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure your API key**
   
   Open `lib/config/app_config.dart` and replace the placeholder:
   ```dart
   static const String orsApiKey = 'YOUR_ORS_API_KEY';  // ← paste your key here
   ```

4. **Update package name** (optional)
   
   If you want to use your own package name, update these files:
   - `android/app/build.gradle` — `namespace` and `applicationId`
   - `lib/config/app_config.dart` — `packageName`

5. **Run the app**
   ```bash
   flutter run
   ```

---

## 📁 Project Structure

```
TraceX/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── config/
│   │   └── app_config.dart                # ⚙️ Centralized configuration
│   ├── app/
│   │   ├── modules/
│   │   │   ├── home/
│   │   │   │   ├── bindings/              # GetX dependency injection
│   │   │   │   ├── controllers/           # Business logic
│   │   │   │   └── views/                 # UI widgets
│   │   │   └── mapscreen/
│   │   │       ├── bindings/
│   │   │       ├── controllers/
│   │   │       │   └── app_map_controller.dart  # 🧠 Core map logic
│   │   │       └── views/
│   │   │           └── mapscreen_view.dart      # 🗺️ Map UI
│   │   └── routes/
│   │       ├── app_pages.dart             # Route definitions
│   │       └── app_routes.dart            # Route constants
│   └── services/
│       └── routing_service.dart           # 🌐 ORS API integration
├── android/
├── ios/
├── screenshots/
├── pubspec.yaml
├── CHANGELOG.md
├── LICENSE
└── README.md
```

---

## ⚙️ Configuration

All configurable values are centralized in **`lib/config/app_config.dart`**:

| Setting | Description | Default |
|---------|-------------|---------|
| `orsApiKey` | OpenRouteService API key | `YOUR_ORS_API_KEY` |
| `appName` | App display name | `TraceX` |
| `defaultLatitude` | Default map center (lat) | `51.509364` (London) |
| `defaultLongitude` | Default map center (lng) | `-0.128928` |
| `defaultZoom` | Initial map zoom level | `13.0` |
| `tileUrlTemplate` | Map tile server URL | OpenStreetMap |
| `orsBaseUrl` | ORS API base URL | `https://api.openrouteservice.org` |
| `defaultVehicleProfile` | Route profile | `driving-car` |

---

## 🧰 Tech Stack

| Technology | Purpose |
|-----------|---------|
| [Flutter](https://flutter.dev) | Cross-platform UI framework |
| [GetX](https://pub.dev/packages/get) | State management, routing, DI |
| [flutter_map](https://pub.dev/packages/flutter_map) | OpenStreetMap rendering |
| [latlong2](https://pub.dev/packages/latlong2) | Coordinate handling |
| [Dio](https://pub.dev/packages/dio) | HTTP client for API calls |
| [OpenRouteService](https://openrouteservice.org) | Route optimization API |
| [location](https://pub.dev/packages/location) | Device GPS access |
| [permission_handler](https://pub.dev/packages/permission_handler) | Runtime permissions |

---

## 🎨 Customization Guide

### Change Default Location
Edit `lib/config/app_config.dart`:
```dart
static const double defaultLatitude = 40.7128;   // New York
static const double defaultLongitude = -74.0060;
```

### Change Map Tile Provider
Swap the tile URL in `app_config.dart`:
```dart
static const String tileUrlTemplate = 'https://your-tile-server/{z}/{x}/{y}.png';
```

### Change Route Vehicle Profile
Available ORS profiles: `driving-car`, `driving-hgv`, `cycling-regular`, `foot-walking`
```dart
static const String defaultVehicleProfile = 'cycling-regular';
```

### Add New Modules
Follow the GetX pattern:
1. Create `lib/app/modules/your_module/bindings/`
2. Create `lib/app/modules/your_module/controllers/`
3. Create `lib/app/modules/your_module/views/`
4. Register in `lib/app/routes/app_pages.dart`

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

## 🤝 Support

If you have questions or need help customizing this template, feel free to reach out.

**If you found this useful, please leave a ⭐ rating on Gumroad!**
