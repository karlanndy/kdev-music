import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../themes/kdev_theme.dart';

/// Disco de vinilo giratorio rodeado de ondas de audio de eco tridimensional
/// de colores (anillos 3D inclinados en perspectiva + estelas de eco multicolor)
/// que reaccionan al ritmo y avance de la pista.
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
      duration: const Duration(seconds: 9),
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
      width: widget.size + 44,
      height: widget.size + 44,
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _energy]),
        builder: (_, __) {
          final phase = _spin.value * math.pi * 2;
          final energy = Curves.easeOutCubic.transform(_energy.value);
          final songSec = (widget.positionMs / 1000.0) * widget.speed;
          final beatTime = phase * 3.0 + songSec * 2.4;

          return CustomPaint(
            painter: _Echo3DWavePainter(
              tokens: tokens,
              phase: phase,
              beatTime: beatTime,
              energy: energy,
            ),
            child: Center(
              child: Transform.rotate(
                angle: phase,
                child: Container(
                  width: widget.size * 0.56,
                  height: widget.size * 0.56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: tokens.id == KDevThemeId.obsidianaPlateada
                          ? const [
                              Color(0xFF1F2128),
                              Color(0xFFC0C4CC),
                              Color(0xFF141519),
                              Color(0xFFE5E7EB),
                              Color(0xFF1F2128),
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
                        color: const Color(0xFFA855F7).withValues(
                          alpha: 0.22 + 0.30 * energy,
                        ),
                        blurRadius: 20 + 12 * energy,
                        spreadRadius: 1 + 3 * energy,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: widget.size * 0.23,
                      height: widget.size * 0.23,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tokens.cardColor,
                        border: Border.all(color: tokens.cardBorder, width: 1.4),
                      ),
                      child: Center(
                        child: _CenterMiniBars(
                          beatTime: beatTime,
                          energy: energy,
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
    required this.size,
  });

  final double beatTime;
  final double energy;
  final double size;

  static const _barColors = [
    Color(0xFF38BDF8),
    Color(0xFFA855F7),
    Color(0xFFEC4899),
    Color(0xFF2DD4BF),
  ];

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
                  (0.5 + 0.5 * math.sin(beatTime * 1.9 + i * 1.35));
          return Container(
            width: (size * 0.14).clamp(2.0, 3.5),
            height: (size * wave).clamp(3.5, size),
            decoration: BoxDecoration(
              color: _barColors[i],
              borderRadius: BorderRadius.circular(999),
            ),
          );
        }),
      ),
    );
  }
}

/// Pintor de ondas de audio de eco tridimensional de colores:
/// - 3 planos orbitales 3D inclinados con profundidad (escala en perspectiva)
/// - Estelas de eco expansivas que se desvanecen en el espacio 3D
/// - Paleta iridiscente multicolor (cian, violeta, magenta, turquesa, lavanda)
class _Echo3DWavePainter extends CustomPainter {
  const _Echo3DWavePainter({
    required this.tokens,
    required this.phase,
    required this.beatTime,
    required this.energy,
  });

  final KDevThemeTokens tokens;
  final double phase;
  final double beatTime;
  final double energy;

