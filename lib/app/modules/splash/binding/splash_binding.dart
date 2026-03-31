import 'dart:developer' as developer;
import 'package:get/get.dart';
import '../controller/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    developer.log('🔗 [BINDING] Setting up SplashBinding');
    Get.put<SplashController>(
      SplashController(),
      permanent: false,
    );
    developer.log('🔗 [BINDING] SplashController instance created and registered');
  }
}