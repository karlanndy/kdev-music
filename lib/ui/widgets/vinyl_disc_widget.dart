import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../themes/kdev_theme.dart';
import '../../themes/theme_controller.dart';

/// Disco giratorio exclusivo K-DEV Music rodeado de 4 estilos de visualizadores
/// reactivos sincronizados con la reproducción y el tema/color activo.
class VinylDiscWidget extends StatefulWidget {
  const VinylDiscWidget({
    super.key,
    required this.isPlaying,
    this.size = 180,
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
  static const _discAsset = 'assets/images/kdev_music_disc.png';

  late final AnimationController _discController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..addStatusListener(_handleDiscStatus);

  late final AnimationController _flow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  late final AnimationController _energy = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: 0.0,
  )..addStatusListener(_handleEnergyStatus);

  bool _reduce = false;

  void _handleDiscStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        mounted &&
        widget.isPlaying &&
        !_reduce) {
      _discController.repeat();
    }
  }

  void _handleEnergyStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !widget.isPlaying) {
      _flow.stop(canceled: false);
    }
  }

  void _syncAnimations() {
    if (widget.isPlaying && !_reduce) {
      if (!_discController.isAnimating) {
        final current = _discController.value;
        if (current >= 1.0) {
          _discController.repeat();
        } else {
          // Reanuda en sentido horario (0.0 -> 1.0) desde el ángulo exacto.
          _discController.forward(from: current);
        }
      }
      if (!_flow.isAnimating) {
        _flow.repeat();
      }
      if (_energy.status != AnimationStatus.forward && _energy.value < 1.0) {
        _energy.forward();
      }
    } else {
      if (_discController.isAnimating) {
        _discController.stop(canceled: false);
      }
      if (_reduce) {
        _energy.value = 0.0;
        _flow.stop(canceled: false);
      } else if (_energy.status != AnimationStatus.reverse &&
          _energy.value > 0.0) {
        _energy.reverse();
      } else if (_energy.value == 0.0 && _flow.isAnimating) {
        _flow.stop(canceled: false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _energy.value = widget.isPlaying ? 1.0 : 0.0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.disableAnimationsOf(context);
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant VinylDiscWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      _syncAnimations();
    }
  }

  @override
  void dispose() {
    _discController.removeStatusListener(_handleDiscStatus);
    _energy.removeStatusListener(_handleEnergyStatus);
    _discController.dispose();
    _flow.dispose();
    _energy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;
    final tokens = KDevThemeTokens.of(context);
    final stageHeight = widget.size;
    final discDiameter = (widget.size * 0.72).clamp(96.0, 152.0);
    final cachePx = (discDiameter * MediaQuery.devicePixelRatioOf(context))
        .ceil()
        .clamp(160, 1024);

    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        final waveStyle = themeController.waveStyle;
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            width: double.infinity,
            height: stageHeight,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Fondo sutil del escenario del visualizador
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: RadialGradient(
                        radius: 0.85,
                        colors: [
                          tokens.glowColor.withValues(
                            alpha: tokens.isDark ? 0.20 : 0.24,
                          ),
                          tokens.background.withValues(
                            alpha: tokens.isDark ? 0.42 : 0.22,
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                // Visualizador reactivo seleccionado (quieto en reposo al pausar)
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_flow, _energy]),
                      builder: (_, __) {
                        final t = _flow.value * math.pi * 2;
                        final energy =
                            Curves.easeOutCubic.transform(_energy.value);
                        final songSec =
                            (widget.positionMs / 1000.0) * widget.speed;
                        final waveTime =
                            t * (0.45 + 1.15 * energy) + songSec * 1.1 * energy;

                        final painter = switch (waveStyle) {
                          WaveVisualizerStyle.rhythmBars =>
                            _RhythmBarsPainter(
                              tokens: tokens,
                              waveTime: waveTime,
                              energy: energy,
                              discDiameter: discDiameter,
                            ),
                          WaveVisualizerStyle.smoothSpectrum =>
                            _SmoothSpectrumPainter(
                              tokens: tokens,
                              waveTime: waveTime,
                              energy: energy,
                            ),
                          WaveVisualizerStyle.circularWave =>
                            _CircularWavePainter(
                              tokens: tokens,
                              waveTime: waveTime,
                              energy: energy,
                              discDiameter: discDiameter,
                            ),
                          WaveVisualizerStyle.particles =>
                            _ParticlesWavePainter(
                              tokens: tokens,
                              waveTime: waveTime,
                              energy: energy,
                              discDiameter: discDiameter,
                            ),
                        };
                        return CustomPaint(painter: painter);
                      },
                    ),
                  ),
                ),

                // Disco giratorio exclusivo K-DEV (sentido horario 0.0 -> 1.0)
                Container(
                  width: discDiameter,
                  height: discDiameter,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: tokens.glowColor.withValues(
                          alpha: tokens.isDark ? 0.55 : 0.42,
                        ),
                        blurRadius: discDiameter * 0.22,
                        spreadRadius: discDiameter * 0.01,
                      ),
                      BoxShadow(
                        color: tokens.accent.withValues(
                          alpha: tokens.isDark ? 0.26 : 0.20,
                        ),
                        blurRadius: discDiameter * 0.12,
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: tokens.isDark ? 0.46 : 0.22,
                        ),
                        blurRadius: discDiameter * 0.14,
                        offset: Offset(0, discDiameter * 0.05),
                      ),
                    ],
                  ),
                  child: RepaintBoundary(
                    child: RotationTransition(
                      turns: _discController,
                      child: ClipOval(
                        child: Image.asset(
                          _discAsset,
                          width: discDiameter,
                          height: discDiameter,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                          cacheWidth: cachePx,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 1. Barras de Ritmo: barras verticales simétricas con degradado y brillo suave.
class _RhythmBarsPainter extends CustomPainter {
  const _RhythmBarsPainter({
    required this.tokens,
    required this.waveTime,
    required this.energy,
    required this.discDiameter,
  });

  final KDevThemeTokens tokens;
  final double waveTime;
  final double energy;
  final double discDiameter;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final midY = h / 2;
    const barCount = 28;
    final slot = w / (barCount + 2);
    final barW = (slot * 0.52).clamp(2.5, 6.0);
    final primary = tokens.accent;
    final secondary = tokens.sparkTintB;
    final highlight = Color.lerp(primary, Colors.white, 0.45)!;

    for (var i = 0; i < barCount; i++) {
      final sym = (i - (barCount - 1) / 2).abs() / (barCount / 2);
      final x = slot * (i + 1.5);
      final distFromCenter = (x - w / 2).abs();
      // Suave atenuación justo detrás del disco para resaltar los lados
      final sideBoost = (distFromCenter / (discDiameter * 0.65)).clamp(0.45, 1.0);
      final waveA = 0.5 + 0.5 * math.sin(waveTime * 2.1 + sym * 5.2);
      final waveB = 0.5 + 0.5 * math.cos(waveTime * 1.4 - i * 0.45);
      final idleH = h * (0.10 + 0.08 * (1 - sym));
      final activeH =
          h * (0.14 + 0.64 * (0.62 * waveA + 0.38 * waveB) * (1 - sym * 0.42));
      final barH = (idleH + (activeH - idleH) * energy) * sideBoost;

      final rrect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, midY), width: barW, height: barH),
        Radius.circular(barW / 2),
      );
      final grad = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [highlight, primary, secondary, primary, highlight],
      ).createShader(rrect.outerRect);

      if (energy > 0.05) {
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = grad
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
            ..color = Colors.white.withValues(alpha: 0.28 * energy),
        );
      }
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = grad
          ..color = Colors.white.withValues(alpha: 0.35 + 0.58 * energy),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RhythmBarsPainter old) =>
      old.waveTime != waveTime ||
      old.energy != energy ||
      old.discDiameter != discDiameter ||
      old.tokens.accent != tokens.accent ||
      old.tokens.sparkTintB != tokens.sparkTintB;
}

