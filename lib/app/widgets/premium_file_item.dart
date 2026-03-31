import 'package:flutter/material.dart';

import '../data/models/file_item.dart';
import '../utils/format_bytes.dart';
import 'glass_surface.dart';

/// Premium file item tile with smooth animations
class PremiumFileItemTile extends StatefulWidget {
  const PremiumFileItemTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onLongPress,
    this.delay = Duration.zero,
  });

  final FileItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final Duration delay;

  @override
  State<PremiumFileItemTile> createState() => _PremiumFileItemTileState();
}

class _PremiumFileItemTileState extends State<PremiumFileItemTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          child: GestureDetector(
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: _buildPremiumTile(context),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumTile(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1.0, end: _isHovering ? 1.02 : 1.0),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: GlassSurface(
            depth: _isHovering ? GlassDepth.strong : GlassDepth.medium,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: widget.onTap,
            child: Row(
              children: [
                // File Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _getIconColor(widget.item).withValues(alpha: 0.2),
                        _getIconColor(widget.item).withValues(alpha: 0.1),
                      ],
                    ),
                    border: Border.all(
                      color: _getIconColor(widget.item).withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      _getFileIcon(widget.item),
                      size: 24,
                      color: _getIconColor(widget.item),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // File Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            formatBytes(widget.item.sizeBytes ?? 0),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: scheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          if (widget.item.isDirectory)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: scheme.primaryContainer.withValues(alpha: 0.4),
                                ),
                                child: Text(
                                  'Folder',
                                  style:
                                      Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Trailing Icon
                AnimatedOpacity(
                  opacity: _isHovering ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: scheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getFileIcon(FileItem item) {
    if (item.isDirectory) return Icons.folder_rounded;
    if (item.isImage) return Icons.image_rounded;
    if (item.isVideo) return Icons.videocam_rounded;
    if (item.isAudio) return Icons.music_note_rounded;
    if (item.extension.toLowerCase() == 'pdf') return Icons.picture_as_pdf_rounded;
    if (item.extension.toLowerCase() == 'zip' ||
        item.extension.toLowerCase() == 'rar' ||
        item.extension.toLowerCase() == '7z')
      return Icons.folder_zip_rounded;
    if (item.extension.toLowerCase() == 'apk') return Icons.android_rounded;
    return Icons.insert_drive_file_rounded;
  }

  Color _getIconColor(FileItem item) {
    final scheme = Theme.of(context).colorScheme;
    if (item.isDirectory) return scheme.primary;
    if (item.isImage) return Colors.orange;
    if (item.isVideo) return Colors.redAccent;
    if (item.isAudio) return Colors.purple;
    if (item.extension.toLowerCase() == 'pdf') return Colors.red;
    if (item.extension.toLowerCase() == 'zip' ||
        item.extension.toLowerCase() == 'rar' ||
        item.extension.toLowerCase() == '7z')
      return Colors.amber;
    return scheme.onSurface.withValues(alpha: 0.6);
  }
}

/// Premium file item grid card
class PremiumFileItemCard extends StatefulWidget {
  const PremiumFileItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onLongPress,
    this.delay = Duration.zero,
  });

  final FileItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final Duration delay;

  @override
  State<PremiumFileItemCard> createState() => _PremiumFileItemCardState();
}

class _PremiumFileItemCardState extends State<PremiumFileItemCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          child: GestureDetector(
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 1.0, end: _isHovering ? 1.06 : 1.0),
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: GlassSurface(
                    depth: _isHovering ? GlassDepth.strong : GlassDepth.medium,
                    padding: const EdgeInsets.all(14),
                    onTap: widget.onTap,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon
                        Center(
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  _getIconColor(widget.item)
                                      .withValues(alpha: 0.15),
                                  _getIconColor(widget.item)
                                      .withValues(alpha: 0.05),
                                ],
                              ),
                              border: Border.all(
                                color: _getIconColor(widget.item)
                                    .withValues(alpha: 0.25),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              _getFileIcon(widget.item),
                              size: 36,
                              color: _getIconColor(widget.item),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // File Name
                        Text(
                          widget.item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // File Size
                        Text(
                          formatBytes(widget.item.sizeBytes ?? 0),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  IconData _getFileIcon(FileItem item) {
    if (item.isDirectory) return Icons.folder_rounded;
    if (item.isImage) return Icons.image_rounded;
    if (item.isVideo) return Icons.videocam_rounded;
    if (item.isAudio) return Icons.music_note_rounded;
    if (item.extension.toLowerCase() == 'pdf') return Icons.picture_as_pdf_rounded;
    if (item.extension.toLowerCase() == 'zip' ||
        item.extension.toLowerCase() == 'rar' ||
        item.extension.toLowerCase() == '7z')
      return Icons.folder_zip_rounded;
    return Icons.insert_drive_file_rounded;
  }

  Color _getIconColor(FileItem item) {
    final scheme = Theme.of(context).colorScheme;
    if (item.isDirectory) return scheme.primary;
    if (item.isImage) return Colors.orange;
    if (item.isVideo) return Colors.redAccent;
    if (item.isAudio) return Colors.purple;
    if (item.extension.toLowerCase() == 'pdf') return Colors.red;
    if (item.extension.toLowerCase() == 'zip' ||
        item.extension.toLowerCase() == 'rar' ||
        item.extension.toLowerCase() == '7z')
      return Colors.amber;
    return scheme.onSurface.withValues(alpha: 0.6);
  }
}
