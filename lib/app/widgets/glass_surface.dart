import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_glass_theme.dart';

class GlassSurface extends StatefulWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding,
    this.margin,
    this.strong = false,
    this.depth = GlassDepth.medium,
    this.onTap,
    this.enabled = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool strong;
  final GlassDepth depth;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

enum GlassDepth { subtle, medium, strong }

class _GlassSurfaceState extends State<GlassSurface> with SingleTickerProviderStateMixin {
  late AnimationController _tapController;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (!widget.enabled) return;
    _tapController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _tapController.reverse();
    if (widget.onTap != null && widget.enabled) {
      widget.onTap!();
    }
  }

  void _onTapCancel() {
    _tapController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<AppGlassTheme>();
    final scheme = Theme.of(context).colorScheme;

    final blur = glass?.blurSigma ?? 16.0;
    final surface = widget.strong
        ? (glass?.surfaceStrong ?? scheme.surface)
        : (glass?.surface ?? scheme.surface);
    final border = glass?.border ?? scheme.onSurface.withValues(alpha: 0.10);
    final shadow = glass?.shadow ?? Colors.black.withValues(alpha: 0.12);

    return Container(
      margin: widget.margin,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        boxShadow: _buildShadow(shadow),
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovering = widget.enabled),
          onExit: (_) => setState(() => _isHovering = false),
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            child: AnimatedBuilder(
              animation: _tapController,
              builder: (context, child) {
                return BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: blur * (1 - _tapController.value * 0.15),
                    sigmaY: blur * (1 - _tapController.value * 0.15),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: surface.withValues(
                        alpha: surface.opacity + (_tapController.value * 0.1),
                      ),
                      borderRadius: widget.borderRadius,
                      border: Border.all(
                        color: border.withValues(
                          alpha: border.opacity + (_isHovering ? 0.05 : 0),
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: widget.padding ?? const EdgeInsets.all(16),
                      child: child,
                    ),
                  ),
                );
              },
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }

  List<BoxShadow> _buildShadow(Color baseColor) {
    switch (widget.depth) {
      case GlassDepth.subtle:
        return [
          BoxShadow(
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, 2),
            color: baseColor.withValues(alpha: baseColor.opacity * 0.6),
          ),
        ];
      case GlassDepth.medium:
        return [
          BoxShadow(
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
            color: baseColor.withValues(alpha: baseColor.opacity * 0.7),
          ),
          BoxShadow(
            blurRadius: 24,
            spreadRadius: -8,
            offset: const Offset(0, 12),
            color: baseColor.withValues(alpha: baseColor.opacity * 0.4),
          ),
        ];
      case GlassDepth.strong:
        return [
          BoxShadow(
            blurRadius: 16,
            spreadRadius: 0,
            offset: const Offset(0, 8),
            color: baseColor.withValues(alpha: baseColor.opacity * 0.9),
          ),
          BoxShadow(
            blurRadius: 32,
            spreadRadius: -12,
            offset: const Offset(0, 20),
            color: baseColor.withValues(alpha: baseColor.opacity * 0.5),
          ),
        ];
    }
  }
}

/// Premium glassmorphic container with enhanced effects
class PremiumGlass extends StatelessWidget {
  const PremiumGlass({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.depth = GlassDepth.medium,
    this.onTap,
    this.enabled = true,
    this.enableGradient = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final GlassDepth depth;
  final VoidCallback? onTap;
  final bool enabled;
  final bool enableGradient;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      borderRadius: borderRadius,
      padding: padding,
      margin: margin,
      depth: depth,
      onTap: onTap,
      enabled: enabled,
      child: enableGradient
          ? ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.05),
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: 0.05),
                  ],
                  stops: const [0, 0.5, 1],
                ).createShader(bounds);
              },
              blendMode: BlendMode.overlay,
              child: child,
            )
          : child,
    );
  }
}


