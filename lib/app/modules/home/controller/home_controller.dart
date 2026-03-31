import 'dart:developer' as developer;
import 'dart:io';

import 'package:get/get.dart';
import 'package:cross_file/cross_file.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/models/file_item.dart';
import '../../../data/services/file_system_service.dart';

class HomeController extends GetxController {
  final FileSystemService _fs = FileSystemService();

  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxBool isIndexing = false.obs;
  final RxBool isGrid = false.obs;
  final RxString query = ''.obs;

  final RxString currentPath = ''.obs;
  final RxList<String> pathStack = <String>[].obs;
  final RxList<FileItem> items = <FileItem>[].obs;
  final RxList<FileItem> indexed = <FileItem>[].obs;
  final RxList<FileItem> recents = <FileItem>[].obs;
  final RxMap<String, String> commonDirs = <String, String>{}.obs;

  @override
  void onInit() {
    developer.log('🏠 [HOME_CONTROLLER] Initializing...');
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    try {
      developer.log('📂 [HOME_CONTROLLER] Starting initialization');
      isLoading.value = true;
      error.value = '';
      
      // Load common directories
      final dirs = await _fs.getCommonDirectories();
      commonDirs.addAll(dirs);
      developer.log('📌 [HOME_CONTROLLER] Found ${dirs.length} common directories');
      
      final dir = await _fs.getInitialDirectory();
      developer.log('📂 [HOME_CONTROLLER] Initial directory: ${dir.path}');
      await openRoot(dir.path);
      _startIndex(dir.path);
      developer.log('✅ [HOME_CONTROLLER] Initialization complete');
    } catch (e) {
      developer.log('❌ [HOME_CONTROLLER] Error: $e');
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshCurrent() async {
    developer.log('🔄 [HOME_CONTROLLER] Refreshing current path: ${currentPath.value}');
    final path = currentPath.value;
    if (path.isEmpty) return;
    await _openPathInternal(path, pushToStack: false);
  }

  void toggleLayout() {
    developer.log('🎛️ [HOME_CONTROLLER] Toggling layout: Grid = ${!isGrid.value}');
    isGrid.value = !isGrid.value;
  }

  void updateQuery(String value) {
    developer.log('🔍 [HOME_CONTROLLER] Search query updated: "$value"');
    query.value = value;
  }

  Future<void> openRoot(String path) async {
    developer.log('🧭 [HOME_CONTROLLER] Opening root: $path');
    pathStack
      ..clear()
      ..add(path);
    await _openPathInternal(path, pushToStack: false);
  }

  Future<void> openPath(String path) async {
    await _openPathInternal(path, pushToStack: true);
  }

  Future<void> _openPathInternal(String path, {required bool pushToStack}) async {
    developer.log('📂 [HOME_CONTROLLER] Opening path: $path');
    try {
      isLoading.value = true;
      error.value = '';

      final dir = Directory(path);
      if (!await dir.exists()) {
        developer.log('❌ [HOME_CONTROLLER] Directory not found: $path');
        error.value = 'Directory not found';
        return;
      }

      final listed = await _fs.listDirectory(path);
      developer.log('📊 [HOME_CONTROLLER] Found ${listed.length} items in $path');
      currentPath.value = path;
      if (pushToStack) {
        if (pathStack.isEmpty || pathStack.last != path) {
          pathStack.add(path);
        }
      } else {
        if (pathStack.isEmpty) {
          pathStack.add(path);
        } else {
          pathStack[pathStack.length - 1] = path;
        }
      }
      items.assignAll(listed);
    } catch (e) {
      developer.log('❌ [HOME_CONTROLLER] Error opening path: $e');
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openItem(FileItem item) async {
    developer.log('📄 [HOME_CONTROLLER] Opening item: ${item.name} (isDir: ${item.isDirectory})');
    if (item.isDirectory) {
      await openPath(item.path);
      return;
    }
    _pushRecent(item);
    developer.log('⭐ [HOME_CONTROLLER] Added to recents: ${item.name}');
    await openWithSystem(item);
  }

  Future<bool> goBackFolder() async {
    if (pathStack.length <= 1) return false;
    pathStack.removeLast();
    final target = pathStack.last;
    developer.log('↩️ [HOME_CONTROLLER] Back to: $target');
    await _openPathInternal(target, pushToStack: false);
    return true;
  }

  Future<void> openWithSystem(FileItem item) async {
    if (item.isDirectory) return;
    try {
      final result = await OpenFilex.open(item.path);
      developer.log('📤 [HOME_CONTROLLER] OpenFile result: ${result.type} ${result.message}');
      if (result.type != ResultType.done) {
        Get.snackbar(
          'Cannot open file',
          result.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      developer.log('❌ [HOME_CONTROLLER] Failed to open file: $e');
      Get.snackbar('Cannot open file', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> shareFile(FileItem item) async {
    if (item.isDirectory) return;
    try {
      await Share.shareXFiles([XFile(item.path)], text: item.name);
    } catch (e) {
      developer.log('❌ [HOME_CONTROLLER] Failed to share file: $e');
      Get.snackbar('Cannot share file', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  List<FileItem> get visibleItems {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) {
      return items;
    }
    final filtered = items.where((f) => f.name.toLowerCase().contains(q)).toList(growable: false);
    developer.log('🔍 [HOME_CONTROLLER] Search results: ${filtered.length} items for "$q"');
    return filtered;
  }

  List<FileItem> get recentFiles => List.unmodifiable(recents);

  List<FileItem> searchInIndex(String q) {
    developer.log('🔎 [HOME_CONTROLLER] Searching index for: "$q"');
    final term = q.trim().toLowerCase();
    if (term.isEmpty) return const [];
    final results = indexed
        .where(
          (f) =>
              !f.isDirectory &&
              (f.name.toLowerCase().contains(term) || f.path.toLowerCase().contains(term)),
        )
        .take(50)
        .toList(growable: false);
    developer.log('🔎 [HOME_CONTROLLER] Index search results: ${results.length} items');
    return results;
  }

  Future<void> _startIndex(String rootPath) async {
    try {
      developer.log('🗂️ [HOME_CONTROLLER] Starting file index for: $rootPath');
      isIndexing.value = true;
      final all = await _fs.buildIndex(rootPath);
      developer.log('✅ [HOME_CONTROLLER] Index complete: ${all.length} files indexed');
      indexed.assignAll(all);
    } catch (e) {
      developer.log('❌ [HOME_CONTROLLER] Indexing error: $e');
    } finally {
      isIndexing.value = false;
    }
  }

  void _pushRecent(FileItem item) {
    if (item.isDirectory) return;
    developer.log('📌 [HOME_CONTROLLER] Storing recent: ${item.name}');
    recents.removeWhere((e) => e.path == item.path);
    recents.insert(0, item);
    if (recents.length > 10) {
      recents.removeRange(10, recents.length);
    }
  }
}

