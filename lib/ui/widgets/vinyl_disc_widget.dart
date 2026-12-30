import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../themes/kdev_theme.dart';

/// Disco de vinilo/CD plateado giratorio rodeado de ondas de luz iridiscentes
/// (o plateadas en Obsidiana Plateada) con icono de ecualizador central.
class VinylDiscWidget extends StatefulWidget {
  const VinylDiscWidget({
    super.key,
    required this.isPlaying,
    this.size = 188,
  });

  final bool isPlaying;
  final double size;

  @override
  State<VinylDiscWidget> createState() => _VinylDiscWidgetState();
}

class _VinylDiscWidgetState extends State<VinylDiscWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    if (widget.isPlaying) _spin.repeat();
  }

  @override
  void didUpdateWidget(covariant VinylDiscWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_spin.isAnimating) {
      _spin.repeat();
    } else if (!widget.isPlaying && _spin.isAnimating) {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _spin,
        builder: (_, __) {
          final phase = _spin.value * math.pi * 2;
          return CustomPaint(
            painter: _VinylWavePainter(
              tokens: tokens,
              phase: phase,
              isPlaying: widget.isPlaying,
            ),
            child: Center(
              child: Transform.rotate(
                angle: phase,
                child: Container(
                  width: widget.size * 0.64,
                  height: widget.size * 0.64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: tokens.id == KDevThemeId.obsidianaPlateada
                          ? const [
                              Color(0xFF23252C),
                              Color(0xFFC0C4CC),
                              Color(0xFF141519),
                              Color(0xFFE5E7EB),
                              Color(0xFF23252C),
                            ]
                          : [
                              const Color(0xFFDDE1F2),
                              tokens.accent,
                              const Color(0xFFF8F9FE),
                              const Color(0xFFB6BBCF),
                              const Color(0xFFDDE1F2),
                            ],
                    ),
                    border: Border.all(
                      color: tokens.accent.withValues(alpha: 0.75),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: tokens.glowColor.withValues(alpha: 0.45),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: widget.size * 0.24,
                      height: widget.size * 0.24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tokens.cardColor,
                        border: Border.all(color: tokens.cardBorder, width: 1.4),
                      ),
                      child: Icon(
                        Icons.graphic_eq_rounded,
                        size: widget.size * 0.13,
                        color: tokens.isDark ? tokens.accent : tokens.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VinylWavePainter extends CustomPainter {
  const _VinylWavePainter({
    required this.tokens,
    required this.phase,
    required this.isPlaying,
  });

  final KDevThemeTokens tokens;
  final double phase;
  final bool isPlaying;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final baseRadius = size.width * 0.36;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..shader = LinearGradient(colors: tokens.waveColors).createShader(rect);

    for (var ring = 0; ring < 4; ring++) {
      final path = Path();
      final r = baseRadius + ring * 8.5;
      final t = phase * (ring.isEven ? 1 : -1) + ring * 0.8;
      final amp = isPlaying ? 0.065 : 0.025;
      for (var i = 0; i <= 72; i++) {
        final a = math.pi * 2 * i / 72;
        final wave = 1 + amp * math.sin(a * 4 + t) + (amp * 0.5) * math.cos(a * 6 - t);
        final x = center.dx + r * wave * math.cos(a);
        final y = center.dy + r * wave * math.sin(a);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      paint
        ..strokeWidth = ring.isEven ? 1.4 : 0.9
        ..color = Colors.white.withValues(alpha: 0.55 - ring * 0.1);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VinylWavePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.isPlaying != isPlaying ||
      oldDelegate.tokens.id != tokens.id;
}
