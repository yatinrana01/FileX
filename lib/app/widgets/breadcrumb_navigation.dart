import 'dart:developer' as developer;
import 'package:flutter/material.dart';

import '../widgets/glass_surface.dart';

/// Interactive breadcrumb navigation widget
class BreadcrumbNavigation extends StatefulWidget {
  const BreadcrumbNavigation({
    super.key,
    required this.pathSegments,
    required this.onSegmentTap,
    required this.currentPath,
  });

  final List<String> pathSegments;
  final Function(String fullPath) onSegmentTap;
  final String currentPath;

  @override
  State<BreadcrumbNavigation> createState() => _BreadcrumbNavigationState();
}

class _BreadcrumbNavigationState extends State<BreadcrumbNavigation>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    )..forward();
    _scrollToEnd();
  }

  @override
  void didUpdateWidget(BreadcrumbNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pathSegments != widget.pathSegments) {
      _animController.forward(from: 0.0);
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animController.dispose();
    super.dispose();
  }

  String _buildPathTo(int index) {
    return widget.pathSegments.sublist(0, index + 1).join('/');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - _animController.value) * 20),
          child: Opacity(
            opacity: _animController.value,
            child: child,
          ),
        );
      },
      child: GlassSurface(
        depth: GlassDepth.subtle,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              // Root
              _BreadcrumbItem(
                label: 'Device',
                icon: Icons.storage,
                isActive: widget.pathSegments.length == 1,
                onTap: () {
                  developer.log('📍 [BREADCRUMB] Navigating to root');
                  widget.onSegmentTap('/');
                },
              ),
              if (widget.pathSegments.length > 1) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: scheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                ...widget.pathSegments.asMap().entries.map((entry) {
                  final index = entry.key;
                  final segment = entry.value;
                  final fullPath = _buildPathTo(index);
                  final isActive = index == widget.pathSegments.length - 1;

                  return Row(
                    children: [
                      _BreadcrumbItem(
                        label: segment,
                        icon: _getIconForSegment(segment),
                        isActive: isActive,
                        onTap: () {
                          developer.log(
                              '📍 [BREADCRUMB] Navigating to: $fullPath');
                          widget.onSegmentTap(fullPath);
                        },
                      ),
                      if (!isActive)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: scheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                    ],
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForSegment(String segment) {
    final lowerSegment = segment.toLowerCase();
    if (lowerSegment.contains('download')) return Icons.download;
    if (lowerSegment.contains('document')) return Icons.description;
    if (lowerSegment.contains('picture')) return Icons.image;
    if (lowerSegment.contains('movie') || lowerSegment.contains('video'))
      return Icons.videocam;
    if (lowerSegment.contains('music') || lowerSegment.contains('audio'))
      return Icons.music_note;
    if (lowerSegment.contains('app')) return Icons.apps;
    return Icons.folder;
  }
}

/// Individual breadcrumb item with premium styling
class _BreadcrumbItem extends StatefulWidget {
  const _BreadcrumbItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_BreadcrumbItem> createState() => _BreadcrumbItemState();
}

class _BreadcrumbItemState extends State<_BreadcrumbItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<Color?> _colorAnimation;

  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    final scheme = Theme.of(context).colorScheme;
    _colorAnimation = ColorTween(
      begin: widget.isActive ? scheme.primary : scheme.onSurface.withValues(alpha: 0.7),
      end: widget.isActive ? scheme.primary : scheme.onSurface.withValues(alpha: 0.9),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didUpdateWidget(_BreadcrumbItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      final scheme = Theme.of(context).colorScheme;
      _colorAnimation = ColorTween(
        begin: _colorAnimation.value,
        end: widget.isActive ? scheme.primary : scheme.onSurface.withValues(alpha: 0.7),
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ScaleTransition(
      scale: _scale,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovering = true),
        onExit: (_) => setState(() => _isHovering = false),
        child: GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          child: AnimatedBuilder(
          animation: _colorAnimation,
          builder: (context, child) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: (_isHovering
                    ? scheme.primaryContainer
                    : Colors.transparent).withValues(
                  alpha: _isHovering ? 0.15 : 0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.icon,
                    size: 14,
                    color: _colorAnimation.value,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _colorAnimation.value,
                      fontWeight: widget.isActive ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        ),
      ),
    );
  }
}

/// Convert file path to breadcrumb segments
List<String> pathToBreadcrumbs(String path) {
  if (path.isEmpty || path == '/') return ['Device'];

  final segments = path.split('/').where((s) => s.isNotEmpty).toList();
  return segments.isEmpty ? ['Device'] : segments;
}
