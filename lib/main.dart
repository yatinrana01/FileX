import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';
import 'app/modules/splash/binding/splash_binding.dart';

void main() {
  developer.log('🚀 [MAIN] App starting...');
  runApp(const FileXApp());
}

class FileXApp extends StatelessWidget {
  const FileXApp({super.key});

  @override
  Widget build(BuildContext context) {
    developer.log('🎨 [FILEX_APP] Building GetMaterialApp with premium themes');
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FileX',
      initialRoute: AppPages.splash,
      getPages: AppPages.routes,
      initialBinding: SplashBinding(),
      // Premium light theme with refined contrast
      theme: AppTheme.lightPremium(),
      // Premium dark theme with OLED optimization
      darkTheme: AppTheme.darkOled(),
      // Uncomment to uses system theme preference
      themeMode: ThemeMode.system,
      // Alternative OLED-only theme (uncomment to use)
      // darkTheme: AppTheme.darkOled(),
      // themeMode: ThemeMode.dark,
      navigatorObservers: [
        _DebugNavigatorObserver(),
      ],
    );
  }
}

class _DebugNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    developer.log('📍 [ROUTE] Pushed: ${route.settings.name}');
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    developer.log('📍 [ROUTE] Popped: ${route.settings.name}');
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    developer.log(
        '📍 [ROUTE] Replaced: ${oldRoute?.settings.name} → ${newRoute?.settings.name}');
  }
}
