import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../themes/kdev_theme.dart';

/// Disco de vinilo/CD giratorio rodeado de ondas sonoras dinámicas y espectro
/// radial que reaccionan al ritmo y posición de la canción.
class VinylDiscWidget extends StatefulWidget {
  const VinylDiscWidget({
    super.key,
    required this.isPlaying,
    this.size = 188,
    this.positionMs = 0,
    this.speed = 1.0,
  });

  final bool isPlaying;
  final double size;
  final int positionMs;
  final double speed;

  @override
  State<VinylDiscWidget> createState() => _VinylDiscWidgetState();
}

class _VinylDiscWidgetState extends State<VinylDiscWidget>
    with TickerProviderStateMixin {
  late final AnimationController _spin;
  late final AnimationController _energy;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _energy = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: widget.isPlaying ? 1.0 : 0.0,
    );
    if (widget.isPlaying) _spin.repeat();
  }

  @override
  void didUpdateWidget(covariant VinylDiscWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_spin.isAnimating) {
      _spin.repeat();
      _energy.forward();
    } else if (!widget.isPlaying && _spin.isAnimating) {
      _spin.stop();
      _energy.reverse();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _energy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    return SizedBox(
      width: widget.size + 32,
      height: widget.size + 32,
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _energy]),
        builder: (_, __) {
          final phase = _spin.value * math.pi * 2;
          final energy = Curves.easeOutCubic.transform(_energy.value);
          // Tiempo musical continuo para variar energía y ritmo conforme avanza la pista
          final songSec = (widget.positionMs / 1000.0) * widget.speed;
          final beatTime = phase * 3.0 + songSec * 2.2;

          return CustomPaint(
            painter: _SoundWaveVisualizerPainter(
              tokens: tokens,
              phase: phase,
              beatTime: beatTime,
              energy: energy,
            ),
            child: Center(
              child: Transform.rotate(
                angle: phase,
                child: Container(
                  width: widget.size * 0.58,
                  height: widget.size * 0.58,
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
                      color: tokens.accent.withValues(alpha: 0.85),
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: tokens.glowColor.withValues(
                          alpha: 0.35 + 0.35 * energy,
                        ),
                        blurRadius: 18 + 12 * energy,
                        spreadRadius: 1 + 3 * energy,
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
                      child: Center(
                        child: _CenterMiniBars(
                          beatTime: beatTime,
                          energy: energy,
                          color: tokens.isDark
                              ? tokens.accent
                              : tokens.textPrimary,
                          size: widget.size * 0.12,
                        ),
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

class _CenterMiniBars extends StatelessWidget {
  const _CenterMiniBars({
    required this.beatTime,
    required this.energy,
    required this.color,
    required this.size,
  });

  final double beatTime;
  final double energy;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.15,
      height: size,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(4, (i) {
          final wave = 0.28 +
              0.72 *
                  energy *
                  (0.5 + 0.5 * math.sin(beatTime * 1.8 + i * 1.35));
          return Container(
            width: (size * 0.14).clamp(2.0, 3.5),
            height: (size * wave).clamp(3.5, size),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(999),
            ),
          );
        }),
      ),
    );
  }
}

class _SoundWaveVisualizerPainter extends CustomPainter {
  const _SoundWaveVisualizerPainter({
    required this.tokens,
    required this.phase,
    required this.beatTime,
    required this.energy,
  });

  final KDevThemeTokens tokens;
  final double phase;
  final double beatTime;
  final double energy;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final discRadius = (size.width - 32) * 0.29;
    final rect = Offset.zero & size;

    final primaryWaveColor = tokens.id == KDevThemeId.obsidianaPlateada
        ? const Color(0xFFE5E7EB)
        : tokens.isDark
            ? const Color(0xFFC4B5FD)
            : const Color(0xFF7C66DC);

    final secondaryWaveColor = tokens.id == KDevThemeId.obsidianaPlateada
        ? const Color(0xFF9CA3AF)
        : tokens.isDark
            ? const Color(0xFF93C5FD)
            : const Color(0xFF6384B8);

    // 1. Resplandor pulsante de fondo sincronizado con el ritmo
    final beatPulse = 0.5 + 0.5 * math.sin(beatTime * 1.4);
    final haloRadius = discRadius * (1.52 + 0.16 * energy * beatPulse);
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          primaryWaveColor.withValues(alpha: 0.24 * energy),
          secondaryWaveColor.withValues(alpha: 0.10 * energy),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: haloRadius));
    canvas.drawCircle(center, haloRadius, haloPaint);

    // 2. Barras radiales de espectro sonoro (36 barras alrededor del vinilo)
    const barCount = 36;
    final barPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;

    final innerR = discRadius + 6.0;
    final maxBarHeight = 20.0 * (0.22 + 0.78 * energy);

    for (var i = 0; i < barCount; i++) {
      final angle = (math.pi * 2 * i / barCount) + phase * 0.25;
      // Envolvente multi-armónica que simula graves, medios y agudos
      final h1 = math.sin(beatTime * 1.9 + i * 0.55);
      final h2 = math.cos(beatTime * 3.1 - i * 1.15);
      final h3 = math.sin(beatTime * 0.9 + i * 2.1);
      final level = (0.38 + 0.34 * h1 + 0.18 * h2 + 0.10 * h3).clamp(0.12, 1.0);
      final barLen = 3.5 + maxBarHeight * level * energy;

      final p1 = Offset(
        center.dx + math.cos(angle) * innerR,
        center.dy + math.sin(angle) * innerR,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * (innerR + barLen),
        center.dy + math.sin(angle) * (innerR + barLen),
      );

      final barColor = Color.lerp(
        primaryWaveColor,
        secondaryWaveColor,
        (i % 6) / 5.0,
      )!;
      barPaint.color = barColor.withValues(
        alpha: tokens.isDark
            ? (0.35 + 0.55 * level * energy)
            : (0.40 + 0.52 * level * energy),
      );
      canvas.drawLine(p1, p2, barPaint);
    }

    // 3. Tres ondas sonoras fluidas (anillos orgánicos visibles en claro y oscuro)
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..shader = LinearGradient(
        colors: tokens.isDark
            ? [
                primaryWaveColor,
                Colors.white,
                secondaryWaveColor,
                primaryWaveColor,
              ]
            : [
                primaryWaveColor,
                secondaryWaveColor,
                const Color(0xFF9F8CE8),
                primaryWaveColor,
              ],
      ).createShader(rect);

    for (var ring = 0; ring < 3; ring++) {
      final path = Path();
      final baseR = discRadius + 13.0 + ring * 9.5;
      final t = beatTime * (ring.isEven ? 1.0 : -0.85) + ring * 1.1;
      final amp = 0.02 + (0.095 - ring * 0.018) * energy;

      for (var i = 0; i <= 84; i++) {
        final a = math.pi * 2 * i / 84;
        final wave = 1.0 +
            amp * math.sin(a * (4 + ring) + t) +
            (amp * 0.55) * math.cos(a * (7 - ring) - t * 1.3);
        final x = center.dx + baseR * wave * math.cos(a);
        final y = center.dy + baseR * wave * math.sin(a);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();

      ringPaint
        ..strokeWidth = ring == 0 ? 2.2 : (ring == 1 ? 1.6 : 1.15)
        ..color = primaryWaveColor.withValues(
          alpha: (0.78 - ring * 0.20) * (0.35 + 0.65 * energy),
        );
      canvas.drawPath(path, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SoundWaveVisualizerPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.beatTime != beatTime ||
      oldDelegate.energy != energy ||
      oldDelegate.tokens.id != tokens.id;
}
