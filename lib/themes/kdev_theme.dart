import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Los 3 temas oficiales de K-DEV Music, alineados con el Estudio de Temas de K-DEV Studio.
enum KDevThemeId {
  perlaLunar,
  perlaLunarOscura,
  obsidianaPlateada,
}

class KDevThemeTokens extends ThemeExtension<KDevThemeTokens> {
  const KDevThemeTokens({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.badge,
    required this.isDark,
    required this.background,
    required this.backgroundGradient,
    required this.cardColor,
    required this.cardGradient,
    required this.cardBorder,
    required this.accent,
    required this.accentGradient,
    required this.onAccent,
    required this.textPrimary,
    required this.textMuted,
    required this.waveColors,
    required this.sparkTintA,
    required this.sparkTintB,
    required this.glowColor,
    required this.swatches,
  });

  final KDevThemeId id;
  final String name;
  final String subtitle;
  final String badge;
  final bool isDark;
  final Color background;
  final List<Color> backgroundGradient;
  final Color cardColor;
  final List<Color> cardGradient;
  final Color cardBorder;
  final Color accent;
  final List<Color> accentGradient;
  final Color onAccent;
  final Color textPrimary;
  final Color textMuted;
  final List<Color> waveColors;
  final Color sparkTintA;
  final Color sparkTintB;
  final Color glowColor;
  final List<Color> swatches;

  /// 1. Perla Lunar (Claro)
  static const perlaLunar = KDevThemeTokens(
    id: KDevThemeId.perlaLunar,
    name: 'Perla Lunar',
    subtitle: 'Lavanda perla suave, cristal translúcido y ondas iridiscentes pastel',
    badge: 'CLARA',
    isDark: false,
    background: Color(0xFFF3F1FA),
    backgroundGradient: [
      Color(0xFFEFECFC),
      Color(0xFFF8F9FE),
      Color(0xFFE5EBF6),
      Color(0xFFEAE7F7),
    ],
    cardColor: Color(0xEEFFFFFF),
    cardGradient: [
      Color(0xFAFFFFFF),
      Color(0xEEF7F8FF),
      Color(0xDFE8ECF7),
    ],
    cardBorder: Color(0xFFCDD0DD),
    accent: Color(0xFFCFC4F7),
    accentGradient: [
      Color(0xFFF8F8FF),
      Color(0xFFE3DFF6),
      Color(0xFFCFC4F7),
      Color(0xFFD6E8F6),
    ],
    onAccent: Color(0xFF1D1B2A),
    textPrimary: Color(0xFF1D1B2A),
    textMuted: Color(0xFF525565),
    waveColors: [
      Color(0xFF9CA4C6),
      Color(0xFFFEFEFF),
      Color(0xFF9B91BD),
      Color(0xFFF3EDFF),
      Color(0xFF96B4CD),
      Color(0xFFFCFFFF),
      Color(0xFFAAA5D1),
    ],
    sparkTintA: Color(0xFF9580C2),
    sparkTintB: Color(0xFF7E96BE),
    glowColor: Color(0xAFD3CFEF),
    swatches: [
      Color(0xFFF3F1FA),
      Color(0xFFCFC4F7),
      Color(0xFFD6E8F6),
      Color(0xFF635E7C),
    ],
  );

  /// 2. Perla Lunar Oscura (Oscuro)
  static const perlaLunarOscura = KDevThemeTokens(
    id: KDevThemeId.perlaLunarOscura,
    name: 'Perla Lunar Oscura',
    subtitle: 'Lila noche profundo, morado carbón y destellos estelares',
    badge: 'OSCURA',
    isDark: true,
    background: Color(0xFF161321),
    backgroundGradient: [
      Color(0xFF2B203D),
      Color(0xFF161321),
      Color(0xFF1E182D),
      Color(0xFF342648),
    ],
    cardColor: Color(0xF0211C33),
    cardGradient: [
      Color(0xF5322A46),
      Color(0xF1241E36),
      Color(0xED1C172B),
    ],
    cardBorder: Color(0xFF635675),
    accent: Color(0xFFC4B5FD),
    accentGradient: [
      Color(0xFFC4B5FD),
      Color(0xFF8B74B8),
      Color(0xFF53416E),
    ],
    onAccent: Color(0xFF161321),
    textPrimary: Color(0xFFF3F0FA),
    textMuted: Color(0xFFC7BCD9),
    waveColors: [
      Color(0xFF9CA4C6),
      Color(0xFFFEFEFF),
      Color(0xFFC4B5FD),
      Color(0xFFF3EDFF),
      Color(0xFF96B4CD),
      Color(0xFFAAA5D1),
    ],
    sparkTintA: Color(0xFFD6C4FF),
    sparkTintB: Color(0xFFC3E6FF),
    glowColor: Color(0x698E72BC),
    swatches: [
      Color(0xFF161321),
      Color(0xFF211C33),
      Color(0xFFC4B5FD),
      Color(0xFF635675),
    ],
  );

