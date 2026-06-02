import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';

/// Login arka planı — hafif harita ızgarası ve güvenli bölge noktaları.
class LoginMapBackground extends StatefulWidget {
  const LoginMapBackground({super.key});

  @override
  State<LoginMapBackground> createState() => _LoginMapBackgroundState();
}

class _LoginMapBackgroundState extends State<LoginMapBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _isWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    if (_isWidgetTest) {
      _controller.value = 0.35;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _LoginMapPainter(progress: _controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _LoginMapPainter extends CustomPainter {
  _LoginMapPainter({required this.progress});

  final double progress;

  static const _safeGreen = Color(0xFF22C55E);
  static const _safeCyan = Color(0xFF38BDF8);

  @override
  void paint(Canvas canvas, Size size) {
    final base = Rect.fromLTWH(0, 0, size.width, size.height);
    // Gradyan sabit — form setState / dokunma ile arka plan rengi zıplamasın.
    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        YanYanaColors.background,
        Color(0xFFEEF2FF),
        Color(0xFFE8F4FC),
        YanYanaColors.background,
      ],
      stops: [0, 0.42, 0.72, 1],
    );
    canvas.drawRect(base, Paint()..shader = gradient.createShader(base));

    final gridPaint = Paint()
      ..color = YanYanaColors.primary.withValues(alpha: 0.06)
      ..strokeWidth = 1;

    const step = 42.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final spots = <_Spot>[
      const _Spot(0.18, 0.22, _safeGreen, 0.55, phase: 0.0),
      const _Spot(0.42, 0.15, _safeCyan, 0.5, phase: 0.15),
      const _Spot(0.68, 0.28, _safeGreen, 0.48, phase: 0.3),
      const _Spot(0.82, 0.45, _safeCyan, 0.52, phase: 0.45),
      const _Spot(0.25, 0.55, _safeCyan, 0.45, phase: 0.6),
      const _Spot(0.55, 0.62, _safeGreen, 0.5, phase: 0.2),
      const _Spot(0.72, 0.78, _safeGreen, 0.42, phase: 0.75),
      const _Spot(0.35, 0.82, _safeCyan, 0.46, phase: 0.9),
      const _Spot(0.12, 0.72, _safeGreen, 0.4, phase: 0.5),
    ];

    for (final spot in spots) {
      final pulse =
          0.65 + 0.35 * math.sin((progress + spot.phase) * math.pi * 2);
      final cx = spot.fx * size.width;
      final cy = spot.fy * size.height;
      final r = 5 + pulse;

      final glow = Paint()
        ..color = spot.color.withValues(alpha: 0.12 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
      canvas.drawCircle(Offset(cx, cy), r * 3.2, glow);

      final core = Paint()
        ..color = spot.color.withValues(alpha: spot.alpha * pulse);
      canvas.drawCircle(Offset(cx, cy), r, core);

      final inner = Paint()..color = Colors.white.withValues(alpha: 0.55 * pulse);
      canvas.drawCircle(Offset(cx, cy), r * 0.35, inner);
    }
  }

  @override
  bool shouldRepaint(covariant _LoginMapPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _Spot {
  const _Spot(this.fx, this.fy, this.color, this.alpha, {this.phase = 0});

  final double fx;
  final double fy;
  final Color color;
  final double alpha;
  final double phase;
}
