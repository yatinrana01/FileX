import 'dart:developer' as developer;
import 'package:get/get.dart';

import '../controller/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    developer.log('🔗 [BINDING] Setting up HomeBinding');
    Get.lazyPut<HomeController>(() {
      developer.log('🔗 [BINDING] Creating HomeController instance');
      return HomeController();
    });
  }
}

