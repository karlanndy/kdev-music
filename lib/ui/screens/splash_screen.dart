import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import '../../services/library_controller.dart';
import '../../themes/theme_controller.dart';
import 'home_screen.dart';

/// Pantalla de carga cinemática (Splash Screen) en fondo negro obsidiana (#0B0B0D)
/// con haces de luz volumétricos, destello anamórfico horizontal, anillos
/// concéntricos luminosos, barra con punto de luz y precarga en segundo plano.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _obsidian = Color(0xFF0B0B0D);
  static const _lavender = Color(0xFFC4B5FD);
  static const _silver = Color(0xFFE5E7EB);

  late final AnimationController _controller;
  Player? _chimePlayer;
  bool _chimeStarted = false;
  bool _navigated = false;
  String _statusText = 'Cargando...';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _runSequence();
  }

  Future<void> _playSplashChime() async {
    if (_chimeStarted) return;
    _chimeStarted = true;
    try {
      String assetUri = 'asset:///assets/audio/kdev_splash_chime.mp3';
      try {
        await rootBundle.load('assets/audio/kdev_splash_chime.mp3');
      } catch (_) {
        assetUri = 'asset:///assets/audio/kdev_splash_chime.wav';
      }
      _chimePlayer = Player();
      await _chimePlayer!.setVolume(70.0);
      await _chimePlayer!.open(Media(assetUri), play: true);
    } catch (_) {}
  }

  Future<void> _preloadAppResources() async {
    try {
      await ThemeController.instance.init();
      await LibraryController.instance.load();
    } catch (_) {}
  }

  Future<void> _runSequence() async {
    unawaited(_playSplashChime());
    final preloadFuture = _preloadAppResources();
    final animFuture = _controller.forward().orCancel.catchError((_) {});

    await Future.wait([preloadFuture, animFuture]);
    if (!mounted || _navigated) return;
    _navigated = true;

    // Liberar limpiamente el reproductor del chime antes de pasar al reproductor principal
    try {
      await _chimePlayer?.stop();
      await _chimePlayer?.dispose();
      _chimePlayer = null;
    } catch (_) {}

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _chimePlayer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _obsidian,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;

          // Fase 1: Aparición y escala suave (0.76 -> 1.0)
          final appearT = Curves.easeOutCubic.transform((t / 0.34).clamp(0.0, 1.0));
          final logoScale = 0.76 + 0.24 * appearT;
          final logoOpacity = appearT;

          // Fase 2: Barrido diagonal metálico (Shimmer)
          final shimmerT = ((t - 0.22) / 0.52).clamp(0.0, 1.0);
          final shimmerPos = -1.2 + shimmerT * 3.4;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Resplandor cinemático: haces diagonales, flare horizontal y anillos concéntricos
              CustomPaint(
                painter: _CinematicSplashGlowPainter(progress: t),
              ),

              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),

                    // Logo squircle central con resplandor y destellos en esquinas
                    Opacity(
                      opacity: logoOpacity,
                      child: Transform.scale(
                        scale: logoScale,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                _DiagonalShimmerMask(
                                  position: shimmerPos,
                                  active: t >= 0.20 && t <= 0.88,
                                  child: Container(
                                    width: 176,
                                    height: 176,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(40),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _lavender.withValues(
                                            alpha: 0.35 +
                                                0.18 * math.sin(t * math.pi * 2),
                                          ),
                                          blurRadius: 48,
                                          spreadRadius: 6,
                                        ),
                                        BoxShadow(
                                          color: Colors.white.withValues(
                                            alpha: 0.14,
                                          ),
                                          blurRadius: 22,
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(40),
                                      child: Image.asset(
                                        'assets/images/k_dev_music_icon.png',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                // Destellos estelares en esquinas superior izquierda e inferior derecha
                                Positioned(
                                  top: -8,
                                  left: -6,
                                  child: _CornerStarGlint(
                                    size: 28,
                                    pulse: 0.65 +
                                        0.35 * math.sin(t * math.pi * 5),
                                  ),
                                ),
                                Positioned(
                                  bottom: -8,
                                  right: -6,
                                  child: _CornerStarGlint(
                                    size: 26,
                                    pulse: 0.65 +
                                        0.35 * math.cos(t * math.pi * 5 + 1.2),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 26),

                            // Tipografía K-DEV MUSIC metálica
                            _DiagonalShimmerMask(
                              position: shimmerPos,
                              active: t >= 0.24 && t <= 0.92,
                              child: Column(
                                children: [
                                  ShaderMask(
                                    shaderCallback: (bounds) =>
                                        const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xFFFFFFFF),
                                        Color(0xFFE5E7EB),
                                        Color(0xFF9CA3AF),
                                      ],
                                    ).createShader(bounds),
                                    child: const Text(
                                      'K-DEV',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 36,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 5.0,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'M U S I C',
                                    style: TextStyle(
                                      color: _silver.withValues(alpha: 0.92),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 6.0,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _PulsingAudioBars(progress: t),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Barra de carga con borde fino, gradiente iridiscente y punto luminoso
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 48),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Column(
                          children: [
                            _GlowingProgressBar(value: t.clamp(0.03, 1.0)),
                            const SizedBox(height: 12),
                            Text(
                              _statusText,
                              style: TextStyle(
                                color: _silver.withValues(alpha: 0.72),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 34,
                                  height: 1,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        _silver.withValues(alpha: 0.45),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    '•  K-DEV STUDIO  •',
                                    style: TextStyle(
                                      color: _silver.withValues(alpha: 0.56),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 2.6,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 34,
                                  height: 1,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        _silver.withValues(alpha: 0.45),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GlowingProgressBar extends StatelessWidget {
  const _GlowingProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final fillW = (w * value).clamp(8.0, w);
        return SizedBox(
          height: 14,
          child: Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 6,
                width: w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.white.withValues(alpha: 0.06),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                    width: 0.9,
                  ),
                ),
              ),
              Container(
                height: 6,
                width: fillW,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF93C5FD),
                      Color(0xFFE5E7EB),
                      Color(0xFFC4B5FD),
                    ],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x99C4B5FD),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: (fillW - 6).clamp(0.0, w - 12),
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFC4B5FD),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CornerStarGlint extends StatelessWidget {
  const _CornerStarGlint({required this.size, required this.pulse});

  final double size;
  final double pulse;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _StarGlintPainter(pulse: pulse),
    );
  }
}

class _StarGlintPainter extends CustomPainter {
  const _StarGlintPainter({required this.pulse});

  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * 0.5 * pulse;
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.92 * pulse),
          const Color(0xFFC4B5FD).withValues(alpha: 0.45 * pulse),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, glow);

    final star = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r);
    canvas.drawPath(star, Paint()..color = Colors.white.withValues(alpha: pulse));
  }

  @override
  bool shouldRepaint(covariant _StarGlintPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}

class _DiagonalShimmerMask extends StatelessWidget {
  const _DiagonalShimmerMask({
    required this.position,
    required this.active,
    required this.child,
  });

  final double position;
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment(position - 0.55, -0.6),
          end: Alignment(position + 0.55, 0.6),
          colors: const [
            Colors.transparent,
            Color(0x75FFFFFF),
            Color(0x95E5E7EB),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 0.55, 1.0],
        ).createShader(bounds);
      },
      child: child,
    );
  }
}

