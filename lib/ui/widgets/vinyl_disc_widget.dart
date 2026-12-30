import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../themes/kdev_theme.dart';

/// Visualizador de ondas de audio tridimensionales de colores estilo malla/seda
/// 3D que fluye horizontalmente al ritmo y avance de la canción (sin disco).
class VinylDiscWidget extends StatefulWidget {
  const VinylDiscWidget({
    super.key,
    required this.isPlaying,
    this.size = 176,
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
  late final AnimationController _flow;
  late final AnimationController _energy;

  @override
  void initState() {
    super.initState();
    _flow = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _energy = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: widget.isPlaying ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant VinylDiscWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && _energy.status != AnimationStatus.forward && _energy.value < 1.0) {
      _energy.forward();
    } else if (!widget.isPlaying && _energy.status != AnimationStatus.reverse && _energy.value > 0.0) {
      _energy.reverse();
    }
  }

  @override
  void dispose() {
    _flow.dispose();
    _energy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        height: widget.size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: tokens.isDark
                ? [
                    const Color(0xFF0E0E14).withValues(alpha: 0.72),
                    const Color(0xFF14131E).withValues(alpha: 0.50),
                    const Color(0xFF0E0E14).withValues(alpha: 0.72),
                  ]
                : [
                    const Color(0xFF1B1929).withValues(alpha: 0.90),
                    const Color(0xFF232036).withValues(alpha: 0.86),
                    const Color(0xFF181624).withValues(alpha: 0.92),
                  ],
          ),
          border: Border.all(
            color: tokens.cardBorder.withValues(alpha: 0.45),
            width: 0.9,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: AnimatedBuilder(
          animation: Listenable.merge([_flow, _energy]),
          builder: (_, __) {
            final t = _flow.value * math.pi * 2;
            final energy = Curves.easeOutCubic.transform(_energy.value);
            final songSec = (widget.positionMs / 1000.0) * widget.speed;
            final waveTime = t * (0.45 + 1.15 * energy) + songSec * 1.4 * energy;

            return CustomPaint(
              painter: _MeshWave3DPainter(
                waveTime: waveTime,
                energy: energy,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RibbonSpec {
  const _RibbonSpec({
    required this.colors,
    required this.freqA,
    required this.freqB,
    required this.freqC,
    required this.speedMul,
    required this.phaseOffset,
    required this.ampScale,
    required this.twistFreq,
  });

  final List<Color> colors;
  final double freqA;
  final double freqB;
  final double freqC;
  final double speedMul;
  final double phaseOffset;
  final double ampScale;
  final double twistFreq;
}

class _MeshWave3DPainter extends CustomPainter {
  const _MeshWave3DPainter({
    required this.waveTime,
    required this.energy,
  });

  final double waveTime;
  final double energy;

  static const _ribbons = <_RibbonSpec>[
    // 1. Cian -> Azul eléctrico -> Violeta
    _RibbonSpec(
      colors: [
        Color(0xFF2DD4BF),
        Color(0xFF38BDF8),
        Color(0xFF6366F1),
        Color(0xFF8B5CF6),
        Color(0xFF38BDF8),
      ],
      freqA: 2.3,
      freqB: 4.8,
      freqC: 7.5,
      speedMul: 1.0,
      phaseOffset: 0.0,
      ampScale: 1.0,
      twistFreq: 2.2,
    ),
    // 2. Magenta -> Rosa neón -> Coral naranja
    _RibbonSpec(
      colors: [
        Color(0xFFEC4899),
        Color(0xFFF43F5E),
        Color(0xFFFB923C),
        Color(0xFFEC4899),
        Color(0xFFA855F7),
      ],
      freqA: 2.8,
      freqB: 5.4,
      freqC: 8.2,
      speedMul: -0.85,
      phaseOffset: 1.9,
      ampScale: 0.92,
      twistFreq: 2.7,
    ),
    // 3. Índigo -> Violeta -> Fucsia -> Azul
    _RibbonSpec(
      colors: [
        Color(0xFF818CF8),
        Color(0xFFA855F7),
        Color(0xFFEC4899),
        Color(0xFF38BDF8),
        Color(0xFF6366F1),
      ],
      freqA: 1.9,
      freqB: 4.1,
      freqC: 6.7,
      speedMul: 0.72,
      phaseOffset: 3.7,
      ampScale: 0.85,
      twistFreq: 1.8,
    ),
    // 4. Turquesa -> Coral -> Violeta suave
    _RibbonSpec(
      colors: [
        Color(0xFF2DD4BF),
        Color(0xFFFB7185),
        Color(0xFFA855F7),
        Color(0xFF38BDF8),
        Color(0xFF2DD4BF),
      ],
      freqA: 3.2,
      freqB: 6.0,
      freqC: 9.1,
      speedMul: -1.12,
      phaseOffset: 5.1,
      ampScale: 0.74,
      twistFreq: 3.1,
    ),
  ];

  double _waveY(
    double u,
    double midY,
    double maxAmp,
    _RibbonSpec r,
    double strandFactor, // -1.0 .. +1.0 across the 3D ribbon width
  ) {
    final t = waveTime * r.speedMul + r.phaseOffset;
    // Envolvente que mantiene bordes fluidos y picos pronunciados en el cuerpo
    final edgeEnv = 0.28 + 0.72 * math.pow(math.sin(u * math.pi), 0.65);

    // Onda principal con múltiples armónicos (emula frecuencias de audio)
    final phaseShift = strandFactor * 0.42;
    final w1 = math.sin(u * math.pi * 2 * r.freqA + t + phaseShift);
    final w2 = 0.58 * math.sin(u * math.pi * 2 * r.freqB - t * 1.25 + phaseShift * 1.4);
    final w3 = 0.30 * math.cos(u * math.pi * 2 * r.freqC + t * 1.7 - phaseShift);

    // Modulación de amplitud estilo pulso musical
    final beatEnv = 0.65 + 0.35 * math.sin(u * math.pi * 3.0 - t * 0.8);
    final amp = maxAmp * r.ampScale * edgeEnv * beatEnv;

    // Torsión 3D de la cinta (grosor variable en perspectiva)
    final twist = math.sin(u * math.pi * 2 * r.twistFreq + t * 0.6) *
        strandFactor *
        (maxAmp * 0.34) *
        edgeEnv;

    return midY + ((w1 + w2 + w3) * 0.54 * amp) + twist;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final midY = h * 0.5;
    final maxAmp = h * (0.14 + 0.31 * energy);
    final rect = Offset.zero & size;

    // Resplandor ambiental sutil en el centro
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.75,
          colors: [
            const Color(0xFF8B5CF6).withValues(alpha: 0.14 * (0.4 + 0.6 * energy)),
            const Color(0xFFEC4899).withValues(alpha: 0.08 * energy),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    const steps = 84;
    const strandCount = 10;

    for (final ribbon in _ribbons) {
      final gradient = LinearGradient(colors: ribbon.colors).createShader(rect);

      // 1. Relleno translúcido entre los bordes superior e inferior de la cinta 3D
      final fillPath = Path();
      final topPts = List<Offset>.filled(steps + 1, Offset.zero);
      final botPts = List<Offset>.filled(steps + 1, Offset.zero);

      for (var i = 0; i <= steps; i++) {
        final u = i / steps;
        final x = u * w;
        topPts[i] = Offset(x, _waveY(u, midY, maxAmp, ribbon, -1.0));
        botPts[i] = Offset(x, _waveY(u, midY, maxAmp, ribbon, 1.0));
      }

      fillPath.moveTo(topPts[0].dx, topPts[0].dy);
      for (var i = 1; i <= steps; i++) {
        fillPath.lineTo(topPts[i].dx, topPts[i].dy);
      }
      for (var i = steps; i >= 0; i--) {
        fillPath.lineTo(botPts[i].dx, botPts[i].dy);
      }
      fillPath.close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = gradient
          ..color = Colors.white.withValues(alpha: 0.11 + 0.09 * energy),
      );

      // 2. Costillas transversales sutiles (efecto malla 3D / wireframe)
      final crossPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.65
        ..shader = gradient
        ..color = Colors.white.withValues(alpha: 0.14 + 0.12 * energy);
      for (var i = 0; i <= steps; i += 2) {
        canvas.drawLine(topPts[i], botPts[i], crossPaint);
      }

      // 3. Hebras longitudinales de seda 3D entre ambos bordes
      for (var s = 0; s < strandCount; s++) {
        final frac = -1.0 + (2.0 * s / (strandCount - 1));
        final isEdge = s == 0 || s == strandCount - 1;
        final path = Path();
        for (var i = 0; i <= steps; i++) {
          final u = i / steps;
          final x = u * w;
          final y = _waveY(u, midY, maxAmp, ribbon, frac);
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }

        if (isEdge) {
          // Resplandor luminoso en el borde principal de la onda
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5)
              ..shader = gradient
              ..color = Colors.white.withValues(alpha: 0.38 * (0.4 + 0.6 * energy)),
          );
        }

        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = isEdge ? 1.55 : 0.72
            ..shader = gradient
            ..color = Colors.white.withValues(
              alpha: isEdge ? (0.72 + 0.25 * energy) : (0.22 + 0.20 * energy),
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MeshWave3DPainter oldDelegate) =>
      oldDelegate.waveTime != waveTime || oldDelegate.energy != energy;
}
