import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'kdev_theme.dart';

/// Fondo animado con ondas iridiscentes/plateadas y destellos estelares,
/// fiel a `Lunar` de K-DEV Studio.
class LunarBackground extends StatefulWidget {
  const LunarBackground({
    super.key,
    required this.tokens,
    required this.child,
    this.animate = true,
  });

  final KDevThemeTokens tokens;
  final Widget child;
  final bool animate;

  @override
  State<LunarBackground> createState() => _LunarBackgroundState();
}

class _LunarBackgroundState extends State<LunarBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    );
    if (widget.animate) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (_, __) => CustomPaint(
              painter: LunarBackdropPainter(
                tokens: widget.tokens,
                phase: _controller.value * math.pi * 2,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class LunarBackdropPainter extends CustomPainter {
  const LunarBackdropPainter({
    required this.tokens,
    required this.phase,
  });

  final KDevThemeTokens tokens;
  final double phase;

  static void _spark(Canvas canvas, Offset center, double radius, Paint paint) {
    canvas.drawCircle(center, radius * 0.36, paint);
    final star = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..relativeQuadraticBezierTo(0, radius, radius * 0.8, radius)
      ..relativeQuadraticBezierTo(-radius * 0.8, 0, -radius * 0.8, radius)
      ..relativeQuadraticBezierTo(0, -radius, -radius * 0.8, -radius)
      ..relativeQuadraticBezierTo(radius * 0.8, 0, radius * 0.8, -radius);
    canvas.drawPath(star, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;

    final bgGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: tokens.backgroundGradient,
    );
    canvas.drawRect(rect, Paint()..shader = bgGradient.createShader(rect));

    final band = math.min(h * 0.25, math.min(220.0, w * 0.48));
    canvas.save();
    canvas.clipRect(rect);

    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..shader = LinearGradient(colors: tokens.waveColors).createShader(rect);
    final line = Path();
    final glow = Paint();

    for (var side = 0; side < 2; side++) {
      canvas.save();
      if (side == 1) {
        canvas.translate(w, h);
        canvas.rotate(math.pi);
      }
      final center = Offset(w * 0.78, band * 0.38);
      final light = Rect.fromCircle(center: center, radius: band * 1.25);
      glow.shader = RadialGradient(
        colors: [
          tokens.glowColor,
          tokens.glowColor.withValues(alpha: 0.0),
        ],
      ).createShader(light);
      canvas.drawOval(light, glow);

      for (int j = 0; j < 6; j++) {
        final t = phase + j * 0.48 + side;
        line.reset();
        for (int i = 0; i <= 64; i++) {
          final f = i / 64;
          final y = band *
              (0.58 +
                  0.20 * math.sin(6 * f + t) +
                  0.10 * math.sin(10 * f - phase + j * 0.64) +
                  j * 0.055);
          if (i == 0) {
            line.moveTo(0, y);
          } else {
            line.lineTo(w * f, y);
          }
        }
        wavePaint
          ..color = Colors.white.withValues(
            alpha: (side == 0 ? 0.36 : 0.22) * (tokens.isDark ? 0.65 : 1.0),
          )
          ..strokeWidth = j.isEven ? 1.35 : 0.8;
        canvas.drawPath(line, wavePaint);
      }

      // Destellos estelares
      final unit = (band / 180).clamp(0.55, 1.1);
      final sparkPaint = Paint();
      final count = (w / 40).round().clamp(8, 22);
      for (var i = 0; i < count; i++) {
        final seed = i * 2.39996 + side * 1.7;
        final turn = phase * (i.isEven ? 1 : 2);
        final travel = (turn / (2 * math.pi) + i * 0.618034 + side * 0.37) % 1;
        final point = Offset(
          travel * (w + 32) - 16,
          band *
              (0.62 +
                  0.28 * math.sin(seed) +
                  0.16 * math.sin(2 * turn + seed)),
        );
        final pulse = 0.5 + 0.5 * math.sin(phase * (4 + i % 3) + seed);
        final radius = unit * (i % 3 == 0 ? 5.8 : 3.8) * (0.5 + 0.5 * pulse);
        final tint = i.isEven ? tokens.sparkTintA : tokens.sparkTintB;
        sparkPaint.color = tint.withValues(alpha: 0.26 + pulse * 0.5);
        _spark(canvas, point, radius, sparkPaint);
        sparkPaint.color = Colors.white.withValues(alpha: 0.45 + pulse * 0.45);
        _spark(canvas, point, radius * 0.55, sparkPaint);
      }
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LunarBackdropPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.tokens.id != tokens.id ||
      oldDelegate.tokens.accent != tokens.accent;
}