class _PulsingAudioBars extends StatelessWidget {
  const _PulsingAudioBars({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    const count = 9;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                const Color(0xFFC4B5FD).withValues(alpha: 0.65),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 22,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(count, (i) {
              final centerDist = (i - (count - 1) / 2).abs();
              final wave = 0.38 +
                  0.62 *
                      (0.5 + 0.5 * math.sin(progress * math.pi * 8 + i * 0.9));
              final h = (20 - centerDist * 2.5) * wave;
              return Container(
                width: 2.8,
                height: h.clamp(4.0, 20.0),
                margin: const EdgeInsets.symmetric(horizontal: 1.8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE5E7EB), Color(0xFFC4B5FD)],
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 36,
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFC4B5FD).withValues(alpha: 0.65),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CinematicSplashGlowPainter extends CustomPainter {
  const _CinematicSplashGlowPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    final maxR = math.max(size.width, size.height) * 0.55;
    final breath = 0.88 + 0.12 * math.sin(progress * math.pi * 3);

    // 1. Resplandor radial profundo violeta/lavanda
    canvas.drawCircle(
      center,
      maxR * 0.85,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.fromRGBO(196, 181, 253, 0.34 * breath),
            Color.fromRGBO(139, 92, 246, 0.16 * breath),
            Color.fromRGBO(11, 11, 13, 0.0),
          ],
          stops: const [0.0, 0.42, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: maxR * 0.85)),
    );

    // 2. Haces de luz volumétricos diagonales (rayos desde el centro)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    for (final angleDeg in const [-42.0, -18.0, 26.0, 52.0, 142.0, 165.0]) {
      canvas.save();
      canvas.rotate(angleDeg * math.pi / 180.0);
      final beamRect = Rect.fromLTWH(0, -34, maxR * 0.9, 68);
      final beamPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFFC4B5FD).withValues(alpha: 0.14 * breath),
            const Color(0xFFE5E7EB).withValues(alpha: 0.05 * breath),
            Colors.transparent,
          ],
        ).createShader(beamRect);
      canvas.drawRect(beamRect, beamPaint);
      canvas.restore();
    }
    canvas.restore();

    // 3. Destello anamórfico horizontal brillante detrás del ícono
    final flareRect = Rect.fromCenter(
      center: center,
      width: size.width * 1.05,
      height: 54,
    );
    canvas.drawOval(
      flareRect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.55,
          colors: [
            Colors.white.withValues(alpha: 0.48 * breath),
            const Color(0xFFC4B5FD).withValues(alpha: 0.28 * breath),
            Colors.transparent,
          ],
        ).createShader(flareRect),
    );
    final thinFlare = Rect.fromCenter(
      center: center,
      width: size.width,
      height: 4.5,
    );
    canvas.drawRect(
      thinFlare,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            const Color(0xFFC4B5FD).withValues(alpha: 0.55 * breath),
            Colors.white.withValues(alpha: 0.85 * breath),
            const Color(0xFFC4B5FD).withValues(alpha: 0.55 * breath),
            Colors.transparent,
          ],
        ).createShader(thinFlare),
    );

    // 4. Anillos concéntricos luminosos (ondas de eco de luz alrededor del logo)
    for (var i = 0; i < 6; i++) {
      final baseR = 96.0 + i * 28.0 + (progress * 18.0 % 28.0);
      final fade = (1.0 - (i / 6.0)).clamp(0.0, 1.0);
      final ringColor = i.isEven ? const Color(0xFFC4B5FD) : const Color(0xFFE5E7EB);
      canvas.drawCircle(
        center,
        baseR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i < 2 ? 2.2 : 1.2
          ..color = ringColor.withValues(alpha: 0.34 * fade * breath),
      );
    }

    // 5. Partículas estelares flotantes
    final sparkPaint = Paint();
    for (var i = 0; i < 28; i++) {
      final angle = i * 2.39996 + progress * 0.9;
      final dist = 82 + (i % 7) * 32 + 12 * math.sin(progress * math.pi * 2 + i);
      final pos = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist * 0.9,
      );
      final pulse = 0.35 + 0.65 * math.sin(progress * math.pi * 6 + i);
      final r = (i % 4 == 0 ? 2.4 : 1.3) * pulse;
      sparkPaint.color = (i.isEven ? const Color(0xFFC4B5FD) : Colors.white)
          .withValues(alpha: 0.25 + 0.65 * pulse);
      canvas.drawCircle(pos, r, sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CinematicSplashGlowPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
