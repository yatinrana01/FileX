import 'dart:io';
import 'dart:isolate';
import 'dart:developer' as developer;

import 'package:path_provider/path_provider.dart';

import '../models/file_item.dart';

class FileSystemService {
  static const int _typeFile = 1;
  static const int _typeDirectory = 2;
  static const int _typeLink = 3;
  static const int _typeOther = 4;

  Future<Directory> getInitialDirectory() async {
    developer.log('📁 [FILE_SERVICE] Getting initial directory');
    
    try {
      // For Android: Try to access /storage/emulated/0 (main user storage)
      if (Platform.isAndroid) {
        final storageDir = Directory('/storage/emulated/0');
        if (await storageDir.exists()) {
          developer.log('📁 [FILE_SERVICE] Using Android main storage: /storage/emulated/0');
          return storageDir;
        }
        
        // Fallback to external storage directory
        final extDir = await getExternalStorageDirectory();
        if (extDir != null) {
          developer.log('📁 [FILE_SERVICE] Using external storage directory: ${extDir.path}');
          return extDir;
        }
      }

      if (Platform.isIOS) {
        final docDir = await getApplicationDocumentsDirectory();
        developer.log('📁 [FILE_SERVICE] Using iOS documents directory: ${docDir.path}');
        return docDir;
      }

      // Fallback to documents directory
      final docDir = await getApplicationDocumentsDirectory();
      developer.log('📁 [FILE_SERVICE] Using fallback documents directory: ${docDir.path}');
      return docDir;
    } catch (e) {
      developer.log('❌ [FILE_SERVICE] Error getting initial directory: $e');
      return await getApplicationDocumentsDirectory();
    }
  }

  Future<Map<String, String>> getCommonDirectories() async {
    developer.log('📌 [FILE_SERVICE] Getting common directories');
    final commonDirs = <String, String>{};

    try {
      if (Platform.isAndroid) {
        // Main storage paths
        final commonPaths = {
          'Downloads': '/storage/emulated/0/Download',
          'Documents': '/storage/emulated/0/Documents',
          'Pictures': '/storage/emulated/0/DCIM',
          'Videos': '/storage/emulated/0/Movies',
          'Music': '/storage/emulated/0/Music',
        };

        for (final entry in commonPaths.entries) {
          try {
            final dir = Directory(entry.value);
            if (await dir.exists()) {
              commonDirs[entry.key] = entry.value;
              developer.log('✅ [FILE_SERVICE] Found ${entry.key}: ${entry.value}');
            }
          } catch (err) {
            developer.log('⚠️ [FILE_SERVICE] Error checking ${entry.key} directory: $err');
          }
        }
      }

      if (Platform.isIOS) {
        try {
          final docDir = await getApplicationDocumentsDirectory();
          commonDirs['Documents'] = docDir.path;
          developer.log('✅ [FILE_SERVICE] Found iOS Documents: ${docDir.path}');
        } catch (err) {
          developer.log('⚠️ [FILE_SERVICE] Error getting iOS documents: $err');
        }
      }
    } catch (e) {
      developer.log('⚠️ [FILE_SERVICE] Error getting common directories: $e');
    }

    return commonDirs;
  }

  Future<List<FileItem>> listDirectory(String dirPath) async {
    developer.log('📂 [FILE_SERVICE] Listing directory: $dirPath');
    try {
      final raw = await Isolate.run<List<Map<String, Object?>>>(
        () => _listDirectorySync(dirPath),
      );

      final items = raw.map((m) {
        final typeCode = (m['type'] as int?) ?? _typeOther;
        final type = _codeToType(typeCode);
        final modifiedMs = m['modifiedMs'] as int?;

        return FileItem(
          path: (m['path'] as String?) ?? '',
          name: (m['name'] as String?) ?? '',
          type: type,
          modifiedAt: modifiedMs == null ? null : DateTime.fromMillisecondsSinceEpoch(modifiedMs),
          sizeBytes: m['sizeBytes'] as int?,
        );
      }).where((i) => i.path.isNotEmpty).toList(growable: false);

      developer.log('✅ [FILE_SERVICE] Found ${items.length} items in $dirPath');
      return items;
    } catch (e) {
      developer.log('❌ [FILE_SERVICE] Error listing directory: $e');
      rethrow;
    }
  }