  static const _spectrumColors = [
    Color(0xFF38BDF8), // Cian neón
    Color(0xFFA855F7), // Violeta eléctrico
    Color(0xFFEC4899), // Magenta / Rosa
    Color(0xFF2DD4BF), // Turquesa
    Color(0xFFC4B5FD), // Lavanda
    Color(0xFF38BDF8), // Cierre suave
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final baseR = (size.width - 44) * 0.34;
    final rect = Offset.zero & size;

    // 1. Halo ambiental multicolor que respira con el ritmo
    final beatPulse = 0.5 + 0.5 * math.sin(beatTime * 1.5);
    final haloR = baseR * (1.42 + 0.16 * energy * beatPulse);
    canvas.drawCircle(
      center,
      haloR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFA855F7).withValues(alpha: 0.24 * energy),
            const Color(0xFF38BDF8).withValues(alpha: 0.14 * energy),
            const Color(0xFFEC4899).withValues(alpha: 0.08 * energy),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: haloR)),
    );

    // 2. Anillos de eco 3D en expansión (efecto sonar/eco que sale del centro)
    for (var echo = 0; echo < 4; echo++) {
      final echoT = ((beatTime * 0.16 + echo * 0.25) % 1.0);
      final r = baseR * (0.86 + echoT * 0.62);
      final fade = (1.0 - echoT) * (0.28 + 0.55 * energy);
      final echoColor = _spectrumColors[echo % (_spectrumColors.length - 1)];

      canvas.save();
      canvas.translate(center.dx, center.dy);
      // Perspectiva 3D ligeramente inclinada que rota lento
      canvas.rotate(phase * 0.4 + echo * 0.65);
      canvas.scale(1.0, 0.72 + 0.14 * math.sin(phase + echo));

      final echoPath = Path();
      for (var i = 0; i <= 72; i++) {
        final a = math.pi * 2 * i / 72;
        final ripple = 1.0 +
            (0.03 + 0.09 * energy) *
                math.sin(a * (4 + echo % 3) + beatTime * 1.6);
        final x = r * ripple * math.cos(a);
        final y = r * ripple * math.sin(a);
        if (i == 0) {
          echoPath.moveTo(x, y);
        } else {
          echoPath.lineTo(x, y);
        }
      }
      echoPath.close();

      canvas.drawPath(
        echoPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (2.6 - echoT * 1.6).clamp(0.8, 2.6)
          ..color = echoColor.withValues(alpha: fade),
      );
      canvas.restore();
    }

    // 3. Tres cintas de ondas sonoras 3D cruzadas con estelas de eco (efecto profundidad)
    final ribbonShader = SweepGradient(
      colors: _spectrumColors,
      transform: GradientRotation(phase),
    ).createShader(rect);

    const planeTilts = [0.22, -0.58, 1.08];
    const planeScalesY = [0.64, 0.76, 0.56];

    for (var pIdx = 0; pIdx < 3; pIdx++) {
      // Cada plano dibuja 3 capas de eco (sombra/eco lejano -> eco medio -> onda principal)
      for (var ghost = 2; ghost >= 0; ghost--) {
        final ghostLag = ghost * 0.28;
        final ghostScale = 1.0 + ghost * (0.045 + 0.035 * energy);
        final alphaFactor = ghost == 0 ? 0.92 : (ghost == 1 ? 0.42 : 0.18);

        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(
          planeTilts[pIdx] +
              math.sin(phase * 0.7 + pIdx * 1.4) * 0.35 +
              ghost * 0.06,
        );
        canvas.scale(1.0, planeScalesY[pIdx]);

        final path = Path();
        final r = baseR * (1.06 + pIdx * 0.11) * ghostScale;
        final t = (beatTime - ghostLag) * (pIdx.isEven ? 1.15 : -0.95) + pIdx * 1.3;
        final amp = 0.025 + (0.125 - pIdx * 0.015) * energy;

        for (var i = 0; i <= 96; i++) {
          final a = math.pi * 2 * i / 96;
          final wave = 1.0 +
              amp * math.sin(a * (5 + pIdx) + t) +
              (amp * 0.55) * math.cos(a * (8 - pIdx) - t * 1.4);
          final x = r * wave * math.cos(a);
          final y = r * wave * math.sin(a);
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();

        // Resplandor difuso en la onda principal
        if (ghost == 0 && energy > 0.05) {
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6.0
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
              ..shader = ribbonShader
              ..color = Colors.white.withValues(alpha: 0.38 * energy),
          );
        }

        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = ghost == 0 ? 2.4 : (ghost == 1 ? 1.5 : 1.0)
            ..shader = ribbonShader
            ..color = Colors.white.withValues(
              alpha: alphaFactor * (0.45 + 0.55 * energy),
            ),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Echo3DWavePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.beatTime != beatTime ||
      oldDelegate.energy != energy ||
      oldDelegate.tokens.id != tokens.id;
}