/// 2. Espectro Suave: ondas sinusoidales fluidas entrelazadas con luz translúcida.
class _SmoothSpectrumPainter extends CustomPainter {
  const _SmoothSpectrumPainter({
    required this.tokens,
    required this.waveTime,
    required this.energy,
  });

  final KDevThemeTokens tokens;
  final double waveTime;
  final double energy;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final midY = h * 0.5;
    final rect = Offset.zero & size;
    final shader = LinearGradient(colors: tokens.waveColors).createShader(rect);
    const steps = 72;

    for (var k = 0; k < 5; k++) {
      final depth = k / 4;
      final phase = waveTime * (k.isEven ? 1.15 : -0.9) + k * 1.3;
      final path = Path();
      for (var i = 0; i <= steps; i++) {
        final u = i / steps;
        final env = 0.22 + 0.78 * math.sin(u * math.pi);
        final amp = h * (0.08 + 0.24 * energy) * env * (0.65 + 0.35 * depth);
        final y = midY +
            (depth - 0.5) * h * 0.12 +
            (math.sin(u * math.pi * (3.0 + k * 0.7) + phase) +
                    0.42 * math.cos(u * math.pi * (5.5 + k * 0.5) - phase)) *
                amp;
        if (i == 0) {
          path.moveTo(0, y);
        } else {
          path.lineTo(u * w, y);
        }
      }

      if (k.isEven) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5.5 + 3.0 * energy
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5)
            ..shader = shader
            ..color = Colors.white.withValues(alpha: 0.18 + 0.24 * energy),
        );
      }

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = k.isEven ? 1.8 : 1.1
          ..shader = shader
          ..color = Colors.white.withValues(
            alpha: (0.28 + 0.22 * depth) + 0.35 * energy,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SmoothSpectrumPainter old) =>
      old.waveTime != waveTime ||
      old.energy != energy ||
      old.tokens.accent != tokens.accent ||
      old.tokens.sparkTintB != tokens.sparkTintB;
}

