import 'package:flutter/material.dart';

/// Dokununca hafif küçülme; alt widget kendi ripple'ını kullanır.
class ScaleTapWrapper extends StatefulWidget {
  const ScaleTapWrapper({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.scale = 0.98,
    this.borderRadius = BorderRadius.zero,
    this.enableRipple = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final double scale;
  final BorderRadius borderRadius;

  /// false ise yalnızca scale (ör. zaten InkWell olan butonlar).
  final bool enableRipple;

  @override
  State<ScaleTapWrapper> createState() => _ScaleTapWrapperState();
}

class _ScaleTapWrapperState extends State<ScaleTapWrapper> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || widget.onTap == null) return;
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    final scaled = AnimatedScale(
      scale: _pressed ? widget.scale : 1,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: widget.child,
    );

    if (!active) return scaled;

    if (!widget.enableRipple) {
      return Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) {
          _setPressed(false);
          widget.onTap!();
        },
        onPointerCancel: (_) => _setPressed(false),
        child: scaled,
      );
    }

    return AnimatedScale(
      scale: _pressed ? widget.scale : 1,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          borderRadius: widget.borderRadius,
          splashColor: Colors.black.withValues(alpha: 0.06),
          highlightColor: Colors.black.withValues(alpha: 0.03),
          child: widget.child,
        ),
      ),
    );
  }
}