  Future<List<FileItem>> buildIndex(String rootPath) async {
    developer.log('🗂️ [FILE_SERVICE] Building index for: $rootPath');
    try {
      final raw = await Isolate.run<List<Map<String, Object?>>>(
        () => _indexTreeSync(
          rootPath,
          maxEntries: 5000,
          maxDepth: 6,
        ),
      );

      final items = raw.map((m) {
        final typeCode = (m['type'] as int?) ?? _typeOther;
        final type = _codeToType(typeCode);
        final modifiedMs = m['modifiedMs'] as int?;
        return FileItem(
          path: (m['path'] as String?) ?? '',
          name: (m['name'] as String?) ?? '',
          type: type,
          modifiedAt: modifiedMs == null ? null : DateTime.fromMillisecondsSinceEpoch(modifiedMs),
          sizeBytes: m['sizeBytes'] as int?,
        );
      }).where((i) => i.path.isNotEmpty).toList(growable: false);

      developer.log('✅ [FILE_SERVICE] Index complete: ${items.length} items indexed');
      return items;
    } catch (e) {
      developer.log('❌ [FILE_SERVICE] Error building index: $e');
      return const [];
    }
  }

  static FileSystemEntityType _codeToType(int code) {
    return switch (code) {
      _typeFile => FileSystemEntityType.file,
      _typeDirectory => FileSystemEntityType.directory,
      _typeLink => FileSystemEntityType.link,
      _ => FileSystemEntityType.notFound,
    };
  }

  static int _typeToCode(FileSystemEntityType type) {
    if (type == FileSystemEntityType.file) return _typeFile;
    if (type == FileSystemEntityType.directory) return _typeDirectory;
    if (type == FileSystemEntityType.link) return _typeLink;
    return _typeOther;
  }

  static List<Map<String, Object?>> _listDirectorySync(String dirPath) {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) {
      print('❌ Directory does not exist: $dirPath');
      return const <Map<String, Object?>>[];
    }

    final entities = <FileSystemEntity>[];
    try {
      entities.addAll(dir.listSync(followLinks: false));
    } catch (e) {
      print('⚠️ Error listing directory $dirPath: $e');
      return const <Map<String, Object?>>[];
    }

    final out = <Map<String, Object?>>[];

    for (final e in entities) {
      FileStat stat;
      try {
        stat = e.statSync();
      } catch (err) {
        print('⚠️ Error stating file ${e.path}: $err');
        continue;
      }

      final segments = e.uri.pathSegments;
      final name = segments.isNotEmpty
          ? segments.lastWhere((s) => s.isNotEmpty, orElse: () => e.path)
          : e.path;

      out.add({
        'path': e.path,
        'name': name,
        'type': _typeToCode(stat.type),
        'modifiedMs': stat.modified.millisecondsSinceEpoch,
        'sizeBytes': stat.type == FileSystemEntityType.file ? stat.size : null,
      });
    }

    out.sort((a, b) {
      final aIsDir = (a['type'] as int?) == _typeDirectory;
      final bIsDir = (b['type'] as int?) == _typeDirectory;
      if (aIsDir != bIsDir) return aIsDir ? -1 : 1;

      final an = ((a['name'] as String?) ?? '').toLowerCase();
      final bn = ((b['name'] as String?) ?? '').toLowerCase();
      return an.compareTo(bn);
    });

    return out;
  }

  static List<Map<String, Object?>> _indexTreeSync(
    String rootPath, {
    required int maxEntries,
    required int maxDepth,
  }) {
    final root = Directory(rootPath);
    if (!root.existsSync()) {
      print('❌ Root directory does not exist: $rootPath');
      return const <Map<String, Object?>>[];
    }

    final out = <Map<String, Object?>>[];
    final stack = <_DirDepth>[_DirDepth(root, 0)];

    while (stack.isNotEmpty && out.length < maxEntries) {
      final cur = stack.removeLast();
      final dir = cur.dir;

      if (cur.depth > maxDepth) continue;
      
      List<FileSystemEntity> children;
      try {
        children = dir.listSync(followLinks: false);
      } catch (e) {
        print('⚠️ Error accessing directory ${dir.path}: $e');
        continue;
      }

      for (final e in children) {
        FileStat stat;
        try {
          stat = e.statSync();
        } catch (err) {
          print('⚠️ Error stating file ${e.path}: $err');
          continue;
        }

        final segments = e.uri.pathSegments;
        final name = segments.isNotEmpty
            ? segments.lastWhere((s) => s.isNotEmpty, orElse: () => e.path)
            : e.path;

        out.add({
          'path': e.path,
          'name': name,
          'type': _typeToCode(stat.type),
          'modifiedMs': stat.modified.millisecondsSinceEpoch,
          'sizeBytes': stat.type == FileSystemEntityType.file ? stat.size : null,
        });

        if (stat.type == FileSystemEntityType.directory && out.length < maxEntries) {
          if (cur.depth + 1 <= maxDepth) {
            try {
              stack.add(_DirDepth(Directory(e.path), cur.depth + 1));
            } catch (err) {
              print('⚠️ Error adding directory to stack: $err');
            }
          }
        }
      }
    }

    return out;
  }
}

class _DirDepth {
  const _DirDepth(this.dir, this.depth);
  final Directory dir;
  final int depth;
}

