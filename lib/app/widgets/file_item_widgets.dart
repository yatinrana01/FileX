import 'package:flutter/material.dart';

import '../data/models/file_item.dart';
import '../utils/format_bytes.dart';

class FileItemTile extends StatelessWidget {
  const FileItemTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onLongPress,
  });

  final FileItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            _IconBubble(item: item),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.isDirectory ? 'Folder' : formatBytes(item.sizeBytes ?? 0),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.65),
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              item.isDirectory ? Icons.chevron_right : Icons.open_in_new,
              size: 18,
              color: scheme.onSurface.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }
}

class FileItemCard extends StatelessWidget {
  const FileItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onLongPress,
  });

  final FileItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: scheme.surface.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: _IconBubble(item: item, size: 72, iconSize: 34),
              ),
              const SizedBox(height: 12),
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              Text(
                item.isDirectory ? 'Folder' : formatBytes(item.sizeBytes ?? 0),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.65),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({
    required this.item,
    this.size = 44,
    this.iconSize = 22,
  });

  final FileItem item;
  final double size;
  final double iconSize;

  static const Map<String, Color> _fileColors = {
    // Images
    'png': Colors.orange,
    'jpg': Colors.orange,
    'jpeg': Colors.orange,
    'webp': Colors.orange,
    'gif': Colors.orange,
    'heic': Colors.orange,

    // Videos
    'mp4': Colors.red,
    'mov': Colors.red,
    'avi': Colors.red,
    'mkv': Colors.red,
    'webm': Colors.red,

    // Audio
    'mp3': Colors.purple,
    'wav': Colors.purple,
    'ogg': Colors.purple,
    'm4a': Colors.purple,
    'aac': Colors.purple,
    'flac': Colors.purple,

    // Docs
    'pdf': Colors.red,
    'doc': Colors.blue,
    'docx': Colors.blue,
    'xls': Colors.blue,
    'xlsx': Colors.blue,
    'ppt': Colors.blue,
    'pptx': Colors.blue,

    // Text
    'txt': Colors.green,
    'csv': Colors.green,
    'json': Colors.green,
    'xml': Colors.green,
    'yaml': Colors.green,
    'yml': Colors.green,

    // Archives
    'zip': Colors.amber,
    'rar': Colors.amber,
    '7z': Colors.amber,
  };

  @override
  Widget build(BuildContext context) {
    final color = _iconColor(context, item);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Icon(_icon(item), size: iconSize, color: color),
    );
  }

  static IconData _icon(FileItem item) {
    if (item.isDirectory) return Icons.folder_rounded;
    if (item.isImage) return Icons.image_rounded;
    if (item.isVideo) return Icons.videocam_rounded;
    if (item.isAudio) return Icons.music_note_rounded;
    if (item.extension.toLowerCase() == 'pdf') {
      return Icons.picture_as_pdf_rounded;
    }
    return Icons.insert_drive_file_rounded;
  }

  static Color _iconColor(BuildContext context, FileItem item) {
    final scheme = Theme.of(context).colorScheme;

    if (item.isDirectory) return scheme.primary;

    final ext = item.extension.toLowerCase();

    return _fileColors[ext] ??
        scheme.onSurface.withValues(alpha: 0.7);
  }
}

