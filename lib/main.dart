import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/modules/mapscreen/controllers/app_map_controller.dart';
import 'app/modules/mapscreen/views/mapscreen_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'OSM GetX Map',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MapView(),
      initialBinding: BindingsBuilder(() {
        Get.put(AppMapController()); 
      }),
      debugShowCheckedModeBanner: false,
    );
  }
}