import 'dart:io';

class FileItem {
  FileItem({
    required this.path,
    required this.name,
    required this.type,
    required this.modifiedAt,
    required this.sizeBytes,
  });

  final String path;
  final String name;
  final FileSystemEntityType type;
  final DateTime? modifiedAt;
  final int? sizeBytes;

  bool get isDirectory => type == FileSystemEntityType.directory;

  String get extension {
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return '';
    return name.substring(dot + 1).toLowerCase();
  }

  bool get isImage => ['png', 'jpg', 'jpeg', 'webp', 'gif', 'heic'].contains(extension);
  bool get isVideo => ['mp4', 'mov', 'm4v', 'avi', 'mkv', 'webm'].contains(extension);
  bool get isAudio => ['mp3', 'wav', 'flac', 'm4a', 'aac', 'ogg'].contains(extension);
}

