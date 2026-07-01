import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/routes/app_pages.dart';
import 'themes/app_theme.dart';
import 'themes/theme_controller.dart';
import 'utils/app_translations.dart';

void main() {
  runApp(const TraceXApp());
}

class TraceXApp extends StatelessWidget {
  const TraceXApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize ThemeController before app starts
    final themeCtrl = Get.put(ThemeController());

    return Obx(() => GetMaterialApp(
      title: 'TraceX',
      debugShowCheckedModeBanner: false,

      // ─── Theme System ──────────────────────────────────────────────
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeCtrl.themeMode,

      // ─── Localization ──────────────────────────────────────────────
      translations: AppTranslations(),
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),

      // ─── Routes ────────────────────────────────────────────────────
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    ));
  }
}