  /// 3. Obsidiana Plateada (Negro con Plateado - Nuevo)
  static const obsidianaPlateada = KDevThemeTokens(
    id: KDevThemeId.obsidianaPlateada,
    name: 'Obsidiana Plateada',
    subtitle: 'Negro obsidiana puro, grafito metálico y ondas platino cepillado',
    badge: 'NUEVO',
    isDark: true,
    background: Color(0xFF0B0B0D),
    backgroundGradient: [
      Color(0xFF141519),
      Color(0xFF0B0B0D),
      Color(0xFF101114),
      Color(0xFF1A1B20),
    ],
    cardColor: Color(0xF216161A),
    cardGradient: [
      Color(0xF5222329),
      Color(0xF216161A),
      Color(0xEE0F0F12),
    ],
    cardBorder: Color(0x66C0C4CC),
    accent: Color(0xFFE5E7EB),
    accentGradient: [
      Color(0xFFF8FAFC),
      Color(0xFFD1D5DB),
      Color(0xFF9CA3AF),
    ],
    onAccent: Color(0xFF0B0B0D),
    textPrimary: Color(0xFFF4F5F7),
    textMuted: Color(0xFFA7ACB8),
    waveColors: [
      Color(0xFF6B7280),
      Color(0xFFE5E7EB),
      Color(0xFFC0C4CC),
      Color(0xFFFFFFFF),
      Color(0xFF9CA3AF),
      Color(0xFFE5E7EB),
    ],
    sparkTintA: Color(0xFFE5E7EB),
    sparkTintB: Color(0xFFC0C4CC),
    glowColor: Color(0x55C0C4CC),
    swatches: [
      Color(0xFF0B0B0D),
      Color(0xFF16161A),
      Color(0xFFC0C4CC),
      Color(0xFFE5E7EB),
    ],
  );

  static const all = [
    perlaLunar,
    perlaLunarOscura,
    obsidianaPlateada,
  ];

  static KDevThemeTokens fromId(KDevThemeId id) => switch (id) {
        KDevThemeId.perlaLunar => perlaLunar,
        KDevThemeId.perlaLunarOscura => perlaLunarOscura,
        KDevThemeId.obsidianaPlateada => obsidianaPlateada,
      };

  static KDevThemeTokens of(BuildContext context) =>
      Theme.of(context).extension<KDevThemeTokens>() ?? perlaLunar;

  BoxDecoration surfaceDecoration({
    double radius = 22,
    bool accentSurface = false,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: accentSurface ? accentGradient : cardGradient,
      ),
      border: Border.all(
        color: accentSurface
            ? (isDark ? accent.withValues(alpha: 0.7) : cardBorder)
            : cardBorder,
        width: 0.95,
      ),
      boxShadow: [
        BoxShadow(
          color: isDark
              ? const Color(0x52000000)
              : const Color(0x18474A67),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  ThemeData toThemeData() {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    ).copyWith(
      primary: accent,
      onPrimary: onAccent,
      surface: cardColor,
      onSurface: textPrimary,
      onSurfaceVariant: textMuted,
      outline: cardBorder,
      outlineVariant: cardBorder.withValues(alpha: 0.5),
      surfaceContainerHighest: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.black.withValues(alpha: 0.06),
    );

    final baseText = GoogleFonts.manropeTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: baseText.copyWith(
        headlineSmall: baseText.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: accent,
        inactiveTrackColor: textMuted.withValues(alpha: 0.25),
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.18),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: cardBorder),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      extensions: [this],
    );
  }

  @override
  KDevThemeTokens copyWith() => this;

  @override
  KDevThemeTokens lerp(ThemeExtension<KDevThemeTokens>? other, double t) {
    if (other is! KDevThemeTokens) return this;
    return t < 0.5 ? this : other;
  }
}
