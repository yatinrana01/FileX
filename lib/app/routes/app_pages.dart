import 'package:filex/app/modules/splash/binding/splash_binding.dart';
import 'package:filex/app/modules/splash/view/splash_view.dart';
import 'package:get/get.dart';
import '../modules/home/binding/home_binding.dart';
import '../modules/home/view/home_view.dart';
import 'app_routes.dart';

class AppPages {
  static const home = Routes.home;
  static const splash = Routes.splash;

  static final routes = <GetPage>[
    GetPage(
      name: splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
  ];
}