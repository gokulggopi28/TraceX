import 'package:get/get.dart';

/// GetX Translations for TraceX.
/// Supports English (en_US) and Arabic (ar_SA).
/// Add more locales by extending the [keys] map.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': _en,
        'ar_SA': _ar,
      };

  static const Map<String, String> _en = {
    // ─── General ──────────────────────────────────────────────────────────
    'app_name': 'TraceX',
    'app_tagline': 'Smart Route Optimization',
    'app_subtitle': 'Route Optimization · GetX · OpenStreetMap',

    // ─── Home Screen ──────────────────────────────────────────────────────
    'welcome': 'Welcome to TraceX',
    'open_map': 'Open Map',
    'feature_route_opt': 'Route Optimization',
    'feature_route_opt_desc': 'AI-powered optimal route calculation',
    'feature_live_gps': 'Live GPS',
    'feature_live_gps_desc': 'Real-time device location tracking',
    'feature_osm': 'OpenStreetMap',
    'feature_osm_desc': 'Free, open-source map tiles',
    'feature_getx': 'GetX Architecture',
    'feature_getx_desc': 'Clean MVC with state management',

    // ─── Map Screen ───────────────────────────────────────────────────────
    'route_optimizer': 'Route Optimizer',
    'current_location': 'Current Location',
    'clear_waypoints': 'Clear Waypoints',
    'load_sample': 'Sample',
    'optimize': 'Optimize',
    'waypoint_added': 'Waypoint added',
    'no_waypoints': 'No waypoints',
    'tap_to_add': 'Tap on map to add waypoints first.',
    'gps_disabled': 'GPS Disabled',
    'gps_disabled_msg': 'App will use the first waypoint as route start.',
    'gps_enabled': 'GPS Enabled',
    'gps_enabled_msg': 'App will use device location as route start.',
    'using_waypoint_start': 'Using waypoint as start',
    'device_location_unavailable': 'Device location unavailable; using first waypoint as route start.',

    // ─── Route Summary ────────────────────────────────────────────────────
    'route': 'Route',
    'distance': 'Distance',
    'duration': 'Duration',
    'details': 'Details',
    'route_summary': 'Route Summary',
    'close': 'Close',
    'retry': 'Retry',

    // ─── Waypoint Dialog ──────────────────────────────────────────────────
    'waypoint': 'Waypoint',
    'remove': 'Remove',

    // ─── Sample Data ──────────────────────────────────────────────────────
    'sample_loaded': 'Sample Route Loaded',
    'sample_loaded_msg': '6 London landmarks added. Tap Optimize!',

    // ─── Theme ────────────────────────────────────────────────────────────
    'switch_light': 'Switch to Light Mode',
    'switch_dark': 'Switch to Dark Mode',
  };

  static const Map<String, String> _ar = {
    // ─── General ──────────────────────────────────────────────────────────
    'app_name': 'تريس إكس',
    'app_tagline': 'تحسين المسار الذكي',
    'app_subtitle': 'تحسين المسار · GetX · خرائط مفتوحة',

    // ─── Home Screen ──────────────────────────────────────────────────────
    'welcome': 'مرحباً بك في تريس إكس',
    'open_map': 'فتح الخريطة',
    'feature_route_opt': 'تحسين المسار',
    'feature_route_opt_desc': 'حساب المسار الأمثل بالذكاء الاصطناعي',
    'feature_live_gps': 'تحديد المواقع المباشر',
    'feature_live_gps_desc': 'تتبع موقع الجهاز في الوقت الحقيقي',
    'feature_osm': 'خرائط مفتوحة المصدر',
    'feature_osm_desc': 'خرائط مجانية ومفتوحة المصدر',
    'feature_getx': 'بنية GetX',
    'feature_getx_desc': 'نمط MVC نظيف مع إدارة الحالة',

    // ─── Map Screen ───────────────────────────────────────────────────────
    'route_optimizer': 'محسّن المسار',
    'current_location': 'الموقع الحالي',
    'clear_waypoints': 'مسح النقاط',
    'load_sample': 'نموذج',
    'optimize': 'تحسين',
    'waypoint_added': 'تمت إضافة نقطة',
    'no_waypoints': 'لا توجد نقاط',
    'tap_to_add': 'انقر على الخريطة لإضافة نقاط أولاً.',
    'gps_disabled': 'تم تعطيل GPS',
    'gps_disabled_msg': 'سيستخدم التطبيق أول نقطة كبداية المسار.',
    'gps_enabled': 'تم تفعيل GPS',
    'gps_enabled_msg': 'سيستخدم التطبيق موقع الجهاز كبداية المسار.',
    'using_waypoint_start': 'استخدام نقطة كبداية',
    'device_location_unavailable': 'موقع الجهاز غير متاح؛ استخدام أول نقطة كبداية المسار.',

    // ─── Route Summary ────────────────────────────────────────────────────
    'route': 'المسار',
    'distance': 'المسافة',
    'duration': 'المدة',
    'details': 'التفاصيل',
    'route_summary': 'ملخص المسار',
    'close': 'إغلاق',
    'retry': 'إعادة المحاولة',

    // ─── Waypoint Dialog ──────────────────────────────────────────────────
    'waypoint': 'نقطة',
    'remove': 'حذف',

    // ─── Sample Data ──────────────────────────────────────────────────────
    'sample_loaded': 'تم تحميل المسار النموذجي',
    'sample_loaded_msg': 'تمت إضافة ٦ معالم لندن. انقر تحسين!',

    // ─── Theme ────────────────────────────────────────────────────────────
    'switch_light': 'التبديل إلى الوضع الفاتح',
    'switch_dark': 'التبديل إلى الوضع الداكن',
  };
}
