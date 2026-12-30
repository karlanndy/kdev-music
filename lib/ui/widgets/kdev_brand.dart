import 'package:flutter/material.dart';
import '../../themes/kdev_theme.dart';

/// Encabezado compacto (32dp) con el isotipo y tipografía "K-DEV Music"
/// con acabado metálico plateado para la barra superior de la app.
class KDevHeaderBrand extends StatelessWidget {
  const KDevHeaderBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            'assets/images/k_dev_music_icon.png',
            width: 32,
            height: 32,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(colors: tokens.accentGradient),
              ),
              child: Icon(
                Icons.music_note_rounded,
                size: 18,
                color: tokens.onAccent,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: tokens.isDark
                  ? const [
                      Color(0xFFFFFFFF),
                      Color(0xFFE5E7EB),
                      Color(0xFFA8B0C2),
                    ]
                  : const [
                      Color(0xFF2D2B42),
                      Color(0xFF5A567A),
                      Color(0xFF1D1B2A),
                    ],
            ).createShader(bounds),
            child: const Text(
              'K-DEV Music',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Marca de agua / Isotipo completo para "Estudio de temas" y "Acerca de".
class KDevStudioWatermark extends StatelessWidget {
  const KDevStudioWatermark({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    final iconSize = compact ? 64.0 : 96.0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: compact ? 14 : 22,
      ),
      decoration: tokens.surfaceDecoration(radius: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/k_dev_music_icon.png',
              width: iconSize,
              height: iconSize,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 10),
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: tokens.isDark
                  ? const [
                      Color(0xFFFFFFFF),
                      Color(0xFFC4B5FD),
                      Color(0xFFC0C4CC),
                    ]
                  : const [
                      Color(0xFF1D1B2A),
                      Color(0xFF635E7C),
                      Color(0xFF1D1B2A),
                    ],
            ).createShader(bounds),
            child: const Text(
              'K-DEV MUSIC - K-DEV STUDIO',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
