import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Los 7 temas oficiales de K-DEV Music.
enum KDevThemeId {
  perlaLunar,
  perlaLunarOscura,
  obsidianaPlateada,
  auroraBoreal,
  sunsetGold,
  cyberNeon,
  auraVioleta,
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
    subtitle: 'Negro y plata con acentos lila apagado y destellos estelares',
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

  /// 3. Obsidiana Plateada (Negro con Plateado)
  static const obsidianaPlateada = KDevThemeTokens(
    id: KDevThemeId.obsidianaPlateada,
    name: 'Obsidiana Plateada',
    subtitle: 'Negro obsidiana puro, grafito metálico y ondas platino cepillado',
    badge: 'PLATA',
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

  /// 4. Aurora Boreal (Verde esmeralda / Turquesa profundo + Cian / Menta)
  static const auroraBoreal = KDevThemeTokens(
    id: KDevThemeId.auroraBoreal,
    name: 'Aurora Boreal',
    subtitle: 'Verde esmeralda, turquesa profundo y acentos cian y menta',
    badge: 'NUEVO',
    isDark: true,
    background: Color(0xFF06181A),
    backgroundGradient: [
      Color(0xFF06181A),
      Color(0xFF0B2B2E),
      Color(0xFF0F3C3D),
      Color(0xFF071418),
    ],
    cardColor: Color(0xEE0C2327),
    cardGradient: [
      Color(0xF2123338),
      Color(0xEE0C2327),
      Color(0xEB08191C),
    ],
    cardBorder: Color(0x5E2DD4BF),
    accent: Color(0xFF2DD4BF),
    accentGradient: [
      Color(0xFF34D399),
      Color(0xFF2DD4BF),
      Color(0xFF22D3EE),
    ],
    onAccent: Color(0xFF052220),
    textPrimary: Color(0xFFECFEFF),
    textMuted: Color(0xFF99D1CC),
    waveColors: [
      Color(0xFF0D9488),
      Color(0xFF34D399),
      Color(0xFF2DD4BF),
      Color(0xFFA7F3D0),
      Color(0xFF22D3EE),
      Color(0xFF2DD4BF),
    ],
    sparkTintA: Color(0xFF34D399),
    sparkTintB: Color(0xFF22D3EE),
    glowColor: Color(0x662DD4BF),
    swatches: [
      Color(0xFF06181A),
      Color(0xFF0F3C3D),
      Color(0xFF2DD4BF),
      Color(0xFF34D399),
    ],
  );

  /// 5. Sunset Gold / Ámbar (Negro cálido + Dorados / Ámbar metálicos)
  static const sunsetGold = KDevThemeTokens(
    id: KDevThemeId.sunsetGold,
    name: 'Sunset Gold',
    subtitle: 'Negro cálido con tonos dorados y ámbar metálicos',
    badge: 'NUEVO',
    isDark: true,
    background: Color(0xFF14100A),
    backgroundGradient: [
      Color(0xFF14100A),
      Color(0xFF21180E),
      Color(0xFF2C1E10),
      Color(0xFF100B07),
    ],
    cardColor: Color(0xEE1F1710),
    cardGradient: [
      Color(0xF22D2116),
      Color(0xEE1F1710),
      Color(0xEB150F0A),
    ],
    cardBorder: Color(0x66FBBF24),
    accent: Color(0xFFF59E0B),
    accentGradient: [
      Color(0xFFFDE68A),
      Color(0xFFFBBF24),
      Color(0xFFF59E0B),
    ],
    onAccent: Color(0xFF1B1206),
    textPrimary: Color(0xFFFFFBEB),
    textMuted: Color(0xFFD6C098),
    waveColors: [
      Color(0xFFD97706),
      Color(0xFFFBBF24),
      Color(0xFFFDE68A),
      Color(0xFFF59E0B),
      Color(0xFFFB923C),
      Color(0xFFFBBF24),
    ],
    sparkTintA: Color(0xFFFDE68A),
    sparkTintB: Color(0xFFF59E0B),
    glowColor: Color(0x66F59E0B),
    swatches: [
      Color(0xFF14100A),
      Color(0xFF2C1E10),
      Color(0xFFF59E0B),
      Color(0xFFFDE68A),
    ],
  );

  /// 6. Cyber Neon (Azul eléctrico, cian y magenta)
  static const cyberNeon = KDevThemeTokens(
    id: KDevThemeId.cyberNeon,
    name: 'Cyber Neon',
    subtitle: 'Índigo nocturno con azul eléctrico, cian y magenta vibrante',
    badge: 'NUEVO',
    isDark: true,
    background: Color(0xFF090A1A),
    backgroundGradient: [
      Color(0xFF090A1A),
      Color(0xFF131233),
      Color(0xFF1F0F36),
      Color(0xFF070812),
    ],
    cardColor: Color(0xEE111229),
    cardGradient: [
      Color(0xF21B183D),
      Color(0xEE111229),
      Color(0xEB0B0B1B),
    ],
    cardBorder: Color(0x6638BDF8),
    accent: Color(0xFF22D3EE),
    accentGradient: [
      Color(0xFF38BDF8),
      Color(0xFF22D3EE),
      Color(0xFFE879F9),
      Color(0xFFEC4899),
    ],
    onAccent: Color(0xFF070A16),
    textPrimary: Color(0xFFF0F9FF),
    textMuted: Color(0xFFA5B4FC),
    waveColors: [
      Color(0xFF38BDF8),
      Color(0xFF22D3EE),
      Color(0xFFE879F9),
      Color(0xFFEC4899),
      Color(0xFF818CF8),
      Color(0xFF22D3EE),
    ],
    sparkTintA: Color(0xFF22D3EE),
    sparkTintB: Color(0xFFE879F9),
    glowColor: Color(0x66E879F9),
    swatches: [
      Color(0xFF090A1A),
      Color(0xFF38BDF8),
      Color(0xFF22D3EE),
      Color(0xFFEC4899),
    ],
  );

  /// 7. Aura Violeta (Lila apagado, lavanda suave y plata)
  static const auraVioleta = KDevThemeTokens(
    id: KDevThemeId.auraVioleta,
    name: 'Aura Violeta',
    subtitle: 'Ciruela profundo con lila apagado, lavanda suave y plata',
    badge: 'NUEVO',
    isDark: true,
    background: Color(0xFF120D1F),
    backgroundGradient: [
      Color(0xFF120D1F),
      Color(0xFF1E1635),
      Color(0xFF291D44),
      Color(0xFF140F24),
    ],
    cardColor: Color(0xEE1A132C),
    cardGradient: [
      Color(0xF2261C3F),
      Color(0xEE1A132C),
      Color(0xEB130D21),
    ],
    cardBorder: Color(0x66C4B5FD),
    accent: Color(0xFFD8B4FE),
    accentGradient: [
      Color(0xFFE2E8F0),
      Color(0xFFC4B5FD),
      Color(0xFFD8B4FE),
    ],
    onAccent: Color(0xFF160E26),
    textPrimary: Color(0xFFF5F3FF),
    textMuted: Color(0xFFC4B5D9),
    waveColors: [
      Color(0xFF94A3B8),
      Color(0xFFE2E8F0),
      Color(0xFFC4B5FD),
      Color(0xFFD8B4FE),
      Color(0xFFF5D0FE),
      Color(0xFFC4B5FD),
    ],
    sparkTintA: Color(0xFFD8B4FE),
    sparkTintB: Color(0xFFE2E8F0),
    glowColor: Color(0x66C4B5FD),
    swatches: [
      Color(0xFF120D1F),
      Color(0xFF291D44),
      Color(0xFFC4B5FD),
      Color(0xFFE2E8F0),
    ],
  );

  static const all = [
    perlaLunar,
    perlaLunarOscura,
    obsidianaPlateada,
    auroraBoreal,
    sunsetGold,
    cyberNeon,
    auraVioleta,
  ];

  static KDevThemeTokens fromId(KDevThemeId id) => switch (id) {
        KDevThemeId.perlaLunar => perlaLunar,
        KDevThemeId.perlaLunarOscura => perlaLunarOscura,
        KDevThemeId.obsidianaPlateada => obsidianaPlateada,
        KDevThemeId.auroraBoreal => auroraBoreal,
        KDevThemeId.sunsetGold => sunsetGold,
        KDevThemeId.cyberNeon => cyberNeon,
        KDevThemeId.auraVioleta => auraVioleta,
      };

  static KDevThemeTokens of(BuildContext context) =>
      Theme.of(context).extension<KDevThemeTokens>() ?? perlaLunar;

  /// Aplica un color principal (y secundario opcional) personalizado a las
  /// ondas, acentos, brillos y controles sin alterar el fondo del tema activo.
  KDevThemeTokens withCustomWaveColor(Color primary, [Color? secondary]) {
    final hsv = HSVColor.fromColor(primary);
    final derivedSecondary = secondary ??
        hsv.withHue((hsv.hue + 36) % 360).withSaturation(
              (hsv.saturation * 0.92).clamp(0.25, 1.0),
            ).withValue(
              (hsv.value + 0.08).clamp(0.45, 1.0),
            ).toColor();
    final highlight = Color.lerp(primary, Colors.white, isDark ? 0.55 : 0.35)!;
    final deep = Color.lerp(derivedSecondary, Colors.black, isDark ? 0.12 : 0.04)!;
    final onAcc = ThemeData.estimateBrightnessForColor(primary) == Brightness.dark
        ? Colors.white
        : const Color(0xFF12101A);

    return KDevThemeTokens(
      id: id,
      name: name,
      subtitle: subtitle,
      badge: badge,
      isDark: isDark,
      background: background,
      backgroundGradient: backgroundGradient,
      cardColor: cardColor,
      cardGradient: cardGradient,
      cardBorder: Color.lerp(cardBorder, primary, 0.35)!,
      accent: primary,
      accentGradient: [
        highlight,
        primary,
        derivedSecondary,
      ],
      onAccent: onAcc,
      textPrimary: textPrimary,
      textMuted: textMuted,
      waveColors: [
        deep,
        primary,
        highlight,
        derivedSecondary,
        primary,
        highlight,
      ],
      sparkTintA: primary,
      sparkTintB: derivedSecondary,
      glowColor: primary.withValues(alpha: isDark ? 0.45 : 0.55),
      swatches: swatches,
    );
  }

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