/// 3. Onda Circular: halo/anillo de ondas pulsantes alrededor del disco K-DEV.
class _CircularWavePainter extends CustomPainter {
  const _CircularWavePainter({
    required this.tokens,
    required this.waveTime,
    required this.energy,
    required this.discDiameter,
  });

  final KDevThemeTokens tokens;
  final double waveTime;
  final double energy;
  final double discDiameter;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = size.center(Offset.zero);
    final baseR = discDiameter * 0.52;
    final maxReach = math.min(size.width, size.height) * 0.49;
    final colors = tokens.waveColors;
    final sweep = SweepGradient(
      colors: [...colors, colors.first],
    ).createShader(Rect.fromCircle(center: center, radius: maxReach));

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Anillos orgánicos pulsantes alrededor del disco
    final path = Path();
    for (var k = 0; k < 5; k++) {
      final frac = k / 4;
      final r = baseR + (maxReach - baseR) * (0.22 + 0.78 * frac);
      final phase = waveTime * (k.isEven ? 1.05 : -0.82) + k * 1.15;
      path.reset();
      const segs = 96;
      for (var i = 0; i <= segs; i++) {
        final a = (math.pi * 2) * i / segs;
        final ripple =
            (0.02 + 0.085 * energy) * math.sin(4 * a + phase) +
            (0.01 + 0.045 * energy) * math.cos(7 * a - phase * 1.5);
        final rr = r * (1.0 + ripple);
        final pt = Offset(math.cos(a) * rr, math.sin(a) * rr);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();

      if (k == 1 || k == 3) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.5 + 2.5 * energy
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
            ..shader = sweep
            ..color = Colors.white.withValues(alpha: 0.16 + 0.22 * energy),
        );
      }

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = k.isEven ? 1.7 : 1.0
          ..shader = sweep
          ..color = Colors.white.withValues(
            alpha: (0.45 - 0.16 * frac) + 0.36 * energy,
          ),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CircularWavePainter old) =>
      old.waveTime != waveTime ||
      old.energy != energy ||
      old.discDiameter != discDiameter ||
      old.tokens.accent != tokens.accent ||
      old.tokens.sparkTintB != tokens.sparkTintB;
}

/// 4. Partículas: destellos y partículas suaves que flotan y pulsan alrededor del disco.
class _ParticlesWavePainter extends CustomPainter {
  const _ParticlesWavePainter({
    required this.tokens,
    required this.waveTime,
    required this.energy,
    required this.discDiameter,
  });

  final KDevThemeTokens tokens;
  final double waveTime;
  final double energy;
  final double discDiameter;

  static void _drawSpark(Canvas canvas, Offset c, double r, Paint paint) {
    final star = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r);
    canvas.drawPath(star, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = size.center(Offset.zero);
    final baseR = discDiameter * 0.54;
    final maxRx = size.width * 0.46;
    final maxRy = size.height * 0.45;
    final colors = tokens.waveColors;
    final paint = Paint();

    // Halo sutil detrás de las partículas
    canvas.drawCircle(
      center,
      baseR * (1.2 + 0.18 * energy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = tokens.accent.withValues(alpha: 0.22 + 0.24 * energy),
    );

    const count = 36;
    for (var i = 0; i < count; i++) {
      final goldenAngle = i * 2.39996;
      final orbit = goldenAngle + waveTime * (i.isEven ? 0.24 : -0.18);
      final band = (i % 6) / 5.0;
      final pulse = 0.5 + 0.5 * math.sin(waveTime * 2.8 + i * 1.7);
      final rx = baseR + (maxRx - baseR) * (0.2 + 0.8 * band);
      final ry = baseR + (maxRy - baseR) * (0.18 + 0.82 * band);
      final drift = 1.0 + (0.04 + 0.10 * energy) * math.sin(waveTime * 1.6 + i);
      final pos = Offset(
        center.dx + math.cos(orbit) * rx * drift,
        center.dy + math.sin(orbit) * ry * drift,
      );
      final tint = colors[i % colors.length];
      final radius = (1.6 + 2.6 * pulse) * (0.75 + 0.65 * energy);

      // Resplandor difuso
      paint
        ..color = tint.withValues(alpha: (0.14 + 0.22 * pulse) * (0.45 + 0.55 * energy))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(pos, radius * 2.1, paint);

      // Núcleo brillante o estrella de 4 puntas
      paint
        ..maskFilter = null
        ..color = Color.lerp(tint, Colors.white, 0.55)!
            .withValues(alpha: 0.42 + 0.52 * pulse);
      if (i % 4 == 0) {
        _drawSpark(canvas, pos, radius * 2.1, paint);
      } else {
        canvas.drawCircle(pos, radius * 0.72, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesWavePainter old) =>
      old.waveTime != waveTime ||
      old.energy != energy ||
      old.discDiameter != discDiameter ||
      old.tokens.accent != tokens.accent ||
      old.tokens.sparkTintB != tokens.sparkTintB;
}
