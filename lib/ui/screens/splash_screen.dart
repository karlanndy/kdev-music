import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import '../../services/library_controller.dart';
import '../../themes/theme_controller.dart';
import 'home_screen.dart';

/// Pantalla de carga cinemática (Splash Screen) en fondo negro obsidiana (#0B0B0D)
/// con 4 fases de animación, sonido de inicio estéreo y precarga en segundo plano.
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
      await _chimePlayer!.setVolume(72.0);
      await _chimePlayer!.open(Media(assetUri), play: true);
    } catch (_) {
      // Silencio seguro si el dispositivo no tiene salida de audio disponible.
    }
  }

  Future<void> _preloadAppResources() async {
    try {
      await ThemeController.instance.init();
      if (mounted) setState(() => _statusText = 'Cargando biblioteca...');
      await LibraryController.instance.load();
      if (mounted) setState(() => _statusText = 'Preparando reproductor...');
    } catch (_) {
      // Continúa hacia HomeScreen incluso si ocurre un error no crítico.
    }
  }

  Future<void> _runSequence() async {
    unawaited(_playSplashChime());
    final preloadFuture = _preloadAppResources();
    final animFuture = _controller.forward().orCancel.catchError((_) {});

    await Future.wait([preloadFuture, animFuture]);
    if (!mounted || _navigated) return;
    _navigated = true;

    // Desvanecimiento suave del sonido antes de entrar al reproductor
    try {
      await _chimePlayer?.setVolume(0);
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

          // Fase 1: Aparición y escala suave (0.7 -> 1.0)
          final appearT = Curves.easeOutCubic.transform((t / 0.35).clamp(0.0, 1.0));
          final logoScale = 0.7 + 0.3 * appearT;
          final logoOpacity = appearT;

          // Fase 2: Barrido diagonal de luz metálica (Shimmer)
          final shimmerT = ((t - 0.25) / 0.50).clamp(0.0, 1.0);
          final shimmerPos = -1.2 + shimmerT * 3.4;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Fondo negro obsidiana + anillos concéntricos iridiscentes y partículas
              CustomPaint(
                painter: _SplashLightPainter(progress: t),
              ),

              // Contenido central
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),

                    // Logo central con escala + shimmer diagonal
                    Opacity(
                      opacity: logoOpacity,
                      child: Transform.scale(
                        scale: logoScale,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _DiagonalShimmerMask(
                              position: shimmerPos,
                              active: t >= 0.22 && t <= 0.85,
                              child: Container(
                                width: 148,
                                height: 148,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(34),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _lavender.withValues(
                                        alpha: 0.22 + 0.16 * math.sin(t * math.pi * 2),
                                      ),
                                      blurRadius: 36,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(34),
                                  child: Image.asset(
                                    'assets/images/k_dev_music_icon.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Tipografía K-DEV MUSIC con barrido cromado
                            _DiagonalShimmerMask(
                              position: shimmerPos,
                              active: t >= 0.25 && t <= 0.90,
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
                                      'K-DEV MUSIC',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 3.4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // Fase 3: Mini ecualizador pulsante
                                  _PulsingAudioBars(progress: t),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Fase 4: Barra de progreso iridiscente + Cargando... + K-DEV STUDIO
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 44),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                height: 4,
                                width: double.infinity,
                                color: Colors.white.withValues(alpha: 0.10),
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: t.clamp(0.02, 1.0),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          _lavender,
                                          _silver,
                                          Color(0xFFA78BFA),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '$_statusText ${(t * 100).round()}%',
                              style: TextStyle(
                                color: _silver.withValues(alpha: 0.72),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'K-DEV STUDIO',
                              style: TextStyle(
                                color: _lavender.withValues(alpha: 0.58),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 3.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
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
            Color(0x70FFFFFF),
            Color(0x90E5E7EB),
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
    return SizedBox(
      height: 22,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(count, (i) {
          final centerDist = (i - (count - 1) / 2).abs();
          final wave = 0.35 +
              0.65 *
                  (0.5 + 0.5 * math.sin(progress * math.pi * 8 + i * 0.9));
          final h = (20 - centerDist * 2.4) * wave;
          return Container(
            width: 3.2,
            height: h.clamp(4.0, 20.0),
            margin: const EdgeInsets.symmetric(horizontal: 2.2),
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
    );
  }
}

class _SplashLightPainter extends CustomPainter {
  const _SplashLightPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.44);
    final maxR = math.min(size.width, size.height) * 0.46;

    // Resplandor radial central sutil
    final glowRect = Rect.fromCircle(center: center, radius: maxR * 1.1);
    canvas.drawCircle(
      center,
      maxR * 1.1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0x36C4B5FD),
            const Color(0x14C0C4CC),
            Colors.transparent,
          ],
        ).createShader(glowRect),
    );

    // Fase 1: Anillos concéntricos expandiéndose en lavanda y plata
    for (var i = 0; i < 4; i++) {
      final ringT = ((progress * 1.4 - i * 0.22) % 1.0).clamp(0.0, 1.0);
      final radius = 58 + ringT * maxR;
      final alpha = (1.0 - ringT) * 0.32;
      final color = i.isEven ? const Color(0xFFC4B5FD) : const Color(0xFFE5E7EB);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = color.withValues(alpha: alpha),
      );
    }

    // Fase 3: Partículas luminosas flotantes alrededor del logo
    final sparkPaint = Paint();
    for (var i = 0; i < 18; i++) {
      final angle = i * 2.39996 + progress * 1.6;
      final dist = 74 + (i % 5) * 26 + 18 * math.sin(progress * math.pi * 2 + i);
      final pos = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist * 0.85,
      );
      final pulse = 0.4 + 0.6 * math.sin(progress * math.pi * 6 + i);
      final r = (i % 3 == 0 ? 2.6 : 1.6) * pulse;
      sparkPaint.color = (i.isEven ? const Color(0xFFC4B5FD) : Colors.white)
          .withValues(alpha: 0.25 + 0.55 * pulse);
      canvas.drawCircle(pos, r, sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashLightPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
