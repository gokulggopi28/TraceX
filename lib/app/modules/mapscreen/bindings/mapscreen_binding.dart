import 'package:get/get.dart';

import '../controllers/app_map_controller.dart';


class MapscreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppMapController>(
      () => AppMapController(),
    );
  }
}
