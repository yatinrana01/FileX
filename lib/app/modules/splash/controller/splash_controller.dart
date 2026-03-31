import 'dart:io';
import 'dart:developer' as developer;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../home/controller/home_controller.dart';
import '../../home/view/home_view.dart';

class SplashController extends GetxController {
  Future<void> _requestFsPermission() async {
    if (Platform.isAndroid) {
      developer.log('🔐 [PERMISSIONS] Requesting Android permissions...');
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      developer.log('📱 [PERMISSIONS] Android SDK Version: $sdkInt');

      // For Android 13+ (API 33+): Request specific media permissions
      if (sdkInt >= 33) {
        developer.log('📸 [PERMISSIONS] Android 13+ detected - Requesting media permissions (photos, videos, audio)');
        final mediaPermissions = <Permission>[
          Permission.photos,
          Permission.videos,
          Permission.audio,
          Permission.manageExternalStorage,
        ];
        final statuses = await mediaPermissions.request();
        developer.log('📊 [PERMISSIONS] Android 13+ Response: $statuses');
        _handlePermissions(statuses);
      }
      // For Android 11-12 (API 30-32): Request MANAGE_EXTERNAL_STORAGE
      else if (sdkInt >= 30) {
        developer.log('📂 [PERMISSIONS] Android 11-12 detected - Requesting MANAGE_EXTERNAL_STORAGE');
        final status = await Permission.manageExternalStorage.request();
        developer.log('📊 [PERMISSIONS] MANAGE_EXTERNAL_STORAGE response: $status');
        if (status.isDenied) {
          developer.log('⚠️ [PERMISSIONS] MANAGE_EXTERNAL_STORAGE denied, trying storage fallback...');
          final fallbackStatus = await Permission.storage.request();
          developer.log('📊 [PERMISSIONS] Storage fallback response: $fallbackStatus');
          if (fallbackStatus.isPermanentlyDenied) {
            developer.log('❌ [PERMISSIONS] Storage permanently denied');
            _showPermissionDeniedDialog();
          }
        } else if (status.isPermanentlyDenied) {
          developer.log('❌ [PERMISSIONS] MANAGE_EXTERNAL_STORAGE permanently denied');
          _showPermissionDeniedDialog();
        } else {
          developer.log('✅ [PERMISSIONS] MANAGE_EXTERNAL_STORAGE granted');
        }
      }
      // For older Android (API < 30): Request standard storage permissions
      else {
        developer.log('💾 [PERMISSIONS] Android 10 or older detected - Requesting storage permissions');
        final status = await Permission.storage.request();
        developer.log('📊 [PERMISSIONS] Storage response: $status');
        if (status.isPermanentlyDenied) {
          developer.log('❌ [PERMISSIONS] Storage permanently denied');
          _showPermissionDeniedDialog();
        } else {
          developer.log('✅ [PERMISSIONS] Storage granted');
        }
      }
    } else if (Platform.isIOS) {
      developer.log('🍎 [PERMISSIONS] iOS detected - Requesting photos permission');
      final status = await Permission.photos.request();
      developer.log('📊 [PERMISSIONS] iOS Photos response: $status');
    }
  }

  void _handlePermissions(Map<Permission, PermissionStatus> statuses) {
    final deniedPermissions = statuses.entries
        .where((entry) => entry.value.isDenied || entry.value.isPermanentlyDenied)
        .map((entry) => entry.key.toString())
        .toList();

    if (deniedPermissions.isNotEmpty) {
      developer.log('⚠️ [PERMISSIONS] Denied permissions: $deniedPermissions');
      if (statuses.values.every((status) => status.isPermanentlyDenied)) {
        developer.log('❌ [PERMISSIONS] All permissions permanently denied');
        _showPermissionDeniedDialog();
      }
    } else {
      developer.log('✅ [PERMISSIONS] All permissions granted');
    }
  }

  void _showPermissionDeniedDialog() {
    developer.log('🗨️ [PERMISSIONS] Showing permission denial dialog');
    Get.snackbar(
      'Permissions Required',
      'Storage permissions are required to access files. Please enable them in settings.',
      duration: const Duration(seconds: 4),
      mainButton: TextButton(
        onPressed: () {
          developer.log('📱 [PERMISSIONS] User clicked settings button');
          openAppSettings();
        },
        child: const Text('Settings'),
      ),
    );
  }

  Future<void> _goHome() async {
    developer.log('🏠 [NAV] Navigating to home...');
    if (!Get.isRegistered<HomeController>()) {
      developer.log('📝 [NAV] Registering HomeController');
      Get.put<HomeController>(HomeController(), permanent: true);
    }

    developer.log('➡️ [NAV] Pushing HomeView');
    Get.offAll(() => const HomeView());
  }

  @override
  void onInit() {
    developer.log('🌟 [SPLASH_CONTROLLER] Initializing SplashController');
    super.onInit();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      developer.log('⏳ [BOOTSTRAP] Starting bootstrap sequence...');
      await Future.delayed(const Duration(milliseconds: 500));
      developer.log('⏳ [BOOTSTRAP] Requesting permissions...');
      await _requestFsPermission();
      developer.log('⏳ [BOOTSTRAP] Waiting before navigation...');
      await Future.delayed(const Duration(seconds: 1));
      developer.log('✅ [BOOTSTRAP] Bootstrap complete');
    } catch (e) {
      developer.log('❌ [BOOTSTRAP] Bootstrap error: $e');
      Get.snackbar('Permission request failed', e.toString());
    } finally {
      await _goHome();
    }
  }
}